import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DeckKind { animals, fruits }

enum Difficulty { easy, medium, hard }

enum SoundEffect { flip, match, wrong, win, tap }

class DeckInfo {
  const DeckInfo(this.label, this.hint, this.assets);

  final String label;
  final String hint;
  final List<String> assets;

  String get cover => assets.first;
}

const Map<DeckKind, DeckInfo> decks = {
  DeckKind.animals: DeckInfo('الحيوانات', '12 حيوانًا لطيفًا', [
    'assets/cards/a_lion.png',
    'assets/cards/a_elephant.png',
    'assets/cards/a_panda.png',
    'assets/cards/a_fox.png',
    'assets/cards/a_frog.png',
    'assets/cards/a_owl.png',
    'assets/cards/a_octopus.png',
    'assets/cards/a_bee.png',
    'assets/cards/a_turtle.png',
    'assets/cards/a_butterfly.png',
    'assets/cards/a_penguin.png',
    'assets/cards/a_giraffe.png',
  ]),
  DeckKind.fruits: DeckInfo('الفواكه', '12 فاكهة طازجة', [
    'assets/cards/f_apple.png',
    'assets/cards/f_banana.png',
    'assets/cards/f_grapes.png',
    'assets/cards/f_strawberry.png',
    'assets/cards/f_watermelon.png',
    'assets/cards/f_pineapple.png',
    'assets/cards/f_avocado.png',
    'assets/cards/f_cherries.png',
    'assets/cards/f_kiwi.png',
    'assets/cards/f_peach.png',
    'assets/cards/f_lemon.png',
    'assets/cards/f_coconut.png',
  ]),
};

class LevelInfo {
  const LevelInfo(this.label, this.pairs, this.columns);

  final String label;
  final int pairs;
  final int columns;
}

const Map<Difficulty, LevelInfo> levels = {
  Difficulty.easy: LevelInfo('سهل', 6, 3),
  Difficulty.medium: LevelInfo('متوسط', 8, 4),
  Difficulty.hard: LevelInfo('صعب', 12, 4),
};

const Map<String, String> cardNames = {
  'assets/cards/a_lion.png': 'أسد',
  'assets/cards/a_elephant.png': 'فيل',
  'assets/cards/a_panda.png': 'باندا',
  'assets/cards/a_fox.png': 'ثعلب',
  'assets/cards/a_frog.png': 'ضفدع',
  'assets/cards/a_owl.png': 'بومة',
  'assets/cards/a_octopus.png': 'أخطبوط',
  'assets/cards/a_bee.png': 'نحلة',
  'assets/cards/a_turtle.png': 'سلحفاة',
  'assets/cards/a_butterfly.png': 'فراشة',
  'assets/cards/a_penguin.png': 'بطريق',
  'assets/cards/a_giraffe.png': 'زرافة',
  'assets/cards/f_apple.png': 'تفاحة',
  'assets/cards/f_banana.png': 'موزة',
  'assets/cards/f_grapes.png': 'عنب',
  'assets/cards/f_strawberry.png': 'فراولة',
  'assets/cards/f_watermelon.png': 'بطيخ',
  'assets/cards/f_pineapple.png': 'أناناس',
  'assets/cards/f_avocado.png': 'أفوكادو',
  'assets/cards/f_cherries.png': 'كرز',
  'assets/cards/f_kiwi.png': 'كيوي',
  'assets/cards/f_peach.png': 'خوخ',
  'assets/cards/f_lemon.png': 'ليمون',
  'assets/cards/f_coconut.png': 'جوز الهند',
};

class GameCard {
  GameCard({required this.pairId, required this.asset, required this.name});

  final int pairId;
  final String asset;
  final String name;
  bool matched = false;
}

class GameResult {
  const GameResult({
    required this.score,
    required this.moves,
    required this.seconds,
    required this.stars,
    required this.isBest,
  });

  final int score;
  final int moves;
  final int seconds;
  final int stars;
  final bool isBest;
}

class GameController extends ChangeNotifier {
  GameController({
    required this.deck,
    required this.difficulty,
    Random? random,
    this.onSound,
  }) : _random = random ?? Random() {
    _build();
  }

  final DeckKind deck;
  final Difficulty difficulty;
  final void Function(SoundEffect effect)? onSound;
  final Random _random;

  final List<GameCard> cards = [];
  final List<int> _open = [];
  Timer? _ticker;
  Timer? _revealTimer;
  bool _locked = false;
  int _seconds = 0;
  DateTime? _lastFlip;

  int moves = 0;
  int score = 0;
  int matched = 0;
  bool finished = false;
  GameResult? result;

  int get pairs => levels[difficulty]!.pairs;
  int get columns => levels[difficulty]!.columns;
  int get seconds => _seconds;
  int get lastGain => _lastGain;
  int _lastGain = 0;

  String get timeLabel {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get progress => pairs == 0 ? 0 : matched / pairs;

  void _build() {
    final assets = decks[deck]!.assets.toList()..shuffle(_random);
    final picked = assets.take(pairs).toList();
    cards.clear();
    for (var i = 0; i < picked.length; i++) {
      cards.add(GameCard(pairId: i, asset: picked[i], name: cardNames[picked[i]] ?? ''));
      cards.add(GameCard(pairId: i, asset: picked[i], name: cardNames[picked[i]] ?? ''));
    }
    cards.shuffle(_random);
    _open.clear();
    _locked = false;
    moves = 0;
    score = 0;
    matched = 0;
    _seconds = 0;
    _lastGain = 0;
    finished = false;
    result = null;
    _lastFlip = null;
    _ticker?.cancel();
    _revealTimer?.cancel();
  }

  void restart() {
    _build();
    notifyListeners();
  }

  void startClock() {
    if (_ticker != null || finished) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _seconds++;
      notifyListeners();
    });
  }

  bool isOpen(int index) => _open.contains(index);

  void tap(int index) {
    if (finished || _locked) return;
    final card = cards[index];
    if (card.matched || _open.contains(index)) return;

    startClock();
    final now = DateTime.now();
    final gap = _lastFlip == null ? 0 : now.difference(_lastFlip!).inMilliseconds;
    _lastFlip = now;

    _open.add(index);
    if (_open.length < 2) {
      onSound?.call(SoundEffect.flip);
      notifyListeners();
      return;
    }

    moves++;
    final first = cards[_open[0]];
    final second = cards[_open[1]];

    if (first.pairId == second.pairId) {
      first.matched = true;
      second.matched = true;
      matched++;
      final bonus = gap < 900 ? 60 : (gap < 1800 ? 30 : 0);
      _lastGain = 100 + bonus;
      score += _lastGain;
      _open.clear();
      onSound?.call(SoundEffect.match);
      if (matched == pairs) {
        _finish();
      }
      notifyListeners();
      return;
    }

    score = max(0, score - 10);
    _lastGain = 0;
    _locked = true;
    onSound?.call(SoundEffect.wrong);
    _revealTimer = Timer(const Duration(milliseconds: 760), () {
      _open.clear();
      _locked = false;
      notifyListeners();
    });
    notifyListeners();
  }

  void _finish() {
    finished = true;
    _ticker?.cancel();
    _ticker = null;
    final timeBonus = max(0, 320 - _seconds * 3);
    final total = score + timeBonus;
    score = total;
    final perfect = pairs;
    final stars = moves <= (perfect * 1.4).ceil()
        ? 3
        : (moves <= (perfect * 2.1).ceil() ? 2 : 1);
    result = GameResult(
      score: total,
      moves: moves,
      seconds: _seconds,
      stars: stars,
      isBest: false,
    );
    onSound?.call(SoundEffect.win);
  }

  void markBest() {
    final current = result;
    if (current == null) return;
    result = GameResult(
      score: current.score,
      moves: current.moves,
      seconds: current.seconds,
      stars: current.stars,
      isBest: true,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _revealTimer?.cancel();
    super.dispose();
  }
}

class BestScore {
  const BestScore(this.score, this.moves, this.seconds);

  final int score;
  final int moves;
  final int seconds;

  String encode() => '$score|$moves|$seconds';

  static BestScore? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('|');
    if (parts.length != 3) return null;
    final score = int.tryParse(parts[0]);
    final moves = int.tryParse(parts[1]);
    final seconds = int.tryParse(parts[2]);
    if (score == null || moves == null || seconds == null) return null;
    return BestScore(score, moves, seconds);
  }

  String get timeLabel {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

class BestScores extends ChangeNotifier {
  BestScores();

  final Map<String, BestScore> _scores = {};
  SharedPreferences? _prefs;
  bool loaded = false;

  static String keyOf(DeckKind deck, Difficulty difficulty) =>
      'best_${deck.name}_${difficulty.name}';

  BestScore? of(DeckKind deck, Difficulty difficulty) =>
      _scores[keyOf(deck, difficulty)];

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      for (final deck in DeckKind.values) {
        for (final level in Difficulty.values) {
          final raw = _prefs!.getString(keyOf(deck, level));
          final parsed = BestScore.decode(raw);
          if (parsed != null) _scores[keyOf(deck, level)] = parsed;
        }
      }
    } catch (_) {}
    loaded = true;
    notifyListeners();
  }

  Future<bool> submit(DeckKind deck, Difficulty difficulty, GameResult result) async {
    final key = keyOf(deck, difficulty);
    final current = _scores[key];
    final candidate = BestScore(result.score, result.moves, result.seconds);
    if (current != null && current.score >= candidate.score) return false;
    _scores[key] = candidate;
    notifyListeners();
    try {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.setString(key, candidate.encode());
    } catch (_) {}
    return true;
  }
}

class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  static const Map<SoundEffect, String> _files = {
    SoundEffect.flip: 'sounds/flip.wav',
    SoundEffect.match: 'sounds/match.wav',
    SoundEffect.wrong: 'sounds/wrong.wav',
    SoundEffect.win: 'sounds/win.wav',
    SoundEffect.tap: 'sounds/flip.wav',
  };

  final Map<SoundEffect, AudioPlayer> _players = {};
  bool enabled = true;
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    _ready = true;
    for (final entry in _files.entries) {
      final player = AudioPlayer();
      try {
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource(entry.value));
      } catch (_) {}
      _players[entry.key] = player;
    }
  }

  void setEnabled(bool value) {
    enabled = value;
    if (!value) {
      for (final player in _players.values) {
        player.pause();
      }
    }
  }

  void play(SoundEffect effect) {
    if (!enabled) return;
    final player = _players[effect];
    if (player == null) return;
    unawaited(_replay(player));
  }

  Future<void> _replay(AudioPlayer player) async {
    try {
      await player.seek(Duration.zero);
      await player.resume();
    } catch (_) {}
  }
}

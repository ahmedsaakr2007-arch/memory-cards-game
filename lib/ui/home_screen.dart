import 'package:flutter/material.dart';

import '../game/game_core.dart';
import 'game_screen.dart';
import 'theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.scores,
    required this.soundEnabled,
    required this.onSoundChanged,
  });

  final BestScores scores;
  final bool soundEnabled;
  final ValueChanged<bool> onSoundChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DeckKind _deck = DeckKind.animals;
  Difficulty _level = Difficulty.easy;

  void _start() {
    SoundService.instance.play(SoundEffect.tap);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          deck: _deck,
          difficulty: _level,
          scores: widget.scores,
          soundEnabled: widget.soundEnabled,
          onSoundChanged: widget.onSoundChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: Palette.pageGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              _header(),
              const SizedBox(height: 18),
              _hero(),
              const SizedBox(height: 22),
              _sectionTitle('نوع البطاقات', 'اختر المجموعة التي تحبها'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _deckTile(DeckKind.animals)),
                  const SizedBox(width: 12),
                  Expanded(child: _deckTile(DeckKind.fruits)),
                ],
              ),
              const SizedBox(height: 22),
              _sectionTitle('مستوى الصعوبة', 'من 6 إلى 12 زوجًا'),
              const SizedBox(height: 10),
              Row(
                children: Difficulty.values.map((level) {
                  final selected = _level == level;
                  final info = levels[level]!;
                  final best = widget.scores.of(_deck, level);
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: level == Difficulty.easy ? 0 : 8),
                      child: GestureDetector(
                        onTap: () {
                          SoundService.instance.play(SoundEffect.tap);
                          setState(() => _level = level);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                          decoration: BoxDecoration(
                            color: selected ? Palette.primary : Palette.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: selected ? Palette.primary : Palette.line,
                            ),
                            boxShadow: selected
                                ? const [
                                    BoxShadow(
                                      color: Color(0x333F51E0),
                                      blurRadius: 18,
                                      offset: Offset(0, 8),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(
                                info.label,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: selected ? Colors.white : Palette.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${info.pairs} أزواج',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white.withValues(alpha: 0.85)
                                      : Palette.inkSoft,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 16,
                                child: best == null
                                    ? const SizedBox.shrink()
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.emoji_events_rounded,
                                            size: 12,
                                            color: Palette.gold,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            '${best.score}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: Palette.gold,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 26),
              SizedBox(
                height: 58,
                child: FilledButton(
                  onPressed: _start,
                  style: FilledButton.styleFrom(
                    backgroundColor: Palette.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    elevation: 6,
                    shadowColor: const Color(0x663F51E0),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.play_arrow_rounded, size: 26),
                      SizedBox(width: 6),
                      Text(
                        'ابدأ اللعب',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  'أفضل نتيجة لكل مستوى محفوظة على جهازك',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Palette.inkSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: Palette.cardBackGradient,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(color: Color(0x33232A6B), blurRadius: 16, offset: Offset(0, 8)),
            ],
          ),
          alignment: Alignment.center,
          child: const Text(
            '؟',
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'لعبة الذاكرة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2),
              ),
              SizedBox(height: 2),
              Text(
                'طابق البطاقات بأقل محاولات',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Palette.inkSoft),
              ),
            ],
          ),
        ),
        _soundButton(),
      ],
    );
  }

  Widget _soundButton() {
    return GestureDetector(
      onTap: () {
        widget.onSoundChanged(!widget.soundEnabled);
        SoundService.instance.setEnabled(!widget.soundEnabled);
        if (!widget.soundEnabled) SoundService.instance.play(SoundEffect.tap);
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Palette.line),
        ),
        child: Icon(
          widget.soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
          color: widget.soundEnabled ? Palette.primary : Palette.inkSoft,
          size: 22,
        ),
      ),
    );
  }

  Widget _hero() {
    final accent = _deck == DeckKind.animals ? Palette.animals : Palette.fruits;
    final info = decks[_deck]!;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
      decoration: BoxDecoration(
        gradient: Palette.cardBackGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(color: Color(0x33232A6B), blurRadius: 30, offset: Offset(0, 16)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            left: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: 0.30),
                    accent.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        info.hint,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'جاهز للتحدي؟',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${levels[_level]!.pairs} أزواج · ${levels[_level]!.label}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 108,
                height: 104,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: 2,
                      top: 2,
                      child: Transform.rotate(
                        angle: -0.14,
                        child: _artCard(info.assets[0], 60),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 2,
                      child: Transform.rotate(
                        angle: 0.1,
                        child: _artCard(info.assets[1], 66),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _artCard(String asset, double size) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x55111524), blurRadius: 14, offset: Offset(0, 7)),
        ],
      ),
      child: Image.asset(asset, fit: BoxFit.contain),
    );
  }

  Widget _sectionTitle(String title, String hint) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            hint,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Palette.inkSoft),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _deckTile(DeckKind kind) {
    final selected = _deck == kind;
    final info = decks[kind]!;
    final accent = kind == DeckKind.animals ? Palette.animals : Palette.fruits;
    return GestureDetector(
      onTap: () {
        SoundService.instance.play(SoundEffect.tap);
        setState(() => _deck = kind);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.10) : Palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent : Palette.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(info.cover, width: 42, height: 42),
                const Spacer(),
                if (selected)
                  Icon(Icons.check_circle_rounded, color: accent, size: 20),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              info.label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              '12 بطاقة',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Palette.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

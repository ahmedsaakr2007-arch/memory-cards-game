import 'package:flutter/material.dart';

import '../game/game_core.dart';
import 'theme.dart';
import 'widgets.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.deck,
    required this.difficulty,
    required this.scores,
    required this.soundEnabled,
    required this.onSoundChanged,
  });

  final DeckKind deck;
  final Difficulty difficulty;
  final BestScores scores;
  final bool soundEnabled;
  final ValueChanged<bool> onSoundChanged;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController _controller;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _controller = _create();
  }

  GameController _create() {
    final controller = GameController(
      deck: widget.deck,
      difficulty: widget.difficulty,
      onSound: (effect) => SoundService.instance.play(effect),
    );
    controller.addListener(_handleChange);
    return controller;
  }

  void _handleChange() {
    final result = _controller.result;
    if (result == null || _submitted) return;
    _submitted = true;
    widget.scores.submit(widget.deck, widget.difficulty, result).then((isBest) {
      if (isBest && mounted) _controller.markBest();
    });
  }

  void _restart() {
    _controller.removeListener(_handleChange);
    _controller.dispose();
    setState(() {
      _submitted = false;
      _controller = _create();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_handleChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.deck == DeckKind.animals ? Palette.animals : Palette.fruits;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: Palette.pageGradient),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      children: [
                        _topBar(accent),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: StatChip(
                                icon: Icons.timer_outlined,
                                label: 'الوقت',
                                value: _controller.timeLabel,
                                accent: Palette.animals,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: StatChip(
                                icon: Icons.touch_app_outlined,
                                label: 'المحاولات',
                                value: '${_controller.moves}',
                                accent: Palette.fruits,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: StatChip(
                                icon: Icons.bolt_rounded,
                                label: 'النقاط',
                                value: '${_controller.score}',
                                accent: Palette.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _progress(accent),
                        const SizedBox(height: 12),
                        Expanded(child: _board(accent)),
                        const SizedBox(height: 12),
                        _footer(),
                      ],
                    ),
                  ),
                  if (_controller.finished && _controller.result != null)
                    Positioned.fill(
                      child: Container(
                        color: const Color(0x66111524),
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 380),
                              child: ResultSheet(
                                result: _controller.result!,
                                levelLabel: levels[widget.difficulty]!.label,
                                deckLabel: decks[widget.deck]!.label,
                                onReplay: _restart,
                                onHome: () => Navigator.of(context).pop(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _topBar(Color accent) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Palette.line),
            ),
            child: const Icon(Icons.arrow_back_rounded, size: 20, color: Palette.ink),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Palette.line),
            ),
            child: Row(
              children: [
                Image.asset(decks[widget.deck]!.cover, width: 22, height: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${decks[widget.deck]!.label} · ${levels[widget.difficulty]!.label}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_controller.matched}/${_controller.pairs}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () {
            widget.onSoundChanged(!widget.soundEnabled);
            SoundService.instance.setEnabled(!widget.soundEnabled);
          },
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Palette.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Palette.line),
            ),
            child: Icon(
              widget.soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              size: 20,
              color: widget.soundEnabled ? Palette.primary : Palette.inkSoft,
            ),
          ),
        ),
      ],
    );
  }

  Widget _progress(Color accent) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: _controller.progress),
        duration: const Duration(milliseconds: 320),
        builder: (context, value, _) {
          return LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: Palette.line,
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          );
        },
      ),
    );
  }

  Widget _board(Color accent) {
    final cards = _controller.cards;
    return LayoutBuilder(
      builder: (context, constraints) {
        var columns = _controller.columns;
        if (constraints.maxWidth > 620) columns += 2;
        if (constraints.maxWidth > 900) columns += 2;
        final spacing = 10.0;
        final rows = (cards.length / columns).ceil();
        final tileWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final tileHeight = (constraints.maxHeight - spacing * (rows - 1)) / rows;
        final ratio = (tileWidth / tileHeight).clamp(0.6, 1.5);
        return GridView.builder(
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            childAspectRatio: ratio,
          ),
          itemBuilder: (context, index) {
            return Semantics(
              label: cards[index].matched
                  ? '${cards[index].name} مطابقة'
                  : (_controller.isOpen(index) ? cards[index].name : 'بطاقة مغلقة'),
              button: true,
              child: MemoryTile(
                key: ValueKey('${_controller.hashCode}-$index'),
                card: cards[index],
                faceUp: _controller.isOpen(index) || cards[index].matched,
                accent: accent,
                onTap: () => _controller.tap(index),
              ),
            );
          },
        );
      },
    );
  }

  Widget _footer() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _restart,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            style: OutlinedButton.styleFrom(
              foregroundColor: Palette.ink,
              side: const BorderSide(color: Palette.line),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            label: const Text(
              'إعادة المحاولة',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Palette.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Palette.line),
          ),
          child: Row(
            children: [
              const Icon(Icons.style_rounded, size: 16, color: Palette.inkSoft),
              const SizedBox(width: 6),
              Text(
                '${_controller.cards.length} بطاقة',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Palette.inkSoft),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

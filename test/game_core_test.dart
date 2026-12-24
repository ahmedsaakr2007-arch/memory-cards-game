import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:memory_game/game/game_core.dart';

void main() {
  test('card count follows the selected difficulty', () {
    for (final level in Difficulty.values) {
      final controller = GameController(
        deck: DeckKind.fruits,
        difficulty: level,
        random: Random(7),
      );
      expect(controller.cards.length, levels[level]!.pairs * 2);
    }
  });

  test('every pair appears exactly twice and never mixes decks', () {
    final controller = GameController(
      deck: DeckKind.animals,
      difficulty: Difficulty.hard,
      random: Random(3),
    );
    final counts = <int, int>{};
    for (final card in controller.cards) {
      counts[card.pairId] = (counts[card.pairId] ?? 0) + 1;
      expect(decks[DeckKind.animals]!.assets.contains(card.asset), isTrue);
    }
    expect(counts.length, levels[Difficulty.hard]!.pairs);
    expect(counts.values.every((value) => value == 2), isTrue);
  });

  test('matching a pair scores points and marks both cards', () {
    final controller = GameController(
      deck: DeckKind.fruits,
      difficulty: Difficulty.easy,
      random: Random(11),
    );
    final first = controller.cards.indexWhere(
      (card) => card.pairId == controller.cards.first.pairId,
    );
    final second = controller.cards.lastIndexWhere(
      (card) => card.pairId == controller.cards.first.pairId,
    );
    controller.tap(first);
    controller.tap(second);
    expect(controller.matched, 1);
    expect(controller.score, greaterThan(0));
    expect(controller.cards[first].matched, isTrue);
    expect(controller.cards[second].matched, isTrue);
  });

  test('a wrong pair costs points and clears the board after the reveal', () {
    final controller = GameController(
      deck: DeckKind.fruits,
      difficulty: Difficulty.easy,
      random: Random(5),
    );
    controller.tap(0);
    final other = controller.cards.indexWhere(
      (card) => card.pairId != controller.cards[0].pairId,
    );
    controller.tap(other);
    expect(controller.moves, 1);
    expect(controller.score, 0);
    expect(controller.matched, 0);
  });

  test('best score survives an encode and decode', () {
    const best = BestScore(940, 14, 73);
    final decoded = BestScore.decode(best.encode());
    expect(decoded, isNotNull);
    expect(decoded!.score, 940);
    expect(decoded.moves, 14);
    expect(decoded.seconds, 73);
    expect(decoded.timeLabel, '01:13');
    expect(BestScore.decode('broken'), isNull);
  });
}

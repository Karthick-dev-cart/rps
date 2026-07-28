import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:rps/game_logic.dart';
import 'package:rps/main.dart';

void main() {
  test('beats() forms the correct rock-paper-scissors cycle', () {
    expect(beats(Move.rock), equals(Move.paper));
    expect(beats(Move.paper), equals(Move.scissors));
    expect(beats(Move.scissors), equals(Move.rock));
  });

  test('judge() scores wins, losses, and draws correctly', () {
    expect(judge(Move.rock, Move.scissors), equals(RoundResult.win));
    expect(judge(Move.rock, Move.paper), equals(RoundResult.lose));
    expect(judge(Move.rock, Move.rock), equals(RoundResult.draw));
  });

  test('AI converges to countering a player who always plays the same move', () {
    final ai = RpsAi(Random(1));
    for (var i = 0; i < 10; i++) {
      ai.recordPlayerMove(Move.rock);
    }
    expect(ai.chooseMove(), equals(Move.paper));
  });

  testWidgets('Shows all three move buttons', (WidgetTester tester) async {
    await tester.pumpWidget(const RpsApp());
    await tester.pumpAndSettle();

    expect(find.text('Rock'), findsOneWidget);
    expect(find.text('Paper'), findsOneWidget);
    expect(find.text('Scissors'), findsOneWidget);
  });
}

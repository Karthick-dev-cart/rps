import 'dart:math';

enum Move { rock, paper, scissors }

enum RoundResult { win, lose, draw }

/// Returns the move that beats [move].
Move beats(Move move) => switch (move) {
      Move.rock => Move.paper,
      Move.paper => Move.scissors,
      Move.scissors => Move.rock,
    };

RoundResult judge(Move playerMove, Move aiMove) {
  if (playerMove == aiMove) return RoundResult.draw;
  return beats(aiMove) == playerMove ? RoundResult.win : RoundResult.lose;
}

/// An AI that isn't just random: it tracks how often the player has played
/// each move and counters whichever move they favor most. A player who
/// sticks to a pattern gets punished for it; a player who mixes moves
/// evenly faces an AI with no edge.
class RpsAi {
  final Map<Move, int> _playerMoveCounts = {Move.rock: 0, Move.paper: 0, Move.scissors: 0};
  final Random _rng;

  RpsAi([Random? random]) : _rng = random ?? Random();

  Move chooseMove() {
    final total = _playerMoveCounts.values.fold(0, (a, b) => a + b);
    if (total == 0) return Move.values[_rng.nextInt(3)];

    var mostFrequent = Move.rock;
    var highestCount = -1;
    for (final entry in _playerMoveCounts.entries) {
      if (entry.value > highestCount) {
        highestCount = entry.value;
        mostFrequent = entry.key;
      }
    }
    return beats(mostFrequent);
  }

  void recordPlayerMove(Move move) {
    _playerMoveCounts[move] = (_playerMoveCounts[move] ?? 0) + 1;
  }
}

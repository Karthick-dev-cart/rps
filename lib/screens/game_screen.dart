import 'package:flutter/material.dart';

import '../game_logic.dart';
import '../services/stats_service.dart';

const _moveEmoji = {Move.rock: '🪨', Move.paper: '📄', Move.scissors: '✂️'};
const _moveLabel = {Move.rock: 'Rock', Move.paper: 'Paper', Move.scissors: 'Scissors'};

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _ai = RpsAi();
  Move? _playerMove;
  Move? _aiMove;
  RoundResult? _result;
  (int, int, int) _stats = (0, 0, 0);

  @override
  void initState() {
    super.initState();
    _refreshStats();
  }

  Future<void> _refreshStats() async {
    final stats = await StatsService.instance.getStats();
    if (mounted) setState(() => _stats = stats);
  }

  Future<void> _play(Move playerMove) async {
    final aiMove = _ai.chooseMove();
    final result = judge(playerMove, aiMove);
    _ai.recordPlayerMove(playerMove);

    setState(() {
      _playerMove = playerMove;
      _aiMove = aiMove;
      _result = result;
    });

    switch (result) {
      case RoundResult.win:
        await StatsService.instance.recordWin();
      case RoundResult.lose:
        await StatsService.instance.recordLoss();
      case RoundResult.draw:
        await StatsService.instance.recordDraw();
    }
    _refreshStats();
  }

  @override
  Widget build(BuildContext context) {
    final (wins, losses, draws) = _stats;
    return Scaffold(
      appBar: AppBar(title: const Text('Rock Paper Scissors')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatBox(label: 'Wins', value: '$wins'),
                  _StatBox(label: 'Losses', value: '$losses'),
                  _StatBox(label: 'Draws', value: '$draws'),
                ],
              ),
              const SizedBox(height: 24),
              if (_result != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(children: [
                      const Text('You'),
                      Text(_moveEmoji[_playerMove]!, style: const TextStyle(fontSize: 48)),
                    ]),
                    const Text('vs', style: TextStyle(fontSize: 18)),
                    Column(children: [
                      const Text('AI'),
                      Text(_moveEmoji[_aiMove]!, style: const TextStyle(fontSize: 48)),
                    ]),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  switch (_result!) {
                    RoundResult.win => '🎉 You win!',
                    RoundResult.lose => 'AI wins.',
                    RoundResult.draw => "It's a draw.",
                  },
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ] else
                const Text(
                  'The AI tracks which move you favor and counters it —\nmix it up if you don\'t want to get read.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final move in Move.values) _MoveButton(move: move, onTap: () => _play(move)),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({required this.move, required this.onTap});
  final Move move;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.primaryContainer,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(_moveEmoji[move]!, style: const TextStyle(fontSize: 32)),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(_moveLabel[move]!),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// lib/screens/game_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_state.dart';
import '../widgets/flip_card_widget.dart';
import '../widgets/win_dialog.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkWin();
    });
  }

  void _checkWin() {
    final game = context.read<GameState>();
    game.addListener(() {
      if (game.isGameOver && mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => WinDialog(
            moves: game.moves,
            time: game.formattedTime,
            onRestart: () {
              Navigator.of(context).pop();
              game.initGame();
            },
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, game, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFFFF9E6),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  _buildHeader(game),
                  const SizedBox(height: 10),
                  _buildStatsRow(game),
                  const SizedBox(height: 12),
                  Expanded(child: _buildGrid(game)),
                  const SizedBox(height: 12),
                  _buildRestartButton(game),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(GameState game) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.chevron_left, color: Colors.black87),
        ),
        const Expanded(
          child: Column(
            children: [
              Text(
                'Memory Match',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF333333),
                ),
              ),
              Text(
                'Find all matching pairs! 🐾',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade300, width: 1.5),
          ),
          child: Row(
            children: [
              const Text('🎯', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text(
                '${game.pairsLeft}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF555555),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(GameState game) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _statBadge('Moves: ${game.moves}'),
        const SizedBox(width: 8),
        _statBadge('Time: ${game.formattedTime}'),
      ],
    );
  }

  Widget _statBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Color(0xFF555555),
        ),
      ),
    );
  }

  Widget _buildGrid(GameState game) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: game.cards.length,
      itemBuilder: (context, index) {
        return FlipCardWidget(
          card: game.cards[index],
          onTap: () => game.flipCard(index),
        );
      },
    );
  }

  Widget _buildRestartButton(GameState game) {
    return OutlinedButton.icon(
      onPressed: game.initGame,
      icon: const Icon(Icons.refresh, size: 18),
      label: const Text(
        'Restart',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF555555),
        side: const BorderSide(color: Color(0xFFDDDDDD), width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      ),
    );
  }
}

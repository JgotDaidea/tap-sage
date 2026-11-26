import 'package:flutter/material.dart';

import 'score_card.dart';

class ScoreBoard extends StatelessWidget {
  const ScoreBoard({
    super.key,
    required this.score,
    required this.highScore,
    required this.isLoadingHighScore,
  });

  final int score;
  final int highScore;
  final bool isLoadingHighScore;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth >= 360
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: cardWidth,
              child: ScoreCard(
                label: 'YOUR TAPS',
                value: '$score',
                icon: Icons.touch_app_rounded,
                valueKey: const ValueKey('currentScore'),
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: ScoreCard(
                label: 'PERSONAL BEST',
                value: isLoadingHighScore ? '...' : '$highScore',
                icon: Icons.emoji_events_rounded,
                valueKey: const ValueKey('highScore'),
              ),
            ),
          ],
        );
      },
    );
  }
}

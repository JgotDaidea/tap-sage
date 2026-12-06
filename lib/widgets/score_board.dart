import 'package:flutter/material.dart';

import 'score_card.dart';

class ScoreBoard extends StatelessWidget {
  const ScoreBoard({
    super.key,
    required this.score,
    required this.highScore,
    required this.isLoadingHighScore,
    this.isVertical = false,
  });

  final int score;
  final int highScore;
  final bool isLoadingHighScore;
  final bool isVertical;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scoreCards = [
          ScoreCard(
            label: 'YOUR TAPS',
            value: '$score',
            icon: Icons.touch_app_rounded,
            valueKey: const ValueKey('currentScore'),
          ),
          ScoreCard(
            label: 'PERSONAL BEST',
            value: isLoadingHighScore ? '...' : '$highScore',
            icon: Icons.emoji_events_rounded,
            valueKey: const ValueKey('highScore'),
          ),
        ];

        if (isVertical) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < scoreCards.length; index++) ...[
                if (index > 0) const SizedBox(height: 12),
                scoreCards[index],
              ],
            ],
          );
        }

        final cardWidth = constraints.maxWidth >= 360
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final scoreCard in scoreCards)
              SizedBox(width: cardWidth, child: scoreCard),
          ],
        );
      },
    );
  }
}

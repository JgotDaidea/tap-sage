import 'package:flutter/material.dart';

class GameResultsPanel extends StatelessWidget {
  const GameResultsPanel({
    super.key,
    required this.score,
    required this.tapsPerSecond,
    required this.isNewPersonalBest,
  });

  final int score;
  final double tapsPerSecond;
  final bool isNewPersonalBest;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isNewPersonalBest
              ? const Color(0xFFFFD166).withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isNewPersonalBest) ...[
            const Icon(
              Icons.emoji_events_rounded,
              color: Color(0xFFFFD166),
              size: 32,
            ),
            const SizedBox(height: 6),
            const Text(
              'NEW PERSONAL BEST!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFFD166),
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            Text(
              'ROUND COMPLETE',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: _ResultValue(
                  label: 'FINAL SCORE',
                  value: '$score',
                  valueKey: const ValueKey('resultScore'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ResultValue(
                  label: 'TAPS / SECOND',
                  value: tapsPerSecond.toStringAsFixed(1),
                  valueKey: const ValueKey('resultTapsPerSecond'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultValue extends StatelessWidget {
  const _ResultValue({
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          key: valueKey,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

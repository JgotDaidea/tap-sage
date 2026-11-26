import 'package:flutter/material.dart';

class TimerCard extends StatelessWidget {
  const TimerCard({
    super.key,
    required this.secondsRemaining,
    required this.progress,
    required this.isPlaying,
  });

  final int secondsRemaining;
  final double progress;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final isAlmostOver = secondsRemaining <= 5 && isPlaying;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 19),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          const Text(
            'TIME LEFT',
            style: TextStyle(
              color: Colors.white60,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$secondsRemaining',
            key: const ValueKey('timeRemaining'),
            style: TextStyle(
              fontSize: 48,
              height: 1.15,
              fontWeight: FontWeight.w800,
              color: isAlmostOver ? const Color(0xFFFF9B9B) : Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 9,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                isAlmostOver
                    ? const Color(0xFFFF7777)
                    : const Color(0xFF9B87FF),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

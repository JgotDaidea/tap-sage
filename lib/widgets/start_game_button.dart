import 'package:flutter/material.dart';

class StartGameButton extends StatelessWidget {
  const StartGameButton({
    super.key,
    required this.isPlaying,
    required this.isLoading,
    required this.hasError,
    required this.secondsRemaining,
    required this.onPressed,
    this.isCountingDown = false,
  });

  final bool isPlaying;
  final bool isLoading;
  final bool hasError;
  final int secondsRemaining;
  final VoidCallback onPressed;
  final bool isCountingDown;

  @override
  Widget build(BuildContext context) {
    final disabled = isLoading || hasError || isPlaying || isCountingDown;

    final label = isCountingDown
        ? 'GET READY'
        : isPlaying
        ? 'GAME IN PROGRESS'
        : secondsRemaining == 0
        ? 'PLAY AGAIN'
        : 'START TAPPING';

    return SizedBox(
      width: double.infinity,
      height: MediaQuery.textScalerOf(context).scale(54),
      child: FilledButton(
        onPressed: disabled ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF9B87FF),
          foregroundColor: const Color(0xFF17142B),
          disabledBackgroundColor: const Color(0xFF514A6B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

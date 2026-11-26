import 'package:flutter/material.dart';

class GameInstructions extends StatelessWidget {
  const GameInstructions({
    super.key,
    required this.isPlaying,
    required this.secondsRemaining,
  });

  final bool isPlaying;
  final int secondsRemaining;

  @override
  Widget build(BuildContext context) {
    final message = isPlaying
        ? 'Tap the circle as fast as you can!'
        : secondsRemaining == 0
        ? 'Time is up! Try again to beat your best.'
        : 'Get ready to tap as many times as you can.';

    return Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white70, fontSize: 15),
    );
  }
}

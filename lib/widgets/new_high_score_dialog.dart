import 'dart:math' as math;

import 'package:flutter/material.dart';

class NewHighScoreDialog extends StatelessWidget {
  const NewHighScoreDialog({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.transparent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: _ConfettiAnimation()),
          ),
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.55, end: 1),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.fromLTRB(28, 30, 28, 24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF282047),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: const Color(0xFFFFD166).withValues(alpha: 0.7),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFB45E).withValues(alpha: 0.35),
                        blurRadius: 42,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: Color(0xFFFFD166),
                            size: 28,
                          ),
                          Icon(
                            Icons.emoji_events_rounded,
                            color: Color(0xFFFFD166),
                            size: 52,
                          ),
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: Color(0xFFFFD166),
                            size: 28,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'NEW HIGH SCORE!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFFFFD166),
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'You set a new personal best',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '$score',
                        key: const ValueKey('newHighScoreValue'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFFD166),
                            foregroundColor: const Color(0xFF342444),
                          ),
                          child: const Text('AWESOME!'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiAnimation extends StatefulWidget {
  const _ConfettiAnimation();

  @override
  State<_ConfettiAnimation> createState() => _ConfettiAnimationState();
}

class _ConfettiAnimationState extends State<_ConfettiAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        key: const ValueKey('newHighScoreConfetti'),
        painter: _ConfettiPainter(_controller.value),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress);

  final double progress;

  static const _colors = [
    Color(0xFFFFD166),
    Color(0xFFFF9F68),
    Color(0xFF9B87FF),
    Color(0xFF70E1D1),
    Colors.white,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress >= 1) return;

    final random = math.Random(42);
    for (var i = 0; i < 100; i++) {
      final startX = random.nextDouble() * size.width;
      final startY = -random.nextDouble() * size.height * 0.8;
      final fall = progress * size.height * (1.35 + random.nextDouble() * 0.6);
      final sway = math.sin(progress * math.pi * 5 + i) * size.width * 0.025;
      final x = startX + sway;
      final y = startY + fall;
      if (y < -12 || y > size.height + 12) continue;

      final opacity = ((1 - progress) * 1.5).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(alpha: opacity);
      final width = 4 + random.nextDouble() * 5;
      final height = 7 + random.nextDouble() * 8;
      final rotation = progress * math.pi * 8 + i;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: width, height: height),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

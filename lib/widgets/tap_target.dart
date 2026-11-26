import 'package:flutter/material.dart';

class TapTarget extends StatefulWidget {
  const TapTarget({
    super.key,
    required this.isPlaying,
    required this.onTap,
    required this.size,
  });

  final bool isPlaying;
  final VoidCallback onTap;
  final double size;

  @override
  State<TapTarget> createState() => _TapTargetState();
}

class _TapTargetState extends State<TapTarget> {
  bool _isPressed = false;

  void _setPressed(bool isPressed) {
    if (_isPressed == isPressed) return;
    setState(() => _isPressed = isPressed);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Center(
        child: GestureDetector(
          key: const ValueKey('tapTarget'),
          onTap: widget.isPlaying ? widget.onTap : null,
          onTapDown: widget.isPlaying ? (_) => _setPressed(true) : null,
          onTapUp: widget.isPlaying ? (_) => _setPressed(false) : null,
          onTapCancel: widget.isPlaying ? () => _setPressed(false) : null,
          child: AnimatedScale(
            scale: _isPressed ? 0.94 : 1,
            duration: _isPressed
                ? const Duration(milliseconds: 80)
                : const Duration(milliseconds: 420),
            curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.isPlaying
                      ? const [Color(0xFFFFD166), Color(0xFFFF9F68)]
                      : const [Color(0xFF4B436B), Color(0xFF393250)],
                ),
                boxShadow: widget.isPlaying
                    ? [
                        BoxShadow(
                          color: const Color(0xFFFFB45E)
                              .withValues(alpha: _isPressed ? 0.65 : 0.3),
                          blurRadius: _isPressed ? 52 : 36,
                          spreadRadius: _isPressed ? 10 : 5,
                        ),
                      ]
                    : null,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.touch_app_rounded,
                      size: 58,
                      color: widget.isPlaying
                          ? const Color(0xFF342444)
                          : Colors.white54,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.isPlaying ? 'TAP!' : 'READY?',
                      style: TextStyle(
                        color: widget.isPlaying
                            ? const Color(0xFF342444)
                            : Colors.white70,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

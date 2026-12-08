import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TapTarget extends StatefulWidget {
  const TapTarget({
    super.key,
    required this.isPlaying,
    required this.onTap,
    required this.size,
    this.tapStreak = 0,
    this.isReady = false,
    this.isEnabled = true,
  });

  final bool isPlaying;
  final VoidCallback onTap;
  final double size;
  final int tapStreak;
  final bool isReady;
  final bool isEnabled;

  @override
  State<TapTarget> createState() => _TapTargetState();
}

class _TapTargetState extends State<TapTarget> {
  bool _isPressed = false;

  void _setPressed(bool isPressed) {
    if (_isPressed == isPressed) return;
    setState(() => _isPressed = isPressed);
  }

  void _handleTap() {
    if (!widget.isEnabled) return;
    HapticFeedback.lightImpact();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Center(
        child: Semantics(
          button: true,
          enabled: widget.isEnabled,
          label: widget.isPlaying
              ? 'Tap target'
              : widget.isReady
              ? 'Ready'
              : 'Start Tapping',
          child: GestureDetector(
            key: const ValueKey('tapTarget'),
            onTap: widget.isEnabled ? _handleTap : null,
            onTapDown: widget.isEnabled ? (_) => _setPressed(true) : null,
            onTapUp: widget.isEnabled ? (_) => _setPressed(false) : null,
            onTapCancel: widget.isEnabled ? () => _setPressed(false) : null,
            child: AnimatedScale(
              scale: reduceMotion ? 1 : (_isPressed ? 0.94 : 1),
              duration: reduceMotion
                  ? Duration.zero
                  : _isPressed
                  ? const Duration(milliseconds: 80)
                  : const Duration(milliseconds: 420),
              curve: _isPressed ? Curves.easeOutCubic : Curves.easeOutBack,
              child: AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 140),
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: widget.isEnabled
                        ? const [Color(0xFFFFD166), Color(0xFFFF9F68)]
                        : const [Color(0xFF4B436B), Color(0xFF393250)],
                  ),
                  boxShadow: widget.isEnabled
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFFB45E)
                                .withValues(alpha: _isPressed ? 0.65 : 0.3),
                            blurRadius: reduceMotion
                                ? 36
                                : (_isPressed ? 52 : 36),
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
                        color: widget.isEnabled
                            ? const Color(0xFF342444)
                            : Colors.white54,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.isPlaying
                            ? 'TAP!'
                            : widget.isReady
                            ? 'READY'
                            : 'START TAPPING',
                        style: TextStyle(
                          color: widget.isEnabled
                              ? const Color(0xFF342444)
                              : Colors.white70,
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      if (widget.isPlaying && widget.tapStreak >= 10)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            '${widget.tapStreak ~/ 10 * 10} TAP STREAK',
                            key: const ValueKey('tapStreak'),
                            style: const TextStyle(
                              color: Color(0xFF342444),
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

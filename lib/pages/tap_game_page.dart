import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controllers/tap_game_controller.dart';
import '../widgets/game_instructions.dart';
import '../widgets/game_results_panel.dart';
import '../widgets/new_high_score_dialog.dart';
import '../widgets/score_board.dart';
import '../widgets/tap_target.dart';
import '../widgets/timer_card.dart';

class TapGamePage extends StatefulWidget {
  const TapGamePage({super.key, this.controller});

  final TapGameController? controller;

  @override
  State<TapGamePage> createState() => _TapGamePageState();
}

class _TapGamePageState extends State<TapGamePage> {
  late final TapGameController _controller;
  late final bool _ownsController;
  bool _celebrationQueued = false;
  bool _isReady = false;
  Timer? _countdownTimer;
  int? _countdownRemaining;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TapGameController();
    _controller.addListener(_handleControllerChange);
  }

  void _beginCountdown() {
    if (_controller.isPlaying ||
        _controller.isLoadingHighScore ||
        _controller.highScoreLoadError != null ||
        _countdownRemaining != null) {
      return;
    }

    setState(() => _countdownRemaining = 3);
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final remaining = _countdownRemaining;
      if (remaining == null) {
        timer.cancel();
        return;
      }
      if (remaining <= 1) {
        timer.cancel();
        setState(() => _countdownRemaining = null);
        _controller.startGame();
        return;
      }
      setState(() => _countdownRemaining = remaining - 1);
    });
  }

  void _handleTapTarget() {
    if (_controller.isPlaying) {
      _controller.tapTarget();
      return;
    }
    if (_controller.isLoadingHighScore ||
        _controller.highScoreLoadError != null ||
        _countdownRemaining != null) {
      return;
    }
    if (!_isReady) {
      setState(() => _isReady = true);
      return;
    }
    _beginCountdown();
  }

  void _handleControllerChange() {
    if (!mounted) return;
    if (_controller.isPlaying) _isReady = false;
    setState(() {});

    if (_controller.isPlaying) {
      _celebrationQueued = false;
    }
    if (!_controller.hasFinished ||
        !_controller.isNewPersonalBest ||
        _celebrationQueued) {
      return;
    }

    _celebrationQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (context) => NewHighScoreDialog(score: _controller.score),
      );
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _controller.removeListener(_handleControllerChange);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = _controller;
    final totalMilliseconds = game.gameDuration.inMilliseconds;
    final totalSeconds = totalMilliseconds <= 0
        ? 0
        : math.max(1, (totalMilliseconds + 999) ~/ 1000);
    final progress = totalSeconds == 0
        ? 0.0
        : (game.secondsRemaining / totalSeconds).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF17142B), Color(0xFF282047), Color(0xFF151426)],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(context)
                      .scale(1)
                      .clamp(1.0, 2.0);
                  final isLandscape =
                      constraints.maxWidth > constraints.maxHeight;
                  final isTablet = constraints.maxWidth >= 600;
                  final horizontalPadding = math.min(
                    constraints.maxWidth < 360
                        ? 16.0
                        : isTablet
                        ? 32.0
                        : 24.0,
                    math.max(10.0, constraints.maxWidth * 0.06),
                  );
                  final contentWidth =
                      constraints.maxWidth - horizontalPadding * 2;
                  final isWideLayout =
                      contentWidth >= 820 * textScale ||
                      (isLandscape && contentWidth >= 560 * textScale);
                  final isDesktopLayout =
                      isWideLayout && constraints.maxWidth >= 1200 * textScale;
                  final verticalSpacing = constraints.maxHeight < 480
                      ? 8.0
                      : 16.0;
                  final tapTargetColumnWidth = isWideLayout
                      ? (contentWidth - verticalSpacing * 2) / 2
                      : contentWidth;
                  final tapTargetHeightLimit =
                      constraints.maxHeight *
                      (isWideLayout
                          ? 0.48
                          : isLandscape
                          ? 0.28
                          : 0.31) /
                      textScale;
                  final tapTargetSize = math
                      .min(
                        260.0,
                        math.min(
                          tapTargetColumnWidth * 0.76,
                          tapTargetHeightLimit,
                        ),
                      )
                      .toDouble();

                  final timerCard = TimerCard(
                    secondsRemaining: game.secondsRemaining,
                    progress: progress,
                    isPlaying: game.isPlaying,
                  );
                  final scoreBoard = ScoreBoard(
                    score: game.score,
                    highScore: game.highScore,
                    isLoadingHighScore: game.isLoadingHighScore,
                    isVertical: isDesktopLayout,
                  );
                  final highScoreError = game.highScoreLoadError == null
                      ? const SizedBox.shrink()
                      : Column(
                          children: [
                            const SizedBox(height: 8),
                            Text(
                              'Could not load your saved high score: '
                              '${game.highScoreLoadError}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Color(0xFFFF9B9B)),
                            ),
                            TextButton(
                              onPressed: game.loadHighScore,
                              child: const Text('Try again'),
                            ),
                          ],
                        );
                  final highScoreSaveStatus = game.pendingHighScore == null
                      ? const SizedBox.shrink()
                      : Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(top: verticalSpacing / 2),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF9B9B)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFFF9B9B)
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                game.isSavingHighScore
                                    ? 'Saving personal best...'
                                    : 'Could not save personal best: '
                                          '${game.highScoreSaveError}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFFFB8B8),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Saved record: ${game.persistedHighScore}  ·  '
                                'This device: ${game.highScore}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                              if (game.isSavingHighScore)
                                const Padding(
                                  padding: EdgeInsets.only(top: 8),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              else
                                TextButton.icon(
                                  onPressed: game.retrySaveHighScore,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Retry save'),
                                ),
                            ],
                          ),
                        );
                  final tapTarget = TapTarget(
                    isPlaying: game.isPlaying,
                    isReady: _isReady,
                    isEnabled:
                        !game.isLoadingHighScore &&
                        game.highScoreLoadError == null &&
                        _countdownRemaining == null,
                    onTap: _handleTapTarget,
                    size: tapTargetSize,
                    tapStreak: game.tapStreak,
                  );
                  final instructions = GameInstructions(
                    isPlaying: game.isPlaying,
                    secondsRemaining: game.secondsRemaining,
                  );
                  final gameCenter = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (game.hasFinished) ...[
                        GameResultsPanel(
                          score: game.score,
                          tapsPerSecond: game.tapsPerSecond,
                          isNewPersonalBest: game.isNewPersonalBest,
                        ),
                        SizedBox(height: verticalSpacing / 2),
                      ],
                      tapTarget,
                    ],
                  );
                  final durationPresets = Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      for (final duration in const [
                        Duration(seconds: 10),
                        Duration(seconds: 30),
                        Duration(seconds: 60),
                      ])
                        ChoiceChip(
                          label: Text('${duration.inSeconds}s'),
                          selected: game.gameDuration == duration,
                          onSelected:
                              game.isPlaying ||
                                  _countdownRemaining != null ||
                                  game.isLoadingHighScore
                              ? null
                              : (_) => setState(
                                  () => game.setGameDuration(duration),
                                ),
                          selectedColor: const Color(0xFF9B87FF),
                          labelStyle: TextStyle(
                            color: game.gameDuration == duration
                                ? const Color(0xFF17142B)
                                : Colors.white70,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  );

                  final gameLayout = isDesktopLayout
                      ? ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.min(480.0, constraints.maxHeight),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    timerCard,
                                    SizedBox(height: verticalSpacing),
                                    durationPresets,
                                  ],
                                ),
                              ),
                              SizedBox(width: verticalSpacing * 2),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    gameCenter,
                                    SizedBox(height: verticalSpacing / 2),
                                    instructions,
                                  ],
                                ),
                              ),
                              SizedBox(width: verticalSpacing * 2),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    scoreBoard,
                                    highScoreError,
                                    highScoreSaveStatus,
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      : isWideLayout
                      ? ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.min(480.0, constraints.maxHeight),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    timerCard,
                                    SizedBox(height: verticalSpacing),
                                    scoreBoard,
                                    SizedBox(height: verticalSpacing),
                                    durationPresets,
                                    highScoreError,
                                    highScoreSaveStatus,
                                  ],
                                ),
                              ),
                              SizedBox(width: verticalSpacing * 2),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    gameCenter,
                                    SizedBox(height: verticalSpacing / 2),
                                    instructions,
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            timerCard,
                            SizedBox(height: verticalSpacing),
                            scoreBoard,
                            SizedBox(height: verticalSpacing),
                            durationPresets,
                            highScoreError,
                            highScoreSaveStatus,
                            SizedBox(height: verticalSpacing / 2),
                            gameCenter,
                            SizedBox(height: verticalSpacing / 2),
                            instructions,
                          ],
                        );
                  final centeredGameLayout = KeyedSubtree(
                    key: const ValueKey('gameLayout'),
                    child: gameLayout,
                  );

                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isWideLayout
                                ? 1100
                                : isTablet
                                ? 760
                                : 560,
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              verticalSpacing,
                              horizontalPadding,
                              verticalSpacing,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  children: [
                                    Icon(
                                      Icons.bolt_rounded,
                                      color: Color(0xFFFFD166),
                                      size: 30,
                                    ),
                                    Text(
                                      'TAP SAGE',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 2.4,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: verticalSpacing),
                                centeredGameLayout,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_countdownRemaining != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: const Color(0xCC17142B),
                    child: Center(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey('countdown$_countdownRemaining'),
                        tween: Tween(begin: 0.7, end: 1),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 300),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: Text(
                          '$_countdownRemaining',
                          key: const ValueKey('countdownValue'),
                          style: const TextStyle(
                            color: Color(0xFFFFD166),
                            fontSize: 96,
                            height: 1,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

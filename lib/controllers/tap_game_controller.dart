import 'dart:async';

import 'package:flutter/widgets.dart';

import '../services/high_score_storage.dart';

class TapGameController extends ChangeNotifier with WidgetsBindingObserver {
  TapGameController({
    Duration gameDuration = const Duration(seconds: 30),
    DateTime Function()? clock,
    HighScoreStorage? highScoreStorage,
  }) : _gameDuration = gameDuration,
       _secondsRemaining = gameDuration <= Duration.zero
           ? 0
           : (gameDuration.inMilliseconds +
                     Duration.millisecondsPerSecond -
                     1) ~/
                 Duration.millisecondsPerSecond,
       _now = clock ?? DateTime.now,
       _highScoreStorage =
           highScoreStorage ?? const SharedPreferencesHighScoreStorage() {
    WidgetsBinding.instance.addObserver(this);
    loadHighScore();
  }

  Duration _gameDuration;
  final DateTime Function() _now;
  final HighScoreStorage _highScoreStorage;
  Timer? _timer;
  DateTime? _gameEndTime;
  Duration? _remainingWhenPaused;
  int _score = 0;
  int _tapStreak = 0;
  int _highScore = 0;
  int _persistedHighScore = 0;
  int? _pendingHighScore;
  int _secondsRemaining;
  bool _isPlaying = false;
  bool _hasFinished = false;
  bool _isNewPersonalBest = false;
  bool _isLoadingHighScore = true;
  bool _isSavingHighScore = false;
  Object? _highScoreLoadError;
  Object? _highScoreSaveError;
  bool _disposed = false;

  Duration get gameDuration => _gameDuration;
  int get score => _score;
  int get tapStreak => _tapStreak;
  int get highScore => _highScore;
  int get persistedHighScore => _persistedHighScore;
  int? get pendingHighScore => _pendingHighScore;
  int get secondsRemaining => _secondsRemaining;
  bool get isPlaying => _isPlaying;
  bool get hasFinished => _hasFinished;
  bool get isNewPersonalBest => _isNewPersonalBest;
  double get tapsPerSecond => _gameDuration.inMicroseconds == 0
      ? 0
      : _score * Duration.microsecondsPerSecond / _gameDuration.inMicroseconds;
  bool get isLoadingHighScore => _isLoadingHighScore;
  bool get isSavingHighScore => _isSavingHighScore;
  Object? get highScoreLoadError => _highScoreLoadError;
  Object? get highScoreSaveError => _highScoreSaveError;

  void setGameDuration(Duration duration) {
    if (_isPlaying ||
        _isLoadingHighScore ||
        duration <= Duration.zero ||
        duration == _gameDuration) {
      return;
    }
    _gameDuration = duration;
    _secondsRemaining = _secondsFor(duration);
    _notifyListeners();
  }

  Future<void> loadHighScore() async {
    try {
      final highScore = await _highScoreStorage.loadHighScore();
      if (_disposed) return;
      _persistedHighScore = highScore;
      if (highScore > _highScore) _highScore = highScore;
      _isLoadingHighScore = false;
      _highScoreLoadError = null;
      _notifyListeners();
    } catch (error) {
      if (_disposed) return;
      _isLoadingHighScore = false;
      _highScoreLoadError = error;
      _notifyListeners();
    }
  }

  void startGame() {
    if (_isLoadingHighScore || _highScoreLoadError != null || _isPlaying) {
      return;
    }
    if (_gameDuration <= Duration.zero) return;

    _timer?.cancel();
    _score = 0;
    _tapStreak = 0;
    _secondsRemaining = _secondsFor(_gameDuration);
    _gameEndTime = _now().add(_gameDuration);
    _remainingWhenPaused = null;
    _isPlaying = true;
    _hasFinished = false;
    _isNewPersonalBest = false;
    _notifyListeners();

    _startTicker();
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    final endTime = _gameEndTime;
    if (!_isPlaying || endTime == null) return;

    final remaining = endTime.difference(_now());
    if (remaining <= Duration.zero) {
      _finishGame();
      return;
    }

    final secondsRemaining = _secondsFor(remaining);
    if (secondsRemaining == _secondsRemaining) return;
    _secondsRemaining = secondsRemaining;
    _notifyListeners();
  }

  int _secondsFor(Duration duration) =>
      (duration.inMilliseconds + Duration.millisecondsPerSecond - 1) ~/
      Duration.millisecondsPerSecond;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resumeGame();
    } else {
      _pauseGame();
    }
  }

  void _pauseGame() {
    if (!_isPlaying || _gameEndTime == null) return;

    final remaining = _gameEndTime!.difference(_now());
    if (remaining <= Duration.zero) {
      _finishGame();
      return;
    }

    _timer?.cancel();
    _timer = null;
    _gameEndTime = null;
    _remainingWhenPaused = remaining;
    _secondsRemaining = _secondsFor(remaining);
    _notifyListeners();
  }

  void _resumeGame() {
    final remaining = _remainingWhenPaused;
    if (!_isPlaying || remaining == null) return;
    if (remaining <= Duration.zero) {
      _finishGame();
      return;
    }

    _remainingWhenPaused = null;
    _gameEndTime = _now().add(remaining);
    _startTicker();
    _updateCountdown();
  }

  void tapTarget() {
    if (!_isPlaying) return;
    final endTime = _gameEndTime;
    if (endTime == null) return;
    if (!endTime.isAfter(_now())) {
      _finishGame();
      return;
    }
    _score++;
    _tapStreak++;
    _notifyListeners();
  }

  void _finishGame() {
    if (!_isPlaying) return;
    _timer?.cancel();
    _timer = null;
    _gameEndTime = null;
    _remainingWhenPaused = null;
    _isPlaying = false;
    _hasFinished = true;
    _isNewPersonalBest = _score > _persistedHighScore;
    _secondsRemaining = 0;
    if (_isNewPersonalBest) {
      if (_score > _highScore) _highScore = _score;
      if (_pendingHighScore == null || _score > _pendingHighScore!) {
        _pendingHighScore = _score;
      }
      _highScoreSaveError = null;
    }
    _notifyListeners();

    if (_isNewPersonalBest) {
      unawaited(_savePendingHighScore());
    }
  }

  Future<void> retrySaveHighScore() async {
    if (_pendingHighScore == null || _isSavingHighScore) return;
    await _savePendingHighScore();
  }

  Future<void> _savePendingHighScore() async {
    if (_pendingHighScore == null || _isSavingHighScore) return;

    _isSavingHighScore = true;
    _highScoreSaveError = null;
    _notifyListeners();

    try {
      while (_pendingHighScore != null) {
        final score = _pendingHighScore!;
        final saved = await _highScoreStorage.saveHighScore(score);
        if (!saved) {
          throw StateError('The high score could not be saved.');
        }
        if (_disposed) return;
        if (score > _persistedHighScore) {
          _persistedHighScore = score;
        }
        if (_pendingHighScore == score) {
          _pendingHighScore = null;
        }
        _notifyListeners();
      }
    } catch (error) {
      if (_disposed) return;
      _highScoreSaveError = error;
    } finally {
      if (!_disposed) {
        _isSavingHighScore = false;
        _notifyListeners();
      }
    }
  }

  void _notifyListeners() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }
}

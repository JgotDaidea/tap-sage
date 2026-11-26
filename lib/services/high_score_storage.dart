import 'package:shared_preferences/shared_preferences.dart';

abstract interface class HighScoreStorage {
  Future<int> loadHighScore();

  Future<bool> saveHighScore(int score);
}

class SharedPreferencesHighScoreStorage implements HighScoreStorage {
  const SharedPreferencesHighScoreStorage();

  static const _highScoreKey = 'tap_sage_high_score';

  @override
  Future<int> loadHighScore() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getInt(_highScoreKey) ?? 0;
  }

  @override
  Future<bool> saveHighScore(int score) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setInt(_highScoreKey, score);
  }
}

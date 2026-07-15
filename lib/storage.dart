import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight local persistence for progress. Works fully offline.
class GameStorage {
  static const _kLevel = 'st_current_level';
  static const _kBest = 'st_best_score';
  static const _kCollection = 'st_collection';

  static final GameStorage instance = GameStorage._();
  GameStorage._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  int get currentLevel => _prefs?.getInt(_kLevel) ?? 1;

  Future<void> setCurrentLevel(int level) async {
    await _prefs?.setInt(_kLevel, level);
  }

  int get bestScore => _prefs?.getInt(_kBest) ?? 0;

  Future<void> setBestScore(int score) async {
    if (score > bestScore) {
      await _prefs?.setInt(_kBest, score);
    }
  }

  Set<String> get collection =>
      (_prefs?.getStringList(_kCollection) ?? const <String>[]).toSet();

  Future<void> addToCollection(String artifactId) async {
    final current = collection..add(artifactId);
    await _prefs?.setStringList(_kCollection, current.toList());
  }
}

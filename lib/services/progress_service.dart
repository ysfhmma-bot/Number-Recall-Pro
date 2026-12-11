import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_progress.dart';

class ProgressService {
  ProgressService(this._prefs);

  static const _storageKey = 'player_progress_v1';

  final SharedPreferences _prefs;

  static Future<ProgressService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return ProgressService(prefs);
  }

  PlayerProgress load() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const PlayerProgress();
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return PlayerProgress.fromJson(decoded);
    } catch (_) {
      return const PlayerProgress();
    }
  }

  Future<void> save(PlayerProgress progress) async {
    await _prefs.setString(_storageKey, jsonEncode(progress.toJson()));
  }
}

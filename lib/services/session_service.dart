
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class SessionService {
  static const _nameKey = 'playerName';
  static const _playerKey = 'currentPlayer';
  static const _historyKey = 'matchHistory';

  static final SessionService _instance = SessionService._();
  factory SessionService() => _instance;
  SessionService._();

  //Player name 
  Future<String?> getSavedName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nameKey);
  }

  Future<void> saveName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name);
  }

  //  Current player identity 
  Future<Map<String, String>> getOrCreatePlayer(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_playerKey);
    if (raw != null) {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      // Update name if changed
      if (data['name'] != name) {
        data['name'] = name;
        await prefs.setString(_playerKey, jsonEncode(data));
      }
      return {'id': data['id'] as String, 'name': data['name'] as String};
    }
    final id = 'player_${Uuid().v4().substring(0, 8)}';
    final player = {'id': id, 'name': name};
    await prefs.setString(_playerKey, jsonEncode(player));
    return player;
  }

  // Match history 
  Future<List<Map<String, dynamic>>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(
        (jsonDecode(raw) as List).map((e) => e as Map<String, dynamic>));
  }

  Future<void> addHistoryEntry(Map<String, dynamic> entry) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();
    history.insert(0, entry);
    // Keep last 20 games only
    final trimmed = history.take(20).toList();
    await prefs.setString(_historyKey, jsonEncode(trimmed));
  }
}

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tasbih_session.dart';

class StorageService {
  static const _historyKey = 'tasbih_history';

  // Load all saved sessions
  static Future<List<TasbihSession>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_historyKey);
    if (jsonStr == null) return [];

    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((item) => TasbihSession.fromJson(item)).toList();
  }

  // Save a new session to history
  static Future<void> saveSession(TasbihSession session) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getHistory();

    history.insert(0, session); // Add newest first

    // Keep only the last 100 sessions
    if (history.length > 100) {
      history.removeRange(100, history.length);
    }

    final encoded = json.encode(history.map((s) => s.toJson()).toList());
    await prefs.setString(_historyKey, encoded);
  }

  // Delete all history
  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}

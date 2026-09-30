import 'dart:convert';

import 'package:pillcheck/models/identify_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract final class HistoryStore {
  static const _key = 'scan_history_v1';

  static Future<List<HistoryEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.confirmedAt.compareTo(a.confirmedAt));
  }

  static Future<void> save(List<HistoryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_key, encoded);
  }

  static Future<void> add(HistoryEntry entry) async {
    final list = await load();
    list.insert(0, entry);
    await save(list);
  }

  static Future<void> remove(String id) async {
    final list = await load();
    list.removeWhere((entry) => entry.id == id);
    await save(list);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

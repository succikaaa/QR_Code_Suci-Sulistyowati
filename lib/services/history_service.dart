import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_item.dart';

class HistoryService {
  HistoryService._internal();
  static final HistoryService instance = HistoryService._internal();

  static const _key = 'qr_history';

  final ValueNotifier<List<HistoryItem>> items = ValueNotifier([]);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final list = HistoryItem.decodeList(raw);
        list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        items.value = list;
      } catch (_) {
        items.value = [];
      }
    }
  }

  Future<void> add(HistoryItem item) async {
    final updated = [item, ...items.value];
    items.value = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, HistoryItem.encodeList(updated));
  }

  Future<void> clear() async {
    items.value = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

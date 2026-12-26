import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/stock.dart';

class WatchlistStore extends ChangeNotifier {
  static const _key = 'watchlist';

  final List<WatchStock> _items = [];

  List<WatchStock> get items => List.unmodifiable(_items);

  bool contains(String secid) => _items.any((s) => s.secid == secid);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      _items
        ..clear()
        ..addAll(list
            .whereType<Map>()
            .map((e) => WatchStock.fromJson(Map<String, dynamic>.from(e))));
      notifyListeners();
    } catch (_) {
      // 数据损坏时忽略，保持空列表
    }
  }

  Future<void> add(WatchStock stock) async {
    if (contains(stock.secid)) return;
    _items.add(stock);
    notifyListeners();
    await _save();
  }

  Future<void> remove(String secid) async {
    _items.removeWhere((s) => s.secid == secid);
    notifyListeners();
    await _save();
  }

  Future<void> clearAll() async {
    _items.clear();
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_items.map((e) => e.toJson()).toList()));
  }
}

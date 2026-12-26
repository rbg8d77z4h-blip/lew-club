import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/membership.dart';
import 'notification_service.dart';

class MembershipStore extends ChangeNotifier {
  static const _key = 'memberships';

  final List<Membership> _items = [];

  List<Membership> get items {
    final list = [..._items]..sort((a, b) => a.expiry.compareTo(b.expiry));
    return list;
  }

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
            .map((e) => Membership.fromJson(Map<String, dynamic>.from(e))));
      notifyListeners();
      for (final m in _items) {
        await _schedule(m);
      }
    } catch (_) {
      // 数据损坏时忽略
    }
  }

  Future<void> save(Membership m) async {
    final i = _items.indexWhere((e) => e.id == m.id);
    if (i >= 0) {
      _items[i] = m;
    } else {
      _items.add(m);
    }
    notifyListeners();
    await _persist();
    await _schedule(m);
  }

  Future<void> remove(String id) async {
    final target = _items.where((e) => e.id == id).toList();
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
    await _persist();
    for (final m in target) {
      await NotificationService.cancel(m.notifId);
    }
  }

  Future<void> clearAll() async {
    final all = List<Membership>.from(_items);
    _items.clear();
    notifyListeners();
    await _persist();
    for (final m in all) {
      await NotificationService.cancel(m.notifId);
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  Future<void> _schedule(Membership m) async {
    final remindAt = m.expiry.subtract(Duration(days: m.notifyDays));
    await NotificationService.scheduleExpiryReminder(
      id: m.notifId,
      name: m.name,
      date: remindAt,
    );
  }
}

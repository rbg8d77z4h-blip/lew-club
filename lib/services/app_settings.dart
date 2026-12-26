import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';

class AppSettings extends ChangeNotifier {
  static const _pushKey = 'news_push_enabled';

  bool _newsPushEnabled = false;
  bool get newsPushEnabled => _newsPushEnabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _newsPushEnabled = prefs.getBool(_pushKey) ?? false;
    notifyListeners();
  }

  Future<bool> setNewsPushEnabled(bool value) async {
    if (value) {
      final granted = await NotificationService.requestPermission();
      if (!granted) return false;
      await NotificationService.scheduleDailyNews();
    } else {
      await NotificationService.cancel(1001);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pushKey, value);
    _newsPushEnabled = value;
    notifyListeners();
    return true;
  }
}

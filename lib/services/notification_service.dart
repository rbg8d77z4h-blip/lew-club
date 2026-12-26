import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// 本地通知服务。所有调用都会捕获异常，测试环境（无平台通道）下静默失败。
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'lew_club',
      'Lew Club 提醒',
      channelDescription: '新闻与到期提醒',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static void _ensureTz() {
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
    } catch (_) {
      // 忽略
    }
  }

  static Future<void> init() async {
    try {
      _ensureTz();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      await _plugin.initialize(
        settings: const InitializationSettings(android: android, iOS: darwin),
      );
    } catch (_) {
      // 忽略：测试环境或平台不支持
    }
  }

  static Future<bool> requestPermission() async {
    try {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final granted =
            await ios.requestPermissions(alert: true, badge: true, sound: true);
        return granted ?? false;
      }
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> scheduleDailyNews({int hour = 9, int minute = 0}) async {
    try {
      _ensureTz();
      final now = tz.TZDateTime.now(tz.local);
      var scheduled =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        id: 1001,
        title: 'Lew Club 早报',
        body: '全球最新重大新闻已更新，点击查看',
        scheduledDate: scheduled,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      // 忽略
    }
  }

  static Future<void> scheduleExpiryReminder({
    required int id,
    required String name,
    required DateTime date,
  }) async {
    try {
      _ensureTz();
      final now = tz.TZDateTime.now(tz.local);
      final scheduled =
          tz.TZDateTime(tz.local, date.year, date.month, date.day, 9, 0);
      if (scheduled.isBefore(now)) return;
      await _plugin.zonedSchedule(
        id: id,
        title: '会员到期提醒',
        body: '$name 即将到期',
        scheduledDate: scheduled,
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // 忽略
    }
  }

  static Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (_) {
      // 忽略
    }
  }

  static Future<void> showTest() async {
    try {
      await _plugin.show(
        id: 1002,
        title: '测试通知',
        body: 'Lew Club 通知功能正常',
        notificationDetails: _details,
      );
    } catch (_) {
      // 忽略
    }
  }
}

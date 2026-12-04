import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<bool>? _initialized;

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<bool> _initialize() async {
    tz_data.initializeTimeZones();
    return await _plugin.initialize(
          const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            macOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ),
        ) ??
        false;
  }

  static Future<void> initialize() async {
    if (!kIsWeb &&
        (supported || defaultTargetPlatform == TargetPlatform.macOS)) {
      await (_initialized ??= _initialize());
    }
  }

  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (kIsWeb ||
        (!supported && defaultTargetPlatform != TargetPlatform.macOS)) {
      return;
    }
    if (!await (_initialized ??= _initialize())) return;
    await _plugin.show(
      0,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails('feed_updates', 'Feed updates'),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
    );
  }

  static Future<bool> remind(String userId, String venueId, String name) async {
    if (!supported || !await (_initialized ??= _initialize())) return false;
    final allowed =
        await _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission() ??
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ??
        false;
    if (!allowed) return false;
    final id = '$userId/$venueId'.codeUnits.fold(
      0,
      (hash, byte) => (hash * 31 + byte) & 0x7fffffff,
    );
    await _plugin.zonedSchedule(
      id,
      'How was your meal?',
      'Share a quick review of $name.',
      tz.TZDateTime.now(tz.UTC).add(const Duration(hours: 3)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'visit_reminders',
          'Visit reminders',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    return true;
  }
}

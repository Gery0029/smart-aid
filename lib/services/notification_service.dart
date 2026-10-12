import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();
    final info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(initSettings);

    const androidChannel = AndroidNotificationChannel(
      'med_channel',
      'Medication Reminders',
      description: 'Reminders for your medications',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await android?.createNotificationChannel(androidChannel);
    await android?.requestNotificationsPermission();

    // Request exact alarm permission anyway (harmless if denied)
    final alarmStatus = await Permission.scheduleExactAlarm.status;
    if (!alarmStatus.isGranted) {
      await Permission.scheduleExactAlarm.request();
    }

    // Request battery optimization exemption
    if (!await Permission.ignoreBatteryOptimizations.isGranted) {
      await Permission.ignoreBatteryOptimizations.request();
    }

    _initialized = true;
  }

  static Future<String> requestExactAlarmPermission() async {
    try {
      final status = await Permission.scheduleExactAlarm.status;
      debugPrint('[NotificationService] Before request: $status');

      if (status.isGranted) return 'Already granted ✓';

      final result = await Permission.scheduleExactAlarm.request();
      debugPrint('[NotificationService] After request: $result');

      if (result.isGranted) return 'Granted ✓';
      if (result.isPermanentlyDenied) {
        return 'Denied permanently. Open app settings manually.';
      }
      return 'Result: $result';
    } catch (e) {
      debugPrint('[NotificationService] Error: $e');
      return 'Error: $e';
    }
  }

  static Future<void> testImmediate() async {
    await init();
    final when = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));
    debugPrint('[NotificationService] TEST notification at $when');

    await _plugin.zonedSchedule(
      99999,
      'Test Notification',
      'If you see this, notifications work!',
      when,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'med_channel',
          'Medication Reminders',
          channelDescription: 'Reminders for your medications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.alarm,
          fullScreenIntent: true,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      // FORCED to inexact — bypasses the exact alarm permission entirely
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> showNow() async {
    await init();
    debugPrint('[NotificationService] Showing immediate notification');

    await _plugin.show(
      88888,
      'Immediate Test',
      'This is a direct notification',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'med_channel',
          'Medication Reminders',
          channelDescription: 'Reminders for your medications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
    );

    debugPrint('[NotificationService] show() returned');
  }

  static Future<void> scheduleDaily({
    required int id,
    required String medName,
    required String dosage,
    required int hour,
    required int minute,
  }) async {
    await init();

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    debugPrint(
      '[NotificationService] Scheduling "$medName" for $scheduled (inexact mode)',
    );

    await _plugin.zonedSchedule(
      id,
      'Medication Reminder',
      'Time to take $medName ($dosage)',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'med_channel',
          'Medication Reminders',
          channelDescription: 'Reminders for your medications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.alarm,
          fullScreenIntent: true,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      // FORCED to inexact — bypasses the exact alarm permission entirely
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }
}

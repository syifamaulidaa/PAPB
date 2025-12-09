import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart'; 
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    
    String timeZoneName = 'Asia/Jakarta'; 

    try {
      final int offsetHours = DateTime.now().timeZoneOffset.inHours;

      if (offsetHours == 7) {
        timeZoneName = 'Asia/Jakarta';
      } else if (offsetHours == 8) {
        timeZoneName = 'Asia/Makassar';
      } else if (offsetHours == 9) {
        timeZoneName = 'Asia/Jayapura';
      } else {
        try {
          var sysTz = await FlutterTimezone.getLocalTimezone();
          timeZoneName = sysTz.toString();
        } catch (_) {
        }
      }
      
    } catch (e) {
      print("Error detecting timezone offset: $e");
    }

    try {
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      try {
        final int offsetHours = DateTime.now().timeZoneOffset.inHours;
        if (offsetHours == 8) {
           tz.setLocalLocation(tz.getLocation('Asia/Makassar'));
        } else {
           tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
        }
      } catch (_) {
      }
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: android, iOS: ios);

    final androidPlugin = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
    }

    await _flutterLocalNotificationsPlugin.initialize(settings);
  }

  tz.TZDateTime _nextInstanceOfTime(String time, int repeatDays) {
    final now = tz.TZDateTime.now(tz.local);
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      if (repeatDays == 7) {
        scheduledDate = scheduledDate.add(const Duration(days: 7));
      } else {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }
    }
    
    return scheduledDate;
  }

  Future<void> scheduleRepeatingNotification({
    required int id,
    required String title,
    required String body,
    required String time,
    required int repeatDays,
  }) async {
    await cancelNotification(id);

    final scheduledTime = _nextInstanceOfTime(time, repeatDays);

    final vibrationPatternData = Int64List.fromList([0, 1000, 500, 1000]);

    final androidDetails = AndroidNotificationDetails(
      'growstroberi_reminders_v7',
      'GrowStrawberry Reminders',
      channelDescription: 'Channel for GrowStrawberry care reminders',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'Waktunya perawatan stroberi!',
      vibrationPattern: vibrationPatternData,
      visibility: NotificationVisibility.public,
      playSound: true,
      icon: '@mipmap/ic_launcher',
    );

    final platformDetails = NotificationDetails(android: androidDetails);

    DateTimeComponents? matchComponent;
    if (repeatDays == 1) {
      matchComponent = DateTimeComponents.time;
    } else if (repeatDays == 7) {
      matchComponent = DateTimeComponents.dayOfWeekAndTime;
    } else {
      matchComponent = DateTimeComponents.time; 
    }

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: matchComponent,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }
}
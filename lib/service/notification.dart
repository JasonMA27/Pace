import 'package:flutter/foundation.dart' show kIsWeb;
// kIsWeb is true when the app runs in a web browser like Chrome. (flutter library)

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// the library that shows notifications on the phone.

import 'package:timezone/data/latest.dart' as tz_data;
// the time zone data. the library needs it to schedule a notification at a time.

import 'package:timezone/timezone.dart' as tz;
// tz.TZDateTime is a date and time that the notification library understands.

// shows a notification on the phone, even when the app is closed.
// this is a local notification. it needs no server and no internet.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
// the one object that talks to the phone about notifications.

  static const int reminderId = 1;
// the ID number of the reminder notification. we only keep one reminder at a time, so the number is always 1.

  static bool _ready = false;
// true after init worked. if it is false, the other functions do nothing, so the app never crashes.

  static Future<void> init() async {
// run this once when the app starts.
    if (kIsWeb) return;
// notifications do not work in Chrome. do nothing there.

    tz_data.initializeTimeZones();
// load the time zone data.

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
// on Android, use the app icon as the notification icon.
    const ios = DarwinInitializationSettings();
// on iPhone, this also asks the user for permission.

    await _plugin.initialize(const InitializationSettings(android: android, iOS: ios));
// start the notification library with these settings.

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
// the Android only part of the library. it is null on other phones.
    await androidPlugin?.requestNotificationsPermission();
// Android 13 or newer asks the user: allow notifications? ?. means only if it exists.

    _ready = true;
  }

  static Future<void> scheduleReminder({required String taskTitle, required Duration after}) async {
// ask the phone to show a notification after some time. the phone keeps it even if the app is closed.
    if (!_ready) return;
// init did not work (for example in Chrome), so do nothing.

    await _plugin.zonedSchedule(
      reminderId,
      'Ready when you are',
// the notification title.
      taskTitle,
// the notification text is the task the user wanted to start.
      tz.TZDateTime.now(tz.local).add(after),
// the time to show it: now plus the waiting time. (30 minutes)
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'reminder_channel',
          'Reminders',
          channelDescription: 'Gentle reminders to start your task',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
// how it looks. importance high makes it pop up and make a sound.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
// inexact means the phone may show it a few minutes late to save battery, but it needs no special permission.
// for an exact time, use exactAllowWhileIdle. then the user must allow exact alarms in Android settings.
    );
  }

  static Future<void> cancelReminder() async {
// remove the reminder that has not been shown yet.
    if (!_ready) return;
    await _plugin.cancel(reminderId);
  }
}
// end
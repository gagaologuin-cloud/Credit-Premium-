import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:just_audio/just_audio.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../config/theme.dart';
import '../models/credit_model.dart';
import '../screens/alarm_screen.dart';
import 'premium_service.dart';

class AlarmService {
  static final FlutterLocalNotificationsPlugin _p = FlutterLocalNotificationsPlugin();
  static final AudioPlayer _player = AudioPlayer();

  static const Map<String, String> sounds = {
    'Premium Ring': 'alarm',
    'Classic Bell': 'bell',
    'Gentle Chime': 'chime',
    'Phone Ring': 'phone_ring',
    'Loud Alarm': 'loud_alarm',
  };

  static String get soundName {
    final s = PremiumService.prefs.getString('alarmSound');
    return (s != null && sounds.containsKey(s)) ? s : 'Premium Ring';
  }

  // Custom tunes are Premium; free users always get the default.
  static String get _base => PremiumService.active ? sounds[soundName]! : 'alarm';

  static Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation(await FlutterTimezone.getLocalTimezone()));
      } catch (_) {}
      await _p.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: (r) => _open(r.payload),
      );
      final a = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await a?.requestNotificationsPermission();
      await a?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  /// Opens the alarm page when the app was launched by a full-screen alarm notification.
  static Future<void> handleLaunch() async {
    try {
      final d = await _p.getNotificationAppLaunchDetails();
      if (d?.didNotificationLaunchApp ?? false) _open(d!.notificationResponse?.payload);
    } catch (_) {}
  }

  static void _open(String? creditId) {
    if (creditId == null) return;
    navKey.currentState?.push(MaterialPageRoute(builder: (_) => AlarmScreen(creditId: creditId)));
  }

  static int _id(String s) => s.hashCode & 0x7fffffff;

  static Future<void> _show(Credit c, int id, tz.TZDateTime when, DateTimeComponents? match) {
    final base = _base;
    return _p.zonedSchedule(
      id,
      'Payment due: ${c.personName}',
      '${c.title} - ${money.format(c.remaining)} remaining',
      when,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'due_alarm_$base', 'Due Alarm ($base)',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          sound: RawResourceAndroidNotificationSound(base),
          playSound: true,
          enableVibration: true,
          visibility: NotificationVisibility.public,
          additionalFlags: Int32List.fromList(<int>[4]), // insistent: keeps ringing
        ),
        iOS: const DarwinNotificationDetails(presentSound: true, presentAlert: true),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: match,
      payload: c.id,
    );
  }

  static Future<void> schedule(Credit c) async {
    try {
      await cancel(c.id);
      if (c.status == 'Paid') return;
      DateTimeComponents? match;
      if (c.repeat == 'Daily') match = DateTimeComponents.time;
      if (c.repeat == 'Weekly') match = DateTimeComponents.dayOfWeekAndTime;
      if (c.repeat == 'Monthly') match = DateTimeComponents.dayOfMonthAndTime;
      if (match == null && c.due.isBefore(DateTime.now())) return;
      await _show(c, _id(c.id), tz.TZDateTime.from(c.due, tz.local), match);
    } catch (_) {}
  }

  static Future<void> snooze(Credit c, int minutes) async {
    try {
      await stopRing();
      await _p.cancel(_id(c.id));
      await _show(c, _id(c.id) ^ 1, tz.TZDateTime.now(tz.local).add(Duration(minutes: minutes)), null);
    } catch (_) {}
  }

  static Future<void> cancel(String id) async {
    try {
      await _p.cancel(_id(id));
      await _p.cancel(_id(id) ^ 1);
    } catch (_) {}
  }

  static Future<void> cancelAll() async {
    try { await _p.cancelAll(); } catch (_) {}
  }

  static Future<void> _play(String base) async {
    try {
      await _player.setAsset('assets/sounds/$base.wav');
      await _player.setLoopMode(LoopMode.all);
      await _player.play();
    } catch (_) {}
  }

  static Future<void> playRing() => _play(_base);

  static Future<void> preview(String name) => _play(sounds[name] ?? 'alarm');

  static Future<void> stopRing() async {
    try { await _player.stop(); } catch (_) {}
  }
}

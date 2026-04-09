import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Centralised notification helper built from the Oct 2025 Flutter
/// `flutter_local_notifications` guidelines for cross-platform usage.
class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _reminderId = 1001;
  static const int _alarmId = 2001;
  static const int _testReminderId = 9001;
  static const int _testAlarmId = 9002;

  bool _initialised = false;
  bool _timezoneInitialised = false;

  Future<void> initialise() async {
    if (_initialised) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');

    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      defaultPresentAlert: true,
      defaultPresentBadge: true,
      defaultPresentSound: true,
    );

    const initSettings =
        InitializationSettings(android: androidInit, iOS: darwinInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    await _configureAndroidChannels();
    _initialised = true;
  }

  Future<bool> ensurePermissions({bool promptIfDenied = false}) async {
    if (Platform.isAndroid) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl == null) return true;

      var granted = await androidImpl.areNotificationsEnabled() ?? true;
      if (!granted && promptIfDenied) {
        granted = await androidImpl.requestNotificationsPermission() ?? false;
      }
      if (granted) {
        await androidImpl.requestFullScreenIntentPermission();
        await androidImpl.requestExactAlarmsPermission();
      }
      return granted;
    }

    if (Platform.isIOS) {
      final iosImpl = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (iosImpl == null) return true;

      var granted = await iosImpl.checkPermissions();
      var isEnabled = granted?.isEnabled ?? false;
      if (!isEnabled && promptIfDenied) {
        isEnabled = await iosImpl.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      return isEnabled;
    }

    if (Platform.isMacOS) {
      final macImpl = _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      if (macImpl == null) return true;

      var granted = await macImpl.checkPermissions();
      var isEnabled = granted?.isEnabled ?? false;
      if (!isEnabled && promptIfDenied) {
        isEnabled = await macImpl.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      return isEnabled;
    }

    return true;
  }

  Future<bool> showReminderNow({
    String? title,
    String? body,
  }) async {
    final granted = await ensurePermissions(promptIfDenied: true);
    if (!granted) return false;
    await _plugin.cancel(_testReminderId);
    await _plugin.show(
      _testReminderId,
      title ?? 'Prépare ton réveil',
      body ?? 'Pense à programmer ton réveil WazeUp pour demain matin.',
      _buildReminderDetails(),
    );
    return true;
  }

  Future<bool> showAlarmNow({
    String? title,
    String? body,
    String? payload,
  }) async {
    final granted = await ensurePermissions(promptIfDenied: true);
    if (!granted) return false;
    await _plugin.cancel(_testAlarmId);
    await _plugin.show(
      _testAlarmId,
      title ?? 'Réveil WazeUp',
      body ?? 'Il est l’heure de te lever avec WazeUp !',
      _buildAlarmDetails(),
      payload: payload,
    );
    return true;
  }

  Future<bool> scheduleReminder(DateTime dateTime,
      {String? title, String? body}) async {
    final granted = await ensurePermissions();
    if (!granted) return false;
    await _initialiseTimezone();
    await _plugin.cancel(_reminderId);

    final tzDate = tz.TZDateTime.from(dateTime, tz.local);
    await _plugin.zonedSchedule(
      _reminderId,
      title ?? 'Prépare ton réveil',
      body ?? 'Pense à programmer ton réveil WazeUp pour demain matin.',
      tzDate,
      _buildReminderDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    return true;
  }

  Future<bool> scheduleAlarm(DateTime dateTime,
      {String? title, String? body, String? payload}) async {
    final granted = await ensurePermissions(promptIfDenied: true);
    if (!granted) return false;
    await _initialiseTimezone();
    await _plugin.cancel(_alarmId);

    final tzDate = tz.TZDateTime.from(dateTime, tz.local);
    await _plugin.zonedSchedule(
      _alarmId,
      title ?? 'Réveil WazeUp',
      body ?? 'Il est ${_formatTime(dateTime)} : en route vers ta journée !',
      tzDate,
      _buildAlarmDetails(ongoing: true),
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
    return true;
  }

  Future<void> cancelReminder() => _plugin.cancel(_reminderId);
  Future<void> cancelAlarm() => _plugin.cancel(_alarmId);

  Future<void> cancelAllTestNotifications() async {
    await _plugin.cancel(_testReminderId);
    await _plugin.cancel(_testAlarmId);
  }

  NotificationDetails _buildReminderDetails() {
    final androidDetails = AndroidNotificationDetails(
      'wazeup_evening_channel',
      'WazeUp Rappels',
      channelDescription: 'Rappels du soir pour préparer votre réveil WazeUp.',
      importance: Importance.high,
      priority: Priority.high,
      playSound: false,
      visibility: NotificationVisibility.public,
      ticker: 'WazeUp',
      largeIcon: const DrawableResourceAndroidBitmap('ic_stat_wazeup'),
      styleInformation: const BigTextStyleInformation(''),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: false,
      sound: null,
      interruptionLevel: InterruptionLevel.active,
    );

    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }

  NotificationDetails _buildAlarmDetails({bool ongoing = false}) {
    final androidDetails = AndroidNotificationDetails(
      'wazeup_alarm_channel',
      'WazeUp Réveil',
      channelDescription: 'Réveils programmés par WazeUp',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('ring'),
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      ticker: 'WazeUp',
      ongoing: ongoing,
      largeIcon: const DrawableResourceAndroidBitmap('ic_stat_wazeup'),
    );

    final iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: 'ring.caf',
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    return NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
  }

  Future<void> _configureAndroidChannels() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return;

    const reminderChannel = AndroidNotificationChannel(
      'wazeup_evening_channel',
      'WazeUp Rappels',
      description: 'Rappels du soir pour préparer votre réveil WazeUp.',
      importance: Importance.high,
      playSound: false,
    );

    const alarmChannel = AndroidNotificationChannel(
      'wazeup_alarm_channel',
      'WazeUp Réveil',
      description: 'Réveils programmés par WazeUp',
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('ring'),
    );

    await androidPlugin.createNotificationChannel(reminderChannel);
    await androidPlugin.createNotificationChannel(alarmChannel);
  }

  Future<void> _initialiseTimezone() async {
    if (_timezoneInitialised) return;
    tzdata.initializeTimeZones();
    final name = await FlutterTimezone.getLocalTimezone();
    try {
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
    _timezoneInitialised = true;
  }

  Future<void> _onNotificationResponse(
      NotificationResponse notificationResponse) async {
    // Hook reserved for future deep-link handling.
  }

  String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}

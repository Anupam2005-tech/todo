import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

import '../models/todo.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Initialize timezone
      tz.initializeTimeZones();
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
      debugPrint('[NotificationService] Timezone set to: ${timezoneInfo.identifier}');

      // Android settings
      const androidSettings = AndroidInitializationSettings(
        'ic_notification',
      );

      // iOS settings
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      final initResult = await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      debugPrint('[NotificationService] Plugin initialized: $initResult');

      // Create notification channel with sound
      await _createNotificationChannel();

      _initialized = true;
      debugPrint('[NotificationService] Initialization complete');
    } catch (e, stackTrace) {
      debugPrint('[NotificationService] ERROR during initialization: $e');
      debugPrint('[NotificationService] Stack trace: $stackTrace');
      // Still mark as initialized to avoid repeated failures blocking the app,
      // but log the error so it can be debugged.
      _initialized = true;
    }
  }

  Future<void> _createNotificationChannel() async {
    const androidChannel = AndroidNotificationChannel(
      'todo_reminder_v2',
      'Todo Reminders',
      description: 'Notifications for scheduled todo reminders',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
    );

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(androidChannel);
      debugPrint('[NotificationService] Notification channel created: ${androidChannel.id}');
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('[NotificationService] Notification tapped: ${response.payload}');
  }

  Future<bool> requestPermissions() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      // Request notification permission (Android 13+)
      final notificationGranted =
          await androidPlugin.requestNotificationsPermission();
      debugPrint('[NotificationService] Notification permission granted: $notificationGranted');

      // Request exact alarm permission (Android 12+)
      // This opens system settings — the user must manually toggle it on.
      await androidPlugin.requestExactAlarmsPermission();

      // Check if exact alarms are actually allowed
      final exactAlarmGranted = await _checkExactAlarmPermission();
      debugPrint('[NotificationService] Exact alarm permission granted: $exactAlarmGranted');

      return notificationGranted ?? false;
    }

    final iosPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    if (iosPlugin != null) {
      final granted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('[NotificationService] iOS permission granted: $granted');
      return granted ?? false;
    }

    return false;
  }

  /// Check if exact alarm scheduling is permitted on this device.
  Future<bool> _checkExactAlarmPermission() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin == null) return false;

    try {
      final canSchedule =
          await androidPlugin.canScheduleExactNotifications();
      return canSchedule ?? false;
    } catch (e) {
      debugPrint('[NotificationService] Error checking exact alarm permission: $e');
      return false;
    }
  }

  Future<void> showImmediateNotification(Todo todo) async {
    if (!_initialized || todo.id == null) {
      debugPrint('[NotificationService] Cannot show immediate notification: '
          'initialized=$_initialized, id=${todo.id}');
      return;
    }

    try {
      const androidDetails = AndroidNotificationDetails(
        'todo_reminder_v2',
        'Todo Reminders',
        channelDescription: 'Notifications for scheduled todo reminders',
        importance: Importance.max,
        priority: Priority.max,
        showWhen: true,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: false,
        category: AndroidNotificationCategory.alarm,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _plugin.show(
        id: todo.id!,
        title: '⏰ Todo Reminder',
        body: todo.title,
        notificationDetails: notificationDetails,
        payload: todo.id.toString(),
      );
      debugPrint('[NotificationService] Immediate notification shown for: ${todo.title}');
    } catch (e) {
      debugPrint('[NotificationService] ERROR showing immediate notification: $e');
    }
  }

  Future<void> scheduleNotification(Todo todo) async {
    if (!_initialized) {
      debugPrint('[NotificationService] Cannot schedule: not initialized');
      return;
    }

    if (todo.scheduledAt == null || todo.id == null) {
      debugPrint('[NotificationService] Cannot schedule: '
          'scheduledAt=${todo.scheduledAt}, id=${todo.id}');
      return;
    }

    final scheduledDate = todo.scheduledAt!;
    final now = DateTime.now();

    // Don't schedule notifications in the past
    if (scheduledDate.isBefore(now)) {
      debugPrint('[NotificationService] Skipping past notification: '
          'scheduled=$scheduledDate, now=$now');
      return;
    }

    try {
      final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);

      debugPrint('[NotificationService] Scheduling notification:');
      debugPrint('  ID: ${todo.id}');
      debugPrint('  Title: ${todo.title}');
      debugPrint('  Local DateTime: $scheduledDate');
      debugPrint('  TZ DateTime: $tzScheduledDate');
      debugPrint('  Now: $now');
      debugPrint('  Time until: ${scheduledDate.difference(now)}');

      const androidDetails = AndroidNotificationDetails(
        'todo_reminder_v2',
        'Todo Reminders',
        channelDescription: 'Notifications for scheduled todo reminders',
        importance: Importance.max,
        priority: Priority.max,
        showWhen: true,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: false,
        category: AndroidNotificationCategory.alarm,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Determine scheduling mode based on permission
      final canScheduleExact = await _checkExactAlarmPermission();
      final scheduleMode = canScheduleExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      debugPrint('[NotificationService] Using schedule mode: $scheduleMode '
          '(exact alarm permission: $canScheduleExact)');

      await _plugin.zonedSchedule(
        id: todo.id!,
        title: '⏰ Todo Reminder',
        body: todo.title,
        scheduledDate: tzScheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: scheduleMode,
        payload: todo.id.toString(),
      );

      debugPrint('[NotificationService] ✅ Notification scheduled successfully '
          'for ${todo.title} at $tzScheduledDate');

      // Verify it was actually scheduled by listing pending notifications
      final pending = await _plugin.pendingNotificationRequests();
      final found = pending.any((n) => n.id == todo.id);
      debugPrint('[NotificationService] Verification: notification ${todo.id} '
          'pending=$found (total pending: ${pending.length})');
    } catch (e, stackTrace) {
      debugPrint('[NotificationService] ERROR scheduling notification: $e');
      debugPrint('[NotificationService] Stack trace: $stackTrace');
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _plugin.cancel(id: id);
      debugPrint('[NotificationService] Cancelled notification: $id');
    } catch (e) {
      debugPrint('[NotificationService] ERROR cancelling notification $id: $e');
    }
  }

  /// Debug helper: list all pending notifications
  Future<void> debugListPending() async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      debugPrint('[NotificationService] === Pending notifications (${pending.length}) ===');
      for (final n in pending) {
        debugPrint('  ID: ${n.id}, Title: ${n.title}, Body: ${n.body}');
      }
    } catch (e) {
      debugPrint('[NotificationService] ERROR listing pending: $e');
    }
  }
}

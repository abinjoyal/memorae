import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Manages local notification initialization, permissions, and reminders.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const String _reminderChannelId = 'memorae_expiry_reminders';
  static const String _reminderChannelName = 'Expiry Reminders';
  static const String _reminderChannelDescription =
      'Notifications for upcoming document expirations.';

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    _reminderChannelId,
    _reminderChannelName,
    channelDescription: _reminderChannelDescription,
    importance: Importance.high,
    priority: Priority.high,
  );

  /// Initializes timezone data and the local notification plugin for Android.
  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings);
    _initialized = true;
  }

  /// Requests Android 13+ notification permission if applicable.
  Future<bool> requestPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    final granted = await androidPlugin.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Displays an immediate notification.
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();
    await _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(android: _androidDetails),
      payload: payload,
    );
  }

  /// Schedules a local notification at [scheduledDate] if it is in the future.
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    if (!scheduledDate.isAfter(DateTime.now())) return;
    await initialize();

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(android: _androidDetails),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  /// Cancels a scheduled or active notification by its predictable [id].
  Future<void> cancelReminder(int id) async {
    await _plugin.cancel(id);
  }

  /// Cancels all scheduled and active notifications.
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// Generates a deterministic positive 31-bit notification ID from a key.
  static int buildNotificationId(String documentId, int daysBefore) {
    final hash = Object.hash(documentId, daysBefore);
    return hash & 0x7FFFFFFF;
  }
}

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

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

  /// Initializes the local notification plugin for Android.
  Future<void> initialize() async {
    if (_initialized) return;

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

  /// Displays an immediate notification (useful for testing or instant alerts).
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();

    const androidDetails = AndroidNotificationDetails(
      _reminderChannelId,
      _reminderChannelName,
      channelDescription: _reminderChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    await _plugin.show(
      id,
      title,
      body,
      const NotificationDetails(android: androidDetails),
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


import 'package:permission_handler/permission_handler.dart';

/// Handles runtime permission checks and requests for MEMORAE.
class PermissionService {
  /// Checks whether notification permission is currently granted.
  Future<bool> isNotificationGranted() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  /// Requests notification permission on Android 13+ devices.
  Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) return true;

    final result = await Permission.notification.request();
    return result.isGranted;
  }

  /// Returns `true` if notification permission is permanently denied.
  Future<bool> isNotificationPermanentlyDenied() async {
    final status = await Permission.notification.status;
    return status.isPermanentlyDenied;
  }

  /// Opens the system application settings page.
  Future<bool> openSystemSettings() => openAppSettings();
}


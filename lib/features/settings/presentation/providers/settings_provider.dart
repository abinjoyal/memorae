import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/core/constants/storage_constants.dart';
import 'package:memorae/core/services/local_auth_service.dart';
import 'package:memorae/core/services/permission_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Application preferences state.
class SettingsState {
  const SettingsState({
    this.notificationsEnabled = false,
    this.biometricLockEnabled = false,
  });

  final bool notificationsEnabled;
  final bool biometricLockEnabled;

  SettingsState copyWith({
    bool? notificationsEnabled,
    bool? biometricLockEnabled,
  }) {
    return SettingsState(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
    );
  }
}

/// Manages persisted settings for notifications and optional biometric lock.
class SettingsNotifier extends AsyncNotifier<SettingsState> {
  final PermissionService _permissionService = PermissionService();
  final LocalAuthService _localAuthService = LocalAuthService();

  @override
  Future<SettingsState> build() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsState(
      notificationsEnabled:
          prefs.getBool(StorageConstants.keyNotificationsEnabled) ?? false,
      biometricLockEnabled:
          prefs.getBool(StorageConstants.keyBiometricLockEnabled) ?? false,
    );
  }

  Future<bool> toggleNotifications(bool enable) async {
    if (enable) {
      final granted = await _permissionService.requestNotificationPermission();
      if (!granted) return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(StorageConstants.keyNotificationsEnabled, enable);

    final current = state.valueOrNull ?? const SettingsState();
    state = AsyncData(current.copyWith(notificationsEnabled: enable));
    return true;
  }

  Future<bool> toggleBiometricLock(bool enable) async {
    if (enable) {
      final available = await _localAuthService.isBiometricAvailable();
      if (!available) return false;
      final authenticated = await _localAuthService.authenticate(
        reason: 'Confirm biometrics to enable MEMORAE lock',
      );
      if (!authenticated) return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(StorageConstants.keyBiometricLockEnabled, enable);

    final current = state.valueOrNull ?? const SettingsState();
    state = AsyncData(current.copyWith(biometricLockEnabled: enable));
    return true;
  }
}

/// Provides [SettingsState] and preference update actions.
final settingsProvider = AsyncNotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

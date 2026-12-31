import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/widgets/loading_widget.dart';
import 'package:memorae/features/settings/presentation/providers/settings_provider.dart';

/// Application settings screen for security, preferences, storage, and about.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _themeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System default',
    };
  }

  Future<void> _showThemeSheet(
    BuildContext context,
    WidgetRef ref,
    ThemeMode currentMode,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        Widget option(ThemeMode mode, String label, IconData icon) {
          final selected = mode == currentMode;
          return ListTile(
            leading: Icon(
              icon,
              color: selected ? AppColors.primaryGreen : AppColors.textSecondary,
            ),
            title: Text(label),
            trailing: selected
                ? const Icon(Icons.check, color: AppColors.primaryGreen)
                : null,
            onTap: () {
              ref.read(settingsProvider.notifier).setThemeMode(mode);
              Navigator.of(sheetContext).pop();
            },
          );
        }

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              option(ThemeMode.light, 'Light', Icons.light_mode_outlined),
              option(ThemeMode.dark, 'Dark', Icons.dark_mode_outlined),
              option(
                ThemeMode.system,
                'System default',
                Icons.brightness_auto_outlined,
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: settingsAsync.when(
          loading: () => const LoadingWidget(),
          error: (_, _) => const Center(child: Text('Unable to load settings')),
          data: (settings) {
            return ListView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              children: [
                Text(
                  'Security & Preferences',
                  style: AppTextStyles.subtitle.copyWith(
                    color: onSurface,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.palette_outlined,
                          color: AppColors.primaryGreen,
                        ),
                        title: const Text('Appearance'),
                        subtitle: Text(_themeLabel(settings.themeMode)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showThemeSheet(
                          context,
                          ref,
                          settings.themeMode,
                        ),
                      ),
                      const Divider(),
                      SwitchListTile(
                        secondary: const Icon(
                          Icons.fingerprint,
                          color: AppColors.primaryGreen,
                        ),
                        title: const Text('Biometric Lock'),
                        subtitle: const Text(
                          'Protect access using device biometrics',
                        ),
                        value: settings.biometricLockEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        onChanged: (value) async {
                          final ok = await ref
                              .read(settingsProvider.notifier)
                              .toggleBiometricLock(value);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Biometric authentication unavailable or cancelled.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(),
                      SwitchListTile(
                        secondary: const Icon(
                          Icons.notifications_outlined,
                          color: AppColors.primaryGreen,
                        ),
                        title: const Text('Notifications'),
                        subtitle: const Text(
                          'Allow local reminder notifications',
                        ),
                        value: settings.notificationsEnabled,
                        activeThumbColor: AppColors.primaryGreen,
                        onChanged: (value) async {
                          final ok = await ref
                              .read(settingsProvider.notifier)
                              .toggleNotifications(value);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Notification permission is required.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spacing2xl),
                Text(
                  'Data & Info',
                  style: AppTextStyles.subtitle.copyWith(
                    color: onSurface,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.storage_outlined,
                          color: AppColors.primaryGreen,
                        ),
                        title: const Text('Storage & Backup'),
                        subtitle: const Text('View local space & file count'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(RouteNames.storageBackup),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(
                          Icons.info_outline,
                          color: AppColors.primaryGreen,
                        ),
                        title: const Text('About MEMORAE'),
                        subtitle: const Text('Version & privacy details'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(RouteNames.about),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

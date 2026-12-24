import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/widgets/loading_widget.dart';
import 'package:memorae/features/settings/presentation/providers/settings_provider.dart';

/// Application settings screen for notifications, security, storage, and about.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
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
                  'Preferences & Security',
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingSm),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Expiry Notifications'),
                        subtitle: const Text(
                          'Receive local reminders before documents expire',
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
                      const Divider(),
                      SwitchListTile(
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
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spacing2xl),
                Text(
                  'Data & Info',
                  style: AppTextStyles.subtitle.copyWith(
                    color: AppColors.darkGreen,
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

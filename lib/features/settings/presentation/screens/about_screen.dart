import 'package:flutter/material.dart';
import 'package:memorae/core/constants/app_constants.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';

/// Screen displaying MEMORAE branding, version, capabilities, and privacy details.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About MEMORAE')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingXl),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen,
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusLg),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        size: 34,
                        color: AppColors.warmIvory,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    Text(
                      AppConstants.appName,
                      style: AppTextStyles.headingLarge.copyWith(
                        color: colorScheme.onSurface,
                        letterSpacing: 2.5,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      AppConstants.appTagline,
                      style: AppTextStyles.subtitle.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacingMd,
                        vertical: AppDimensions.spacingXs,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusFull),
                      ),
                      child: Text(
                        'Version ${AppConstants.appVersion}',
                        style: AppTextStyles.caption.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What MEMORAE Offers',
                      style: AppTextStyles.headingSmall.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    const _FeatureLine(
                      icon: Icons.folder_outlined,
                      text: 'Custom folders with grid & list views',
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    const _FeatureLine(
                      icon: Icons.attach_file,
                      text: 'PDF, Word, PPT, Excel, Photos, Camera & Notes',
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    const _FeatureLine(
                      icon: Icons.lock_outline,
                      text: 'App-private local storage & optional biometric lock',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spacingLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Privacy Promise',
                      style: AppTextStyles.headingSmall.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Text(
                      'MEMORAE works 100% offline. Your documents, folders, and notes stay private on your device and are never uploaded to external servers.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureLine extends StatelessWidget {
  const _FeatureLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryGreen),
        const SizedBox(width: AppDimensions.spacingMd),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

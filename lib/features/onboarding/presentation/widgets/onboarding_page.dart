import 'package:flutter/material.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';

/// Illustration variant for each onboarding slide.
enum OnboardingIllustrationType {
  documentsVault,
  organizedFolders,
  expiryReminders,
}

/// Immutable data model for a single onboarding slide.
class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.illustrationType,
  });

  final String title;
  final String description;
  final OnboardingIllustrationType illustrationType;
}

/// Reusable onboarding slide with responsive illustration, title, and description.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    required this.data,
    super.key,
  });

  final OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationHeight = (constraints.maxHeight * 0.52).clamp(
          180.0,
          340.0,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.screenPadding,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: illustrationHeight,
                  width: double.infinity,
                  child: _OnboardingIllustration(
                    type: data.illustrationType,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacing2xl),
                Text(
                  data.title,
                  style: AppTextStyles.headingMedium.copyWith(
                    color: AppColors.darkGreen,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                Text(
                  data.description,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OnboardingIllustration extends StatelessWidget {
  const _OnboardingIllustration({required this.type});

  final OnboardingIllustrationType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.sageGreen,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.divider),
      ),
      child: Center(
        child: switch (type) {
          OnboardingIllustrationType.documentsVault => _buildDocumentsVault(),
          OnboardingIllustrationType.organizedFolders =>
            _buildOrganizedFolders(),
          OnboardingIllustrationType.expiryReminders => _buildExpiryReminders(),
        },
      ),
    );
  }

  Widget _buildDocumentsVault() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 140,
          height: 184,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.darkGreen, width: 2),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.smartphone_rounded,
                size: 52,
                color: AppColors.primaryGreen,
              ),
              SizedBox(height: AppDimensions.spacingSm),
              Icon(
                Icons.verified_user_outlined,
                size: 24,
                color: AppColors.mutedGold,
              ),
            ],
          ),
        ),
        Positioned(
          right: 16,
          top: 12,
          child: _FloatingBadge(
            icon: Icons.picture_as_pdf_outlined,
            label: 'PDF',
            backgroundColor: AppColors.primaryGreen,
            foregroundColor: AppColors.white,
          ),
        ),
        Positioned(
          left: 16,
          bottom: 16,
          child: _FloatingBadge(
            icon: Icons.badge_outlined,
            label: 'ID',
            backgroundColor: AppColors.darkGreen,
            foregroundColor: AppColors.warmIvory,
          ),
        ),
      ],
    );
  }

  Widget _buildOrganizedFolders() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FolderTile(
              icon: Icons.folder_outlined,
              color: AppColors.primaryGreen,
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            _FolderTile(
              icon: Icons.folder_special_outlined,
              color: AppColors.darkGreen,
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        Container(
          width: 188,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingMd,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: AppColors.divider),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.description_outlined,
                color: AppColors.primaryGreen,
                size: 22,
              ),
              SizedBox(width: AppDimensions.spacingSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SkeletonBar(width: 92, color: AppColors.charcoal),
                    SizedBox(height: 6),
                    _SkeletonBar(width: 58, color: AppColors.divider),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpiryReminders() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 164,
          height: 164,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.divider),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 56,
                color: AppColors.primaryGreen,
              ),
              SizedBox(height: AppDimensions.spacingSm),
              _SkeletonBar(width: 72, color: AppColors.sageGreen),
            ],
          ),
        ),
        const Positioned(
          right: 12,
          top: 12,
          child: _FloatingBadge(
            icon: Icons.notifications_active_outlined,
            label: 'Alert',
            backgroundColor: AppColors.mutedGold,
            foregroundColor: AppColors.white,
          ),
        ),
        const Positioned(
          left: 12,
          bottom: 14,
          child: _FloatingBadge(
            icon: Icons.event_available_outlined,
            label: 'On Time',
            backgroundColor: AppColors.darkGreen,
            foregroundColor: AppColors.warmIvory,
          ),
        ),
      ],
    );
  }
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({
    required this.icon,
    required this.color,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 76,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.divider),
      ),
      child: Icon(icon, size: 36, color: color),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingXs + 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foregroundColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.width,
    required this.color,
  });

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
    );
  }
}


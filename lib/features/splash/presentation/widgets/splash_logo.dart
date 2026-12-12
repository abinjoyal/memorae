import 'package:flutter/material.dart';
import 'package:memorae/core/constants/app_constants.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';

/// Minimal brand emblem, title, and tagline for the Splash screen.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.primaryGreen,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(
              color: AppColors.sageGreen,
              width: 2,
            ),
          ),
          child: const Icon(
            Icons.description_outlined,
            size: 42,
            color: AppColors.warmIvory,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingXl),
        Text(
          AppConstants.appName,
          style: AppTextStyles.headingLarge.copyWith(
            color: AppColors.darkGreen,
            letterSpacing: 3.0,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        Text(
          AppConstants.appTagline,
          style: AppTextStyles.subtitle.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}


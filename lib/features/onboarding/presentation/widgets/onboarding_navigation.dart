import 'package:flutter/material.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';

/// Bottom navigation bar for onboarding slides.
///
/// - Page 1: Skip + Next
/// - Page 2: Back + Skip + Next
/// - Page 3: Back + Get Started
class OnboardingNavigation extends StatelessWidget {
  const OnboardingNavigation({
    required this.currentIndex,
    required this.pageCount,
    required this.isCompleting,
    required this.onBack,
    required this.onNext,
    required this.onSkip,
    required this.onGetStarted,
    super.key,
  });

  final int currentIndex;
  final int pageCount;
  final bool isCompleting;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onGetStarted;

  bool get _isFirstPage => currentIndex <= 0;
  bool get _isLastPage => currentIndex >= pageCount - 1;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (!_isFirstPage)
          TextButton(
            onPressed: isCompleting ? null : onBack,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              minimumSize: const Size(64, AppDimensions.buttonHeight),
              textStyle: AppTextStyles.button,
            ),
            child: const Text('Back'),
          ),
        if (!_isLastPage)
          TextButton(
            onPressed: isCompleting ? null : onSkip,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              minimumSize: const Size(64, AppDimensions.buttonHeight),
              textStyle: AppTextStyles.button,
            ),
            child: const Text('Skip'),
          ),
        const Spacer(),
        SizedBox(
          height: AppDimensions.buttonHeight,
          child: ElevatedButton(
            onPressed: isCompleting
                ? null
                : (_isLastPage ? onGetStarted : onNext),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(140, AppDimensions.buttonHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacing2xl,
              ),
            ),
            child: isCompleting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.white,
                    ),
                  )
                : Text(_isLastPage ? 'Get Started' : 'Next'),
          ),
        ),
      ],
    );
  }
}


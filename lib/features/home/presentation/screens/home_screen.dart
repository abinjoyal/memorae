import 'package:flutter/material.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_text_styles.dart';

/// Temporary Home screen for verifying main app navigation.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Center(
          child: Text(
            'HOME',
            style: AppTextStyles.headingLarge.copyWith(
              color: AppColors.darkGreen,
              letterSpacing: 2.0,
            ),
          ),
        ),
      ),
    );
  }
}


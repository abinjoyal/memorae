import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/features/splash/presentation/providers/splash_provider.dart';
import 'package:memorae/features/splash/presentation/widgets/splash_logo.dart';

/// Initial splash screen that displays MEMORAE branding while preparing the app.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<String>>(splashInitProvider, (previous, next) {
      next.whenData((route) {
        if (context.mounted) {
          context.go(route);
        }
      });
    });

    return const Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppDimensions.screenPadding),
          child: Column(
            children: [
              Spacer(),
              Center(child: SplashLogo()),
              Spacer(),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primaryGreen,
                ),
              ),
              SizedBox(height: AppDimensions.spacing2xl),
            ],
          ),
        ),
      ),
    );
  }
}


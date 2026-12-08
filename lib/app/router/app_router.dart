import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/features/folders/presentation/screens/create_folder_screen.dart';
import 'package:memorae/features/folders/presentation/screens/folder_details_screen.dart';
import 'package:memorae/features/folders/presentation/screens/folders_screen.dart';
import 'package:memorae/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:memorae/features/splash/presentation/screens/splash_screen.dart';

/// Creates the application [GoRouter] configuration.
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: RouteNames.splash,
    routes: [
      GoRoute(
        path: RouteNames.splash,
        name: RouteNames.splashName,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        name: RouteNames.onboardingName,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.folders,
        name: RouteNames.foldersName,
        builder: (context, state) => const FoldersScreen(),
      ),
      GoRoute(
        path: RouteNames.createFolder,
        name: RouteNames.createFolderName,
        builder: (context, state) => const CreateFolderScreen(),
      ),
      GoRoute(
        path: RouteNames.folderDetails,
        name: RouteNames.folderDetailsName,
        builder: (context, state) {
          final folderId = state.pathParameters['folderId'] ?? '';
          return FolderDetailsScreen(folderId: folderId);
        },
      ),
      GoRoute(
        path: RouteNames.reminders,
        name: RouteNames.remindersName,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Reminders',
        ),
      ),
      GoRoute(
        path: RouteNames.settings,
        name: RouteNames.settingsName,
        builder: (context, state) => const _PlaceholderScreen(
          title: 'Settings',
        ),
      ),
    ],
  );
}

/// Temporary placeholder screen until Reminders and Settings features are built.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(
          title,
          style: AppTextStyles.headingSmall.copyWith(
            color: AppColors.darkGreen,
          ),
        ),
      ),
    );
  }
}

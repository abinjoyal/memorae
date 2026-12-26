import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/features/documents/presentation/screens/add_document_screen.dart';
import 'package:memorae/features/documents/presentation/screens/document_details_screen.dart';
import 'package:memorae/features/documents/presentation/screens/edit_document_screen.dart';
import 'package:memorae/features/folders/presentation/screens/create_folder_screen.dart';
import 'package:memorae/features/folders/presentation/screens/folder_details_screen.dart';
import 'package:memorae/features/folders/presentation/screens/folders_screen.dart';
import 'package:memorae/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:memorae/features/reminders/presentation/screens/reminders_screen.dart';
import 'package:memorae/features/settings/presentation/screens/about_screen.dart';
import 'package:memorae/features/settings/presentation/screens/app_lock_screen.dart';
import 'package:memorae/features/settings/presentation/screens/settings_screen.dart';
import 'package:memorae/features/settings/presentation/screens/storage_backup_screen.dart';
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
        path: RouteNames.lock,
        name: RouteNames.lockName,
        builder: (context, state) => const AppLockScreen(),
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
        path: RouteNames.addDocument,
        name: RouteNames.addDocumentName,
        builder: (context, state) {
          final folderId = state.pathParameters['folderId'] ?? '';
          final mode = AddDocumentMode.fromQuery(
            state.uri.queryParameters['mode'],
          );
          return AddDocumentScreen(
            folderId: folderId,
            initialMode: mode,
          );
        },
      ),
      GoRoute(
        path: RouteNames.documentDetails,
        name: RouteNames.documentDetailsName,
        builder: (context, state) {
          final documentId = state.pathParameters['documentId'] ?? '';
          return DocumentDetailsScreen(documentId: documentId);
        },
      ),
      GoRoute(
        path: RouteNames.editDocument,
        name: RouteNames.editDocumentName,
        builder: (context, state) {
          final documentId = state.pathParameters['documentId'] ?? '';
          return EditDocumentScreen(documentId: documentId);
        },
      ),
      GoRoute(
        path: RouteNames.reminders,
        name: RouteNames.remindersName,
        builder: (context, state) => const RemindersScreen(),
      ),
      GoRoute(
        path: RouteNames.settings,
        name: RouteNames.settingsName,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.storageBackup,
        name: RouteNames.storageBackupName,
        builder: (context, state) => const StorageBackupScreen(),
      ),
      GoRoute(
        path: RouteNames.about,
        name: RouteNames.aboutName,
        builder: (context, state) => const AboutScreen(),
      ),
    ],
  );
}

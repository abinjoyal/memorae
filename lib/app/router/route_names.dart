/// Centralized route paths and names for MEMORAE navigation.
abstract final class RouteNames {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String folders = '/folders';
  static const String createFolder = '/create-folder';
  static const String folderDetails = '/folder-details/:folderId';
  static const String reminders = '/reminders';
  static const String settings = '/settings';

  static const String splashName = 'splash';
  static const String onboardingName = 'onboarding';
  static const String foldersName = 'folders';
  static const String createFolderName = 'createFolder';
  static const String folderDetailsName = 'folderDetails';
  static const String remindersName = 'reminders';
  static const String settingsName = 'settings';

  /// Builds the concrete path for a folder details route.
  static String folderDetailsPath(String folderId) =>
      '/folder-details/$folderId';
}

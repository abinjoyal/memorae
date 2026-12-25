/// Centralized route paths and names for MEMORAE navigation.
abstract final class RouteNames {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String folders = '/folders';
  static const String createFolder = '/create-folder';
  static const String folderDetails = '/folder-details/:folderId';
  static const String addDocument = '/add-document/:folderId';
  static const String documentDetails = '/document/:documentId';
  static const String editDocument = '/document/:documentId/edit';
  static const String reminders = '/reminders';
  static const String settings = '/settings';
  static const String storageBackup = '/storage-backup';
  static const String about = '/about';

  static const String splashName = 'splash';
  static const String onboardingName = 'onboarding';
  static const String foldersName = 'folders';
  static const String createFolderName = 'createFolder';
  static const String folderDetailsName = 'folderDetails';
  static const String addDocumentName = 'addDocument';
  static const String documentDetailsName = 'documentDetails';
  static const String editDocumentName = 'editDocument';
  static const String remindersName = 'reminders';
  static const String settingsName = 'settings';
  static const String storageBackupName = 'storageBackup';
  static const String aboutName = 'about';

  static String folderDetailsPath(String folderId) =>
      '/folder-details/$folderId';

  static String addDocumentPath(String folderId, {String mode = 'document'}) =>
      '/add-document/$folderId?mode=$mode';

  static String documentDetailsPath(String documentId) =>
      '/document/$documentId';

  static String editDocumentPath(String documentId) =>
      '/document/$documentId/edit';
}

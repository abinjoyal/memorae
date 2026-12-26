/// Storage, database, and file configuration constants.
abstract final class StorageConstants {
  // Database
  static const String databaseName = 'memorae.db';
  static const int databaseVersion = 1;

  // App-private subdirectories
  static const String documentsDirectoryName = 'memorae_documents';

  // Supported document file extensions (lowercase, without leading dot)
  static const Set<String> supportedImageExtensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
  };

  static const Set<String> supportedPdfExtensions = {
    'pdf',
  };

  static const Set<String> supportedOfficeExtensions = {
    'doc',
    'docx',
    'ppt',
    'pptx',
    'xls',
    'xlsx',
    'txt',
    'csv',
    'rtf',
  };

  static final Set<String> supportedDocumentExtensions = {
    ...supportedImageExtensions,
    ...supportedPdfExtensions,
    ...supportedOfficeExtensions,
  };

  // Max file size allowed per imported document (25 MB)
  static const int maxDocumentFileSizeBytes = 25 * 1024 * 1024;

  // Local preference / configuration keys
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyBiometricLockEnabled = 'biometric_lock_enabled';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyThemeMode = 'theme_mode';
}


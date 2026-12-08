/// Application-wide constants for MEMORAE.
abstract final class AppConstants {
  static const String appName = 'MEMORAE';
  static const String appTagline = 'Your Life, Organized.';
  static const String appVersion = '1.0.0';
  static const int buildNumber = 1;

  /// Default reminder lead days before document expiry.
  static const int defaultReminderDaysBefore = 7;

  /// Standard animation duration across UI transitions.
  static const Duration defaultAnimationDuration = Duration(milliseconds: 250);
}


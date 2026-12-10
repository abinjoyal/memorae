import 'package:intl/intl.dart';

/// Represents the expiry state of a document.
enum ExpiryStatus {
  none,
  valid,
  expiringSoon,
  expired,
}

/// Date formatting and expiry calculation helpers.
abstract final class AppDateUtils {
  static final DateFormat _shortDateFormat = DateFormat('dd MMM yyyy');

  /// Formats [date] as `dd MMM yyyy`, or returns `'No expiry'` when `null`.
  static String formatDate(DateTime? date, {String fallback = 'No expiry'}) {
    if (date == null) return fallback;
    return _shortDateFormat.format(date);
  }

  /// Calculates whole calendar days remaining from today until [expiryDate].
  ///
  /// Returns `null` if [expiryDate] is `null`.
  /// Negative values indicate the number of days past expiry.
  static int? daysRemaining(DateTime? expiryDate, {DateTime? now}) {
    if (expiryDate == null) return null;
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return target.difference(today).inDays;
  }

  /// Determines [ExpiryStatus] for [expiryDate] using [soonThresholdDays].
  static ExpiryStatus getExpiryStatus(
    DateTime? expiryDate, {
    int soonThresholdDays = 30,
    DateTime? now,
  }) {
    final remaining = daysRemaining(expiryDate, now: now);
    if (remaining == null) return ExpiryStatus.none;
    if (remaining < 0) return ExpiryStatus.expired;
    if (remaining <= soonThresholdDays) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.valid;
  }
}


/// Reusable form field validators for MEMORAE.
abstract final class Validators {
  /// Validates that [value] is non-null and non-empty after trimming.
  static String? requiredField(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates a document title.
  static String? documentName(String? value) {
    final requiredError = requiredField(value, fieldName: 'Document name');
    if (requiredError != null) return requiredError;

    final trimmed = value!.trim();
    if (trimmed.length < 2) {
      return 'Document name must be at least 2 characters';
    }
    if (trimmed.length > 100) {
      return 'Document name must be at most 100 characters';
    }
    return null;
  }

  /// Validates a folder name.
  static String? folderName(String? value) {
    final requiredError = requiredField(value, fieldName: 'Folder name');
    if (requiredError != null) return requiredError;

    final trimmed = value!.trim();
    if (trimmed.length < 2) {
      return 'Folder name must be at least 2 characters';
    }
    if (trimmed.length > 50) {
      return 'Folder name must be at most 50 characters';
    }
    return null;
  }

  /// Validates an optional or required expiry [date].
  static String? expiryDate(
    DateTime? date, {
    bool isRequired = false,
    bool allowPast = true,
  }) {
    if (date == null) {
      return isRequired ? 'Expiry date is required' : null;
    }

    if (!allowPast) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(date.year, date.month, date.day);
      if (target.isBefore(today)) {
        return 'Expiry date cannot be in the past';
      }
    }
    return null;
  }
}


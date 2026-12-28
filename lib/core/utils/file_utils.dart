import 'package:memorae/core/constants/storage_constants.dart';
import 'package:path/path.dart' as p;

/// Supported document file categories.
enum DocumentFileType {
  image,
  pdf,
  document,
  unknown,
}

/// File extension, type detection, validation, and size formatting helpers.
abstract final class FileUtils {
  /// Returns the lowercase extension without leading dot, or empty string.
  static String getExtension(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    if (ext.startsWith('.')) {
      return ext.substring(1);
    }
    return ext;
  }

  /// Identifies whether [filePath] is an image, PDF, office document, or unknown.
  static DocumentFileType getFileType(String filePath) {
    final ext = getExtension(filePath);
    if (StorageConstants.supportedImageExtensions.contains(ext)) {
      return DocumentFileType.image;
    }
    if (StorageConstants.supportedPdfExtensions.contains(ext)) {
      return DocumentFileType.pdf;
    }
    if (StorageConstants.supportedOfficeExtensions.contains(ext)) {
      return DocumentFileType.document;
    }
    return DocumentFileType.unknown;
  }

  /// Returns `true` if [filePath] has a supported image or PDF extension.
  static bool isSupportedFile(String filePath) {
    final ext = getExtension(filePath);
    return StorageConstants.supportedDocumentExtensions.contains(ext);
  }

  /// Formats [bytes] into a human-readable string (B, KB, MB, GB).
  static String formatFileSize(int bytes) {
    if (bytes < 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}


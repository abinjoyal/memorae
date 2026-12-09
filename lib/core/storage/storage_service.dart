import 'dart:io';

/// Abstract storage contract for managing document files.
///
/// Designed for local-first storage in Phase 1 and extensible
/// for future cloud storage providers (e.g., Google Drive, Supabase).
abstract interface class StorageService {
  /// Copies [sourceFile] into managed storage and returns the stored file path.
  Future<String> saveFile(File sourceFile);

  /// Replaces the file at [existingPath] with [newFile] and returns the new path.
  Future<String> replaceFile({
    required String existingPath,
    required File newFile,
  });

  /// Deletes the file at [filePath] if it exists.
  Future<void> deleteFile(String filePath);

  /// Returns `true` if a file exists at [filePath].
  Future<bool> fileExists(String filePath);

  /// Returns a [File] handle for [filePath], or `null` if it does not exist.
  Future<File?> getFile(String filePath);
}


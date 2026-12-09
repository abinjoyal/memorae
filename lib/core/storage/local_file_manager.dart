import 'dart:io';

import 'package:memorae/core/constants/storage_constants.dart';
import 'package:memorae/core/errors/app_exception.dart';
import 'package:memorae/core/storage/storage_service.dart';
import 'package:memorae/core/utils/file_utils.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Manages document files (PDFs and images) in app-private local storage.
///
/// Document binaries are stored on disk rather than inside SQLite.
class LocalFileManager implements StorageService {
  LocalFileManager({Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Uuid _uuid;

  Future<Directory> _getDocumentsDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final docsDir = Directory(
      p.join(appDir.path, StorageConstants.documentsDirectoryName),
    );
    if (!await docsDir.exists()) {
      await docsDir.create(recursive: true);
    }
    return docsDir;
  }

  @override
  Future<String> saveFile(File sourceFile) async {
    if (!await sourceFile.exists()) {
      throw const StorageException('Source file does not exist.');
    }

    final extension = FileUtils.getExtension(sourceFile.path);
    if (!FileUtils.isSupportedFile(sourceFile.path)) {
      throw StorageException(
        'Unsupported file type: ${extension.isEmpty ? 'unknown' : extension}.',
      );
    }

    final docsDir = await _getDocumentsDirectory();
    final uniqueFileName = '${_uuid.v4()}.$extension';
    final destinationPath = p.join(docsDir.path, uniqueFileName);

    final copiedFile = await sourceFile.copy(destinationPath);
    return copiedFile.path;
  }

  @override
  Future<String> replaceFile({
    required String existingPath,
    required File newFile,
  }) async {
    final newPath = await saveFile(newFile);
    await deleteFile(existingPath);
    return newPath;
  }

  @override
  Future<void> deleteFile(String filePath) async {
    if (filePath.isEmpty) return;
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<bool> fileExists(String filePath) async {
    if (filePath.isEmpty) return false;
    return File(filePath).exists();
  }

  @override
  Future<File?> getFile(String filePath) async {
    if (filePath.isEmpty) return null;
    final file = File(filePath);
    if (await file.exists()) {
      return file;
    }
    return null;
  }
}


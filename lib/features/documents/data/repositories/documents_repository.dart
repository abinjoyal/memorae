import 'dart:io';

import 'package:drift/drift.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/database/daos/documents_dao.dart';
import 'package:memorae/core/storage/storage_service.dart';
import 'package:memorae/core/utils/file_utils.dart';
import 'package:uuid/uuid.dart';

/// Repository coordinating document metadata (Drift) and binary files (Storage).
class DocumentsRepository {
  DocumentsRepository(
    this._documentsDao,
    this._storageService, {
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final DocumentsDao _documentsDao;
  final StorageService _storageService;
  final Uuid _uuid;

  Stream<List<Document>> watchDocumentsInFolder(String folderId) =>
      _documentsDao.watchDocumentsInFolder(folderId);

  Stream<List<Document>> watchAllDocuments() =>
      _documentsDao.watchAllDocuments();

  Future<Document?> getDocumentById(String id) =>
      _documentsDao.getDocumentById(id);

  Future<String> addDocument({
    required String folderId,
    required String title,
    required File sourceFile,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? notes,
  }) async {
    final savedPath = await _storageService.saveFile(sourceFile);
    final fileSizeBytes = await sourceFile.length();
    final fileType = FileUtils.getFileType(savedPath).name;
    final now = DateTime.now();
    final id = _uuid.v4();

    await _documentsDao.insertDocument(
      DocumentsCompanion.insert(
        id: id,
        folderId: folderId,
        title: title.trim(),
        filePath: savedPath,
        fileType: fileType,
        fileSizeBytes: Value(fileSizeBytes),
        issueDate: Value(issueDate),
        expiryDate: Value(expiryDate),
        notes: Value(notes?.trim().isEmpty ?? true ? null : notes!.trim()),
        createdAt: now,
        updatedAt: now,
      ),
    );
    return id;
  }

  Future<String> addNote({
    required String folderId,
    required String title,
    required String notes,
    DateTime? issueDate,
    DateTime? expiryDate,
  }) async {
    final now = DateTime.now();
    final id = _uuid.v4();

    await _documentsDao.insertDocument(
      DocumentsCompanion.insert(
        id: id,
        folderId: folderId,
        title: title.trim(),
        filePath: '',
        fileType: 'note',
        fileSizeBytes: const Value(0),
        issueDate: Value(issueDate),
        expiryDate: Value(expiryDate),
        notes: Value(notes.trim()),
        createdAt: now,
        updatedAt: now,
      ),
    );
    return id;
  }

  Future<void> updateDocument({
    required Document existing,
    required String title,
    File? replacementFile,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? notes,
  }) async {
    var updatedPath = existing.filePath;
    var updatedType = existing.fileType;
    var updatedSize = existing.fileSizeBytes;

    if (replacementFile != null) {
      updatedPath = await _storageService.replaceFile(
        existingPath: existing.filePath,
        newFile: replacementFile,
      );
      updatedType = FileUtils.getFileType(updatedPath).name;
      updatedSize = await replacementFile.length();
    }

    await _documentsDao.updateDocument(
      DocumentsCompanion(
        id: Value(existing.id),
        folderId: Value(existing.folderId),
        title: Value(title.trim()),
        filePath: Value(updatedPath),
        fileType: Value(updatedType),
        fileSizeBytes: Value(updatedSize),
        issueDate: Value(issueDate),
        expiryDate: Value(expiryDate),
        notes: Value(notes?.trim().isEmpty ?? true ? null : notes!.trim()),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> moveDocument({
    required Document existing,
    required String targetFolderId,
  }) async {
    await _documentsDao.updateDocument(
      DocumentsCompanion(
        id: Value(existing.id),
        folderId: Value(targetFolderId),
        title: Value(existing.title),
        filePath: Value(existing.filePath),
        fileType: Value(existing.fileType),
        fileSizeBytes: Value(existing.fileSizeBytes),
        issueDate: Value(existing.issueDate),
        expiryDate: Value(existing.expiryDate),
        notes: Value(existing.notes),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteDocument(Document document) async {
    await _documentsDao.deleteDocument(document.id);
    await _storageService.deleteFile(document.filePath);
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/app/providers/app_providers.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/storage/local_file_manager.dart';
import 'package:memorae/core/storage/storage_service.dart';
import 'package:memorae/features/documents/data/repositories/documents_repository.dart';

/// View mode for documents inside a folder.
enum DocumentViewMode { grid, list }

/// Sort field for documents inside a folder.
enum DocumentSortBy { dateModified, size, name, type }

/// Active view mode for [FolderDetailsScreen].
final documentViewModeProvider = StateProvider<DocumentViewMode>((ref) {
  return DocumentViewMode.grid;
});

/// Active sort field for [FolderDetailsScreen].
final documentSortByProvider = StateProvider<DocumentSortBy>((ref) {
  return DocumentSortBy.dateModified;
});

/// Active sort direction (`false` = Descending, `true` = Ascending).
final documentSortAscendingProvider = StateProvider<bool>((ref) => false);

/// Provides the local [StorageService] implementation.
final storageServiceProvider = Provider<StorageService>((ref) {
  return LocalFileManager();
});

/// Provides [DocumentsRepository] backed by [AppDatabase] and [StorageService].
final documentsRepositoryProvider = Provider<DocumentsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final storage = ref.watch(storageServiceProvider);
  return DocumentsRepository(db.documentsDao, storage);
});

/// Watches all documents inside [folderId].
final documentsInFolderProvider =
    StreamProvider.autoDispose.family<List<Document>, String>((ref, folderId) {
  return ref.watch(documentsRepositoryProvider).watchDocumentsInFolder(folderId);
});

/// Watches all documents across all folders.
final allDocumentsProvider = StreamProvider.autoDispose<List<Document>>((ref) {
  return ref.watch(documentsRepositoryProvider).watchAllDocuments();
});

/// Fetches a single document by its [id].
final documentByIdProvider =
    FutureProvider.autoDispose.family<Document?, String>((ref, id) {
  return ref.watch(documentsRepositoryProvider).getDocumentById(id);
});

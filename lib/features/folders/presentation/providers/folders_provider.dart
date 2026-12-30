import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/app/providers/app_providers.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/features/folders/data/repositories/folders_repository.dart';

/// Layout mode for displaying folders on [FoldersScreen].
enum FolderViewMode { grid, list }

/// Sort order for folders on [FoldersScreen].
enum FolderSortOrder { recent, aToZ }

/// Provides the active [FolderViewMode] (defaults to 3-column grid).
final folderViewModeProvider = StateProvider<FolderViewMode>((ref) {
  return FolderViewMode.grid;
});

/// Provides the active [FolderSortOrder] (defaults to most recent).
final folderSortOrderProvider = StateProvider<FolderSortOrder>((ref) {
  return FolderSortOrder.recent;
});

/// Provides [FoldersRepository] backed by [AppDatabase].
final foldersRepositoryProvider = Provider<FoldersRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return FoldersRepository(db.foldersDao);
});

/// Watches all user-created folders ordered by most recently updated.
final foldersStreamProvider = StreamProvider.autoDispose<List<Folder>>((ref) {
  return ref.watch(foldersRepositoryProvider).watchAllFolders();
});

/// Fetches a single folder by its [id].
final folderByIdProvider =
    FutureProvider.autoDispose.family<Folder?, String>((ref, id) {
  return ref.watch(foldersRepositoryProvider).getFolderById(id);
});

/// Watches the document count inside [folderId].
final folderDocumentCountProvider =
    StreamProvider.autoDispose.family<int, String>((ref, folderId) {
  return ref.watch(foldersRepositoryProvider).watchDocumentCount(folderId);
});

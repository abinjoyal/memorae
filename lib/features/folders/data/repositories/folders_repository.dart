import 'package:drift/drift.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/database/daos/folders_dao.dart';
import 'package:uuid/uuid.dart';

/// Repository handling local folder persistence via [FoldersDao].
class FoldersRepository {
  FoldersRepository(this._foldersDao, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();

  final FoldersDao _foldersDao;
  final Uuid _uuid;

  Stream<List<Folder>> watchAllFolders() => _foldersDao.watchAllFolders();

  Stream<int> watchDocumentCount(String folderId) =>
      _foldersDao.watchDocumentCount(folderId);

  Future<Folder?> getFolderById(String id) => _foldersDao.getFolderById(id);

  Future<String> createFolder({
    required String name,
    required String iconKey,
    required int colorValue,
  }) async {
    final now = DateTime.now();
    final id = _uuid.v4();
    await _foldersDao.insertFolder(
      FoldersCompanion.insert(
        id: id,
        name: name.trim(),
        iconKey: Value(iconKey),
        colorValue: Value(colorValue),
        createdAt: now,
        updatedAt: now,
      ),
    );
    return id;
  }

  Future<void> renameFolder({
    required Folder existing,
    required String newName,
  }) async {
    await _foldersDao.updateFolder(
      FoldersCompanion(
        id: Value(existing.id),
        name: Value(newName.trim()),
        iconKey: Value(existing.iconKey),
        colorValue: Value(existing.colorValue),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteFolder(String id) => _foldersDao.deleteFolder(id);
}

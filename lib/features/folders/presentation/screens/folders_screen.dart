import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/widgets/empty_state_widget.dart';
import 'package:memorae/core/widgets/loading_widget.dart';
import 'package:memorae/features/documents/presentation/providers/documents_provider.dart';
import 'package:memorae/features/documents/presentation/widgets/document_list_tile.dart';
import 'package:memorae/features/folders/presentation/providers/folders_provider.dart';
import 'package:memorae/features/folders/presentation/widgets/create_folder_bottom_sheet.dart';
import 'package:memorae/features/folders/presentation/widgets/folder_card.dart';

enum _FoldersMenuAction { toggleView, toggleSort, storage, settings }

/// Main application screen displaying folders with search, sort, rename & delete.
class FoldersScreen extends ConsumerStatefulWidget {
  const FoldersScreen({super.key});

  @override
  ConsumerState<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends ConsumerState<FoldersScreen> {
  bool _isSearching = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showFolderActions(Folder folder) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.drive_file_rename_outline,
                  color: AppColors.primaryGreen,
                ),
                title: const Text('Rename folder'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  showCreateFolderBottomSheet(context, folderToRename: folder);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: AppColors.error,
                ),
                title: const Text(
                  'Delete folder',
                  style: TextStyle(color: AppColors.error),
                ),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Delete Folder?'),
                      content: Text(
                        'Delete "${folder.name}" and all items inside it?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.of(dialogContext).pop(true),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await ref
                        .read(foldersRepositoryProvider)
                        .deleteFolder(folder.id);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final foldersAsync = ref.watch(foldersStreamProvider);
    final allDocsAsync = ref.watch(allDocumentsProvider);
    final viewMode = ref.watch(folderViewModeProvider);
    final sortOrder = ref.watch(folderSortOrderProvider);

    final onSurface = Theme.of(context).colorScheme.onSurface;
    final cardColor = Theme.of(context).cardColor;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenPadding,
                AppDimensions.spacingMd,
                AppDimensions.spacingSm,
                AppDimensions.spacingSm,
              ),
              child: _isSearching
                  ? Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            decoration: const InputDecoration(
                              hintText: 'Search folders, documents, notes...',
                              prefixIcon: Icon(Icons.search, size: 20),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: AppDimensions.spacingMd,
                                vertical: AppDimensions.spacingSm,
                              ),
                            ),
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          color: onSurface,
                          onPressed: () {
                            setState(() {
                              _isSearching = false;
                              _searchQuery = '';
                              _searchController.clear();
                            });
                          },
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Text(
                            'My Folders',
                            style: AppTextStyles.headingMedium.copyWith(
                              color: onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.search),
                          color: onSurface,
                          iconSize: AppDimensions.iconSizeMd,
                          tooltip: 'Search',
                          onPressed: () => setState(() => _isSearching = true),
                        ),
                        // IconButton(
                        //   icon: const Icon(Icons.notifications_outlined),
                        //   color: onSurface,
                        //   iconSize: AppDimensions.iconSizeMd,
                        //   tooltip: 'Reminders',
                        //   onPressed: () => context.push(RouteNames.reminders),
                        // ),
                        PopupMenuButton<_FoldersMenuAction>(
                          icon: Icon(
                            Icons.more_vert,
                            color: onSurface,
                            size: AppDimensions.iconSizeMd,
                          ),
                          tooltip: 'More options',
                          color: cardColor,
                          position: PopupMenuPosition.under,
                          constraints: const BoxConstraints(
                            minWidth: 156,
                            maxWidth: 180,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMd,
                            ),
                          ),
                          onSelected: (action) {
                            switch (action) {
                              case _FoldersMenuAction.toggleView:
                                ref
                                    .read(folderViewModeProvider.notifier)
                                    .state = viewMode == FolderViewMode.grid
                                    ? FolderViewMode.list
                                    : FolderViewMode.grid;
                              case _FoldersMenuAction.toggleSort:
                                ref
                                    .read(folderSortOrderProvider.notifier)
                                    .state = sortOrder == FolderSortOrder.recent
                                    ? FolderSortOrder.aToZ
                                    : FolderSortOrder.recent;
                              case _FoldersMenuAction.storage:
                                context.push(RouteNames.storageBackup);
                              case _FoldersMenuAction.settings:
                                context.push(RouteNames.settings);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: _FoldersMenuAction.toggleView,
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.spacingMd,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    viewMode == FolderViewMode.grid
                                        ? Icons.view_list_outlined
                                        : Icons.grid_view_outlined,
                                    size: 18,
                                    color: onSurface,
                                  ),
                                  const SizedBox(
                                    width: AppDimensions.spacingSm,
                                  ),
                                  Text(
                                    viewMode == FolderViewMode.grid
                                        ? 'List View'
                                        : 'Grid View',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontSize: 13,
                                      color: onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: _FoldersMenuAction.toggleSort,
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.spacingMd,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    sortOrder == FolderSortOrder.recent
                                        ? Icons.sort_by_alpha
                                        : Icons.access_time,
                                    size: 18,
                                    color: onSurface,
                                  ),
                                  const SizedBox(
                                    width: AppDimensions.spacingSm,
                                  ),
                                  Text(
                                    sortOrder == FolderSortOrder.recent
                                        ? 'Sort A to Z'
                                        : 'Sort Recent',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontSize: 13,
                                      color: onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuDivider(height: 8),
                            PopupMenuItem(
                              value: _FoldersMenuAction.storage,
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.spacingMd,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.storage_outlined,
                                    size: 18,
                                    color: onSurface,
                                  ),
                                  const SizedBox(
                                    width: AppDimensions.spacingSm,
                                  ),
                                  Text(
                                    'Storage',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontSize: 13,
                                      color: onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: _FoldersMenuAction.settings,
                              height: 38,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.spacingMd,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.settings_outlined,
                                    size: 18,
                                    color: onSurface,
                                  ),
                                  const SizedBox(
                                    width: AppDimensions.spacingSm,
                                  ),
                                  Text(
                                    'Settings',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      fontSize: 13,
                                      color: onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            Expanded(
              child: foldersAsync.when(
                loading: () => const LoadingWidget(),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    child: Text(
                      'Unable to load folders.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ),
                data: (folders) {
                  final query = _searchQuery.trim().toLowerCase();
                  if (query.isNotEmpty) {
                    final matchingFolders = folders
                        .where((f) => f.name.toLowerCase().contains(query))
                        .toList();
                    final allDocs = allDocsAsync.valueOrNull ?? const [];
                    final matchingDocs = allDocs
                        .where(
                          (d) =>
                              d.title.toLowerCase().contains(query) ||
                              (d.notes?.toLowerCase().contains(query) ?? false),
                        )
                        .toList();

                    if (matchingFolders.isEmpty && matchingDocs.isEmpty) {
                      return const EmptyStateWidget(
                        icon: Icons.search_off,
                        title: 'No results found',
                        description: 'Try a different folder or document name.',
                      );
                    }

                    return ListView(
                      padding: const EdgeInsets.all(
                        AppDimensions.screenPadding,
                      ),
                      children: [
                        if (matchingFolders.isNotEmpty) ...[
                          Text(
                            'Folders (${matchingFolders.length})',
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingSm),
                          ...matchingFolders.map(
                            (folder) => FolderCard(
                              folder: folder,
                              isListMode: true,
                              onLongPress: () => _showFolderActions(folder),
                              onTap: () => context.push(
                                RouteNames.folderDetailsPath(folder.id),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingLg),
                        ],
                        if (matchingDocs.isNotEmpty) ...[
                          Text(
                            'Documents & Notes (${matchingDocs.length})',
                            style: AppTextStyles.caption.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingSm),
                          ...matchingDocs.map(
                            (doc) => DocumentListTile(
                              document: doc,
                              onTap: () => context.push(
                                RouteNames.documentDetailsPath(doc.id),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  }

                  if (folders.isEmpty) {
                    return const EmptyStateWidget(
                      icon: Icons.folder_outlined,
                      title: 'No folders yet',
                      description:
                          'Create your first folder to organize your important documents.',
                    );
                  }

                  final sortedFolders = List<Folder>.of(folders);
                  if (sortOrder == FolderSortOrder.aToZ) {
                    sortedFolders.sort(
                      (a, b) =>
                          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                    );
                  }

                  if (viewMode == FolderViewMode.list) {
                    return ListView.separated(
                      padding: const EdgeInsets.all(
                        AppDimensions.screenPadding,
                      ),
                      itemCount: sortedFolders.length,
                      separatorBuilder: (_, _) => const Divider(height: 8),
                      itemBuilder: (context, index) {
                        final folder = sortedFolders[index];
                        return FolderCard(
                          folder: folder,
                          isListMode: true,
                          onLongPress: () => _showFolderActions(folder),
                          onTap: () => context.push(
                            RouteNames.folderDetailsPath(folder.id),
                          ),
                        );
                      },
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(AppDimensions.screenPadding),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: AppDimensions.spacingMd,
                          mainAxisSpacing: AppDimensions.spacingLg,
                          childAspectRatio: 0.88,
                        ),
                    itemCount: sortedFolders.length,
                    itemBuilder: (context, index) {
                      final folder = sortedFolders[index];
                      return FolderCard(
                        folder: folder,
                        onLongPress: () => _showFolderActions(folder),
                        onTap: () => context.push(
                          RouteNames.folderDetailsPath(folder.id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: AppColors.white,
        tooltip: 'New folder',
        onPressed: () => showCreateFolderBottomSheet(context),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}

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
import 'package:memorae/features/documents/presentation/widgets/document_grid_tile.dart';
import 'package:memorae/features/documents/presentation/widgets/document_list_tile.dart';
import 'package:memorae/features/folders/presentation/providers/folders_provider.dart';
import 'package:memorae/features/folders/presentation/widgets/radial_add_menu.dart';

enum _FolderMenuAction {
  gridView,
  listView,
  editSelect,
  sort,
  deleteFolder,
}

/// Screen displaying documents & notes inside a folder with Grid/List, Search, Sort & Edit.
class FolderDetailsScreen extends ConsumerStatefulWidget {
  const FolderDetailsScreen({
    required this.folderId,
    super.key,
  });

  final String folderId;

  @override
  ConsumerState<FolderDetailsScreen> createState() =>
      _FolderDetailsScreenState();
}

class _FolderDetailsScreenState extends ConsumerState<FolderDetailsScreen> {
  bool _isSearching = false;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  bool _isSelecting = false;
  final Set<String> _selectedIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _exitSelection() {
    setState(() {
      _isSelecting = false;
      _selectedIds.clear();
    });
  }

  Future<void> _deleteSelected(List<Document> allDocs) async {
    if (_selectedIds.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${_selectedIds.length} item(s)?'),
        content: const Text(
          'Selected documents and notes will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final repo = ref.read(documentsRepositoryProvider);
    final toDelete =
        allDocs.where((d) => _selectedIds.contains(d.id)).toList();
    for (final doc in toDelete) {
      await repo.deleteDocument(doc);
    }
    if (mounted) {
      _exitSelection();
    }
  }

  Future<void> _confirmDeleteFolder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Folder?'),
        content: const Text(
          'This will permanently delete this folder and any documents inside it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref.read(foldersRepositoryProvider).deleteFolder(widget.folderId);
    if (mounted) {
      context.pop();
    }
  }

  Future<void> _showSortSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLg),
        ),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final sortBy = ref.watch(documentSortByProvider);
            final ascending = ref.watch(documentSortAscendingProvider);

            Widget sortOption(DocumentSortBy value, String label) {
              final selected = sortBy == value;
              return ListTile(
                dense: true,
                title: Text(
                  label,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: selected ? AppColors.primaryGreen : AppColors.charcoal,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                trailing: selected
                    ? Icon(
                        ascending ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 18,
                        color: AppColors.primaryGreen,
                      )
                    : null,
                onTap: () {
                  if (selected) {
                    ref.read(documentSortAscendingProvider.notifier).state =
                        !ascending;
                  } else {
                    ref.read(documentSortByProvider.notifier).state = value;
                  }
                  Navigator.of(sheetContext).pop();
                },
              );
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingMd,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      dense: true,
                      title: Text(
                        'Sort',
                        style: AppTextStyles.headingSmall.copyWith(
                          color: AppColors.darkGreen,
                        ),
                      ),
                      subtitle: Text(
                        ascending ? 'Ascending' : 'Descending',
                        style: AppTextStyles.caption,
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.swap_vert,
                          color: AppColors.primaryGreen,
                        ),
                        onPressed: () {
                          ref
                              .read(documentSortAscendingProvider.notifier)
                              .state = !ascending;
                        },
                      ),
                    ),
                    const Divider(),
                    sortOption(DocumentSortBy.dateModified, 'Date modified'),
                    sortOption(DocumentSortBy.size, 'Size'),
                    sortOption(DocumentSortBy.name, 'Filename'),
                    sortOption(DocumentSortBy.type, 'Type'),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Document> _applyFilterAndSort(List<Document> docs) {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? List<Document>.of(docs)
        : docs
            .where((d) =>
                d.title.toLowerCase().contains(query) ||
                (d.notes?.toLowerCase().contains(query) ?? false))
            .toList();

    final sortBy = ref.watch(documentSortByProvider);
    final ascending = ref.watch(documentSortAscendingProvider);

    filtered.sort((a, b) {
      final cmp = switch (sortBy) {
        DocumentSortBy.dateModified => a.updatedAt.compareTo(b.updatedAt),
        DocumentSortBy.size => a.fileSizeBytes.compareTo(b.fileSizeBytes),
        DocumentSortBy.name =>
          a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        DocumentSortBy.type => a.fileType.compareTo(b.fileType),
      };
      return ascending ? cmp : -cmp;
    });
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final folderAsync = ref.watch(folderByIdProvider(widget.folderId));
    final docsAsync = ref.watch(documentsInFolderProvider(widget.folderId));
    final viewMode = ref.watch(documentViewModeProvider);
    final ascending = ref.watch(documentSortAscendingProvider);

    final rawDocs = docsAsync.valueOrNull ?? const <Document>[];
    final docs = _applyFilterAndSort(rawDocs);
    final colorScheme = Theme.of(context).colorScheme;
    final cardColor = Theme.of(context).cardColor;

    return Scaffold(
      appBar: _isSelecting
          ? AppBar(
              leadingWidth: 76,
              leading: TextButton(
                onPressed: _exitSelection,
                child: const Text('Cancel'),
              ),
              centerTitle: true,
              title: Text(
                _selectedIds.isEmpty
                    ? 'Select items'
                    : '${_selectedIds.length} selected',
                style: AppTextStyles.headingSmall,
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedIds.length == docs.length) {
                        _selectedIds.clear();
                      } else {
                        _selectedIds
                          ..clear()
                          ..addAll(docs.map((d) => d.id));
                      }
                    });
                  },
                  child: Text(
                    _selectedIds.length == docs.length && docs.isNotEmpty
                        ? 'None'
                        : 'Select all',
                  ),
                ),
              ],
            )
          : AppBar(
              title: _isSearching
                  ? TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Search in folder...',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        folderAsync.when(
                          data: (folder) => Text(
                            folder?.name ?? 'Folder Details',
                            style: AppTextStyles.headingSmall.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                          loading: () => const Text('Folder Details'),
                          error: (_, _) => const Text('Folder Details'),
                        ),
                        Text(
                          '${rawDocs.length} ${rawDocs.length == 1 ? 'item' : 'items'} in total',
                          style: AppTextStyles.caption.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
              actions: [
                if (_isSearching)
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _isSearching = false;
                        _searchQuery = '';
                        _searchController.clear();
                      });
                    },
                  )
                else ...[
                  IconButton(
                    icon: const Icon(Icons.search),
                    tooltip: 'Search',
                    onPressed: () => setState(() => _isSearching = true),
                  ),
                  PopupMenuButton<_FolderMenuAction>(
                    icon: const Icon(Icons.more_vert),
                    color: cardColor,
                    position: PopupMenuPosition.under,
                    constraints: const BoxConstraints(
                      minWidth: 168,
                      maxWidth: 196,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMd),
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case _FolderMenuAction.gridView:
                          ref.read(documentViewModeProvider.notifier).state =
                              DocumentViewMode.grid;
                        case _FolderMenuAction.listView:
                          ref.read(documentViewModeProvider.notifier).state =
                              DocumentViewMode.list;
                        case _FolderMenuAction.editSelect:
                          if (docs.isNotEmpty) {
                            setState(() => _isSelecting = true);
                          }
                        case _FolderMenuAction.sort:
                          _showSortSheet();
                        case _FolderMenuAction.deleteFolder:
                          _confirmDeleteFolder();
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _FolderMenuAction.gridView,
                        height: 40,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Grid view',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: viewMode == DocumentViewMode.grid
                                    ? AppColors.primaryGreen
                                    : colorScheme.onSurface,
                              ),
                            ),
                            if (viewMode == DocumentViewMode.grid)
                              const Icon(
                                Icons.check,
                                size: 18,
                                color: AppColors.primaryGreen,
                              ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: _FolderMenuAction.listView,
                        height: 40,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'List view',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: viewMode == DocumentViewMode.list
                                    ? AppColors.primaryGreen
                                    : colorScheme.onSurface,
                              ),
                            ),
                            if (viewMode == DocumentViewMode.list)
                              const Icon(
                                Icons.check,
                                size: 18,
                                color: AppColors.primaryGreen,
                              ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: _FolderMenuAction.editSelect,
                        height: 40,
                        child: Text(
                          'Edit',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      PopupMenuItem(
                        value: _FolderMenuAction.sort,
                        height: 46,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Sort',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  ascending ? 'Ascending' : 'Descending',
                                  style: AppTextStyles.caption
                                      .copyWith(fontSize: 11),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.unfold_more,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(height: 8),
                      PopupMenuItem(
                        value: _FolderMenuAction.deleteFolder,
                        height: 40,
                        child: Text(
                          'Delete folder',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
      body: SafeArea(
        child: Stack(
          children: [
            docsAsync.when(
              loading: () => const LoadingWidget(),
              error: (_, _) => const EmptyStateWidget(
                icon: Icons.error_outline,
                title: 'Unable to load documents',
                description: 'Please try reopening this folder.',
              ),
              data: (_) {
                if (docs.isEmpty) {
                  return EmptyStateWidget(
                    icon: Icons.description_outlined,
                    title: _searchQuery.isEmpty
                        ? 'No documents yet'
                        : 'No matching items',
                    description: _searchQuery.isEmpty
                        ? 'Tap + to add a photo, camera scan, PDF, or note.'
                        : 'Try a different search keyword.',
                  );
                }

                if (viewMode == DocumentViewMode.list) {
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.screenPadding,
                      AppDimensions.spacingSm,
                      AppDimensions.screenPadding,
                      96,
                    ),
                    itemCount: docs.length,
                    separatorBuilder: (_, _) => const Divider(height: 4),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      return DocumentListTile(
                        document: doc,
                        isSelecting: _isSelecting,
                        isSelected: _selectedIds.contains(doc.id),
                        onLongPress: () {
                          if (!_isSelecting) {
                            setState(() {
                              _isSelecting = true;
                              _selectedIds.add(doc.id);
                            });
                          }
                        },
                        onTap: () {
                          if (_isSelecting) {
                            _toggleSelection(doc.id);
                          } else {
                            context.push(RouteNames.documentDetailsPath(doc.id));
                          }
                        },
                      );
                    },
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.screenPadding,
                    AppDimensions.spacingSm,
                    AppDimensions.screenPadding,
                    96,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: AppDimensions.spacingMd,
                    mainAxisSpacing: AppDimensions.spacingMd,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return DocumentGridTile(
                      document: doc,
                      isSelecting: _isSelecting,
                      isSelected: _selectedIds.contains(doc.id),
                      onLongPress: () {
                        if (!_isSelecting) {
                          setState(() {
                            _isSelecting = true;
                            _selectedIds.add(doc.id);
                          });
                        }
                      },
                      onTap: () {
                        if (_isSelecting) {
                          _toggleSelection(doc.id);
                        } else {
                          context.push(RouteNames.documentDetailsPath(doc.id));
                        }
                      },
                    );
                  },
                );
              },
            ),
            if (!_isSelecting)
              RadialAddMenu(
                items: [
                  RadialMenuItem(
                    label: 'Camera',
                    icon: Icons.camera_alt_outlined,
                    onTap: () => context.push(
                      RouteNames.addDocumentPath(
                        widget.folderId,
                        mode: 'camera',
                      ),
                    ),
                  ),
                  RadialMenuItem(
                    label: 'Photo',
                    icon: Icons.photo_library_outlined,
                    onTap: () => context.push(
                      RouteNames.addDocumentPath(
                        widget.folderId,
                        mode: 'photo',
                      ),
                    ),
                  ),
                  RadialMenuItem(
                    label: 'Document',
                    icon: Icons.description_outlined,
                    onTap: () => context.push(
                      RouteNames.addDocumentPath(
                        widget.folderId,
                        mode: 'document',
                      ),
                    ),
                  ),
                  RadialMenuItem(
                    label: 'Notes',
                    icon: Icons.note_add_outlined,
                    onTap: () => context.push(
                      RouteNames.addDocumentPath(
                        widget.folderId,
                        mode: 'note',
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      bottomNavigationBar: _isSelecting
          ? SafeArea(
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: cardColor,
                  border: Border(
                    top: BorderSide(color: Theme.of(context).dividerColor),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: _selectedIds.isEmpty
                          ? null
                          : () => _deleteSelected(rawDocs),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

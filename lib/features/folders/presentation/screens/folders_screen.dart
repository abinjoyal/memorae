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
import 'package:memorae/features/folders/presentation/providers/folders_provider.dart';
import 'package:memorae/features/folders/presentation/widgets/folder_card.dart';

enum _FoldersMenuAction {
  toggleView,
  toggleSort,
  storage,
  settings,
}

/// Main application screen displaying the user's document folders.
class FoldersScreen extends ConsumerWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foldersAsync = ref.watch(foldersStreamProvider);
    final viewMode = ref.watch(folderViewModeProvider);
    final sortOrder = ref.watch(folderSortOrderProvider);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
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
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'My Folders',
                      style: AppTextStyles.headingMedium.copyWith(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    color: AppColors.darkGreen,
                    iconSize: AppDimensions.iconSizeMd,
                    tooltip: 'Create Folder',
                    onPressed: () => context.push(RouteNames.createFolder),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    color: AppColors.darkGreen,
                    iconSize: AppDimensions.iconSizeMd,
                    tooltip: 'Reminders',
                    onPressed: () => context.push(RouteNames.reminders),
                  ),
                  PopupMenuButton<_FoldersMenuAction>(
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppColors.darkGreen,
                      size: AppDimensions.iconSizeMd,
                    ),
                    tooltip: 'More options',
                    color: AppColors.white,
                    position: PopupMenuPosition.under,
                    constraints: const BoxConstraints(
                      minWidth: 156,
                      maxWidth: 180,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMd),
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case _FoldersMenuAction.toggleView:
                          ref.read(folderViewModeProvider.notifier).state =
                              viewMode == FolderViewMode.grid
                                  ? FolderViewMode.list
                                  : FolderViewMode.grid;
                        case _FoldersMenuAction.toggleSort:
                          ref.read(folderSortOrderProvider.notifier).state =
                              sortOrder == FolderSortOrder.recent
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
                              color: AppColors.darkGreen,
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            Text(
                              viewMode == FolderViewMode.grid
                                  ? 'List View'
                                  : 'Grid View',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 13,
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
                              color: AppColors.darkGreen,
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            Text(
                              sortOrder == FolderSortOrder.recent
                                  ? 'Sort A to Z'
                                  : 'Sort Recent',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 13,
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
                            const Icon(
                              Icons.storage_outlined,
                              size: 18,
                              color: AppColors.darkGreen,
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            Text(
                              'Storage',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 13,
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
                            const Icon(
                              Icons.settings_outlined,
                              size: 18,
                              color: AppColors.darkGreen,
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            Text(
                              'Settings',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 13,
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
                      padding:
                          const EdgeInsets.all(AppDimensions.screenPadding),
                      itemCount: sortedFolders.length,
                      separatorBuilder: (_, _) => const Divider(height: 8),
                      itemBuilder: (context, index) {
                        final folder = sortedFolders[index];
                        return FolderCard(
                          folder: folder,
                          isListMode: true,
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
    );
  }
}

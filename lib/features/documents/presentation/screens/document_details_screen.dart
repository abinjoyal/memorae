import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/date_utils.dart';
import 'package:memorae/core/utils/file_utils.dart';
import 'package:memorae/core/widgets/app_button.dart';
import 'package:memorae/core/widgets/empty_state_widget.dart';
import 'package:memorae/core/widgets/loading_widget.dart';
import 'package:memorae/features/documents/presentation/providers/documents_provider.dart';
import 'package:memorae/features/documents/presentation/screens/image_viewer_screen.dart';
import 'package:memorae/features/folders/presentation/providers/folders_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;

/// Screen displaying a stored document's preview, metadata, and open/edit/delete actions.
class DocumentDetailsScreen extends ConsumerWidget {
  const DocumentDetailsScreen({
    required this.documentId,
    super.key,
  });

  final String documentId;

  Future<void> _openFile(BuildContext context, Document doc) async {
    final file = File(doc.filePath);
    if (!await file.exists()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File not found on device.')),
        );
      }
      return;
    }

    final result = await OpenFilex.open(doc.filePath);
    if (result.type != ResultType.done && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message.isNotEmpty
                ? result.message
                : 'No app installed to open this file.',
          ),
        ),
      );
    }
  }

  Future<void> _showMoveFolderSheet(
    BuildContext context,
    WidgetRef ref,
    Document document,
  ) async {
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
            final foldersAsync = ref.watch(foldersStreamProvider);
            return SafeArea(
              child: foldersAsync.when(
                loading: () => const SizedBox(
                  height: 160,
                  child: LoadingWidget(),
                ),
                error: (_, _) => const Padding(
                  padding: EdgeInsets.all(AppDimensions.screenPadding),
                  child: Text('Unable to load folders'),
                ),
                data: (folders) {
                  final targets =
                      folders.where((f) => f.id != document.folderId).toList();
                  if (targets.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(AppDimensions.screenPadding),
                      child: Text('No other folders available.'),
                    );
                  }
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppDimensions.spacingLg),
                        child: Text(
                          'Move to Folder',
                          style: AppTextStyles.headingSmall.copyWith(
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ),
                      const Divider(),
                      ...targets.map(
                        (folder) => ListTile(
                          leading: const Icon(
                            Icons.folder_outlined,
                            color: AppColors.primaryGreen,
                          ),
                          title: Text(folder.name),
                          onTap: () async {
                            Navigator.of(sheetContext).pop();
                            await ref
                                .read(documentsRepositoryProvider)
                                .moveDocument(
                                  existing: document,
                                  targetFolderId: folder.id,
                                );
                            ref.invalidate(documentByIdProvider(document.id));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Moved to "${folder.name}"'),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Document document,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Document?'),
        content: Text(
          'This will permanently remove "${document.title}" from your device.',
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
    await ref.read(documentsRepositoryProvider).deleteDocument(document);
    if (context.mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docAsync = ref.watch(documentByIdProvider(documentId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Details'),
        actions: docAsync.whenOrNull(
          data: (doc) => doc == null
              ? null
              : [
                  IconButton(
                    icon: const Icon(Icons.drive_file_move_outlined),
                    tooltip: 'Move to folder',
                    onPressed: () => _showMoveFolderSheet(context, ref, doc),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit',
                    onPressed: () => context.push(
                      RouteNames.editDocumentPath(doc.id),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: AppColors.error,
                    tooltip: 'Delete',
                    onPressed: () => _confirmDelete(context, ref, doc),
                  ),
                ],
        ),
      ),
      body: SafeArea(
        child: docAsync.when(
          loading: () => const LoadingWidget(),
          error: (_, _) => const EmptyStateWidget(
            icon: Icons.error_outline,
            title: 'Document not found',
            description: 'Unable to load this document.',
          ),
          data: (doc) {
            if (doc == null) {
              return const EmptyStateWidget(
                icon: Icons.description_outlined,
                title: 'Document not found',
                description: 'This document may have been deleted.',
              );
            }

            final colorScheme = Theme.of(context).colorScheme;
            final isNote = doc.fileType == 'note';
            final ext = FileUtils.getExtension(doc.filePath);
            final isImage = doc.fileType == DocumentFileType.image.name;
            final isPdf = ext == 'pdf';
            final file = File(doc.filePath);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isNote) ...[
                    InkWell(
                      onTap: () {
                        if (isImage) {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ImageViewerScreen(
                                filePath: doc.filePath,
                                title: doc.title,
                              ),
                            ),
                          );
                        } else {
                          _openFile(context, doc);
                        }
                      },
                      borderRadius:
                          BorderRadius.circular(AppDimensions.cardRadius),
                      child: Container(
                        width: double.infinity,
                        height: 220,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius:
                              BorderRadius.circular(AppDimensions.cardRadius),
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: isImage && file.existsSync()
                            ? Image.file(file, fit: BoxFit.cover)
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isPdf
                                        ? Icons.picture_as_pdf_outlined
                                        : Icons.description_outlined,
                                    size: 56,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                  const SizedBox(height: AppDimensions.spacingSm),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDimensions.spacingLg,
                                    ),
                                    child: Text(
                                      p.basename(doc.filePath),
                                      style: AppTextStyles.caption.copyWith(
                                        color: colorScheme.onPrimaryContainer,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingXl),
                  ],
                  if (isNote) ...[
                    Text(
                      AppDateUtils.formatDate(doc.updatedAt),
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    Text(
                      doc.notes ?? '',
                      style: AppTextStyles.bodyLarge.copyWith(
                        height: 1.6,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ] else ...[
                    Text(
                      doc.title,
                      style: AppTextStyles.headingMedium.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    _InfoCard(
                      rows: [
                        (
                          'File Type',
                          ext.isEmpty
                              ? doc.fileType.toUpperCase()
                              : ext.toUpperCase(),
                        ),
                        (
                          'File Size',
                          FileUtils.formatFileSize(doc.fileSizeBytes),
                        ),
                        ('Added', AppDateUtils.formatDate(doc.createdAt)),
                      ],
                    ),
                    if (doc.notes != null && doc.notes!.isNotEmpty) ...[
                      const SizedBox(height: AppDimensions.spacingLg),
                      Text(
                        'Notes',
                        style: AppTextStyles.subtitle.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingSm),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppDimensions.spacingLg),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius:
                              BorderRadius.circular(AppDimensions.cardRadius),
                          border:
                              Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: Text(
                          doc.notes!,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppDimensions.spacing2xl),
                    if (isImage)
                      AppButton(
                        label: 'View Full Image',
                        icon: Icons.zoom_in,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ImageViewerScreen(
                                filePath: doc.filePath,
                                title: doc.title,
                              ),
                            ),
                          );
                        },
                      )
                    else
                      AppButton(
                        label: 'Open File',
                        icon: Icons.open_in_new,
                        onPressed: () => _openFile(context, doc),
                      ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: rows
            .map(
              (row) => Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.spacingXs + 2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(row.$1, style: AppTextStyles.caption),
                    Text(
                      row.$2,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

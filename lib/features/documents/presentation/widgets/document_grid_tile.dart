import 'dart:io';

import 'package:flutter/material.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/date_utils.dart';
import 'package:memorae/core/utils/file_utils.dart';

/// 3-column grid tile for documents and notes inside a folder.
class DocumentGridTile extends StatelessWidget {
  const DocumentGridTile({
    required this.document,
    required this.onTap,
    this.onLongPress,
    this.isSelecting = false,
    this.isSelected = false,
    super.key,
  });

  final Document document;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isSelecting;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isNote = document.fileType == 'note';
    final isPdf = document.fileType == DocumentFileType.pdf.name;
    final isImage = document.fileType == DocumentFileType.image.name;
    final file = File(document.filePath);

    final subtitle = isNote
        ? AppDateUtils.formatDate(document.updatedAt)
        : FileUtils.formatFileSize(document.fileSizeBytes);

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingXs),
        decoration: isSelected
            ? BoxDecoration(
                color: AppColors.sageGreen.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                border: Border.all(color: AppColors.primaryGreen, width: 1.5),
              )
            : null,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMd),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: isImage && file.existsSync()
                        ? Image.file(file, fit: BoxFit.cover)
                        : Center(
                            child: Icon(
                              isNote
                                  ? Icons.sticky_note_2_outlined
                                  : (isPdf
                                      ? Icons.picture_as_pdf_outlined
                                      : Icons.description_outlined),
                              size: 34,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                  ),
                  if (isSelecting)
                    Positioned(
                      right: 4,
                      bottom: 4,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryGreen
                              : AppColors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryGreen
                                : AppColors.textMuted,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 15,
                                color: AppColors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              document.title,
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

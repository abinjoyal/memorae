import 'dart:io';

import 'package:flutter/material.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/date_utils.dart';
import 'package:memorae/core/utils/file_utils.dart';

/// Clean list row for documents and notes inside a folder.
class DocumentListTile extends StatelessWidget {
  const DocumentListTile({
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

    final dateText = AppDateUtils.formatDate(document.updatedAt);
    final subtitle = isNote
        ? 'Note  |  $dateText'
        : '${FileUtils.formatFileSize(document.fileSizeBytes)}  |  $dateText';

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingXs,
          vertical: AppDimensions.spacingSm,
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: isImage && file.existsSync()
                  ? Image.file(file, fit: BoxFit.cover)
                  : Icon(
                      isNote
                          ? Icons.sticky_note_2_outlined
                          : (isPdf
                              ? Icons.picture_as_pdf_outlined
                              : Icons.description_outlined),
                      color: colorScheme.onPrimaryContainer,
                      size: 22,
                    ),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isSelecting)
              Checkbox(
                value: isSelected,
                activeColor: AppColors.primaryGreen,
                onChanged: (_) => onTap(),
              )
            else
              const Icon(
                Icons.chevron_right,
                color: AppColors.textMuted,
                size: AppDimensions.iconSizeSm,
              ),
          ],
        ),
      ),
    );
  }
}

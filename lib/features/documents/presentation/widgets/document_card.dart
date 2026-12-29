import 'package:flutter/material.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/date_utils.dart';
import 'package:memorae/core/utils/file_utils.dart';
import 'package:memorae/features/documents/presentation/widgets/expiry_status_badge.dart';

/// List card displaying document title, file info, expiry date, and status badge.
class DocumentCard extends StatelessWidget {
  const DocumentCard({
    required this.document,
    required this.onTap,
    super.key,
  });

  final Document document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isNote = document.fileType == 'note';
    final isPdf = document.fileType == DocumentFileType.pdf.name;
    final icon = isNote
        ? Icons.sticky_note_2_outlined
        : (isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined);
    final subtitle = isNote
        ? 'Note · ${AppDateUtils.formatDate(document.updatedAt)}'
        : '${FileUtils.formatFileSize(document.fileSizeBytes)} · ${AppDateUtils.formatDate(document.expiryDate)}';

    return Material(
      color: AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.sageGreen,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.title,
                      style: AppTextStyles.headingSmall.copyWith(
                        fontSize: 16,
                        color: AppColors.darkGreen,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (!isNote) ...[
                const SizedBox(width: AppDimensions.spacingSm),
                ExpiryStatusBadge(expiryDate: document.expiryDate),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

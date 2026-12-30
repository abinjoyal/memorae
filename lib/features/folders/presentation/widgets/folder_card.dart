import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/features/folders/presentation/providers/folders_provider.dart';
import 'package:memorae/features/folders/presentation/widgets/folder_icon_mapper.dart';

/// Borderless mobile file-manager style folder tile with yellow folder graphic.
class FolderCard extends ConsumerWidget {
  const FolderCard({
    required this.folder,
    required this.onTap,
    this.onLongPress,
    this.isListMode = false,
    super.key,
  });

  static const Color defaultFolderYellow = Color(0xFFF4B400);

  final Folder folder;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isListMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countAsync = ref.watch(folderDocumentCountProvider(folder.id));
    final folderColor = folder.colorValue == AppColors.primaryGreen.toARGB32()
        ? defaultFolderYellow
        : Color(folder.colorValue);

    final countText = countAsync.when(
      data: (count) => count == 1 ? '1 item' : '$count items',
      loading: () => '...',
      error: (_, _) => '0 items',
    );

    if (isListMode) {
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
              _FolderGraphic(
                color: folderColor,
                iconKey: folder.iconKey,
                width: 52,
                height: 42,
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      folder.name,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      countText,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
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

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingXs,
          vertical: AppDimensions.spacingSm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FolderGraphic(
              color: folderColor,
              iconKey: folder.iconKey,
            ),
            const SizedBox(height: AppDimensions.spacingSm),
            Text(
              folder.name,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              countText,
              style: AppTextStyles.caption.copyWith(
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

class _FolderGraphic extends StatelessWidget {
  const _FolderGraphic({
    required this.color,
    required this.iconKey,
    this.width = 72,
    this.height = 58,
  });

  final Color color;
  final String iconKey;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final backColor = HSLColor.fromColor(color)
        .withLightness(
          (HSLColor.fromColor(color).lightness - 0.10).clamp(0.15, 0.90),
        )
        .toColor();

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          // Top-left folder tab
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 28,
              height: 14,
              decoration: BoxDecoration(
                color: backColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6),
                  topRight: Radius.circular(6),
                ),
              ),
            ),
          ),
          // Back flap
          Positioned(
            left: 0,
            right: 0,
            top: 6,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: backColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          // Front folder body
          Positioned(
            left: 0,
            right: 0,
            top: 12,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: iconKey == 'folder'
                  ? Align(
                      alignment: const Alignment(-0.62, -0.55),
                      child: Container(
                        width: 10,
                        height: 3,
                        decoration: BoxDecoration(
                          color: backColor.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        FolderIconMapper.fromKey(iconKey),
                        size: 22,
                        color: backColor.withValues(alpha: 0.85),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

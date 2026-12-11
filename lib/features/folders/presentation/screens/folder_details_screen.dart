import 'package:flutter/material.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';

/// Screen displaying documents inside a specific folder.
class FolderDetailsScreen extends StatelessWidget {
  const FolderDetailsScreen({
    required this.folderId,
    super.key,
  });

  final String folderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        title: const Text('Folder Details'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          child: Center(
            child: Text(
              'Folder: $folderId',
              style: AppTextStyles.headingSmall.copyWith(
                color: AppColors.darkGreen,
              ),
            ),
          ),
        ),
      ),
    );
  }
}


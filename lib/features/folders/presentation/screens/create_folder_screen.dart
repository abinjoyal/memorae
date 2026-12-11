import 'package:flutter/material.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';

/// Screen for creating a new document folder.
class CreateFolderScreen extends StatelessWidget {
  const CreateFolderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        title: const Text('Create Folder'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          child: Center(
            child: Text(
              'Create Folder',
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


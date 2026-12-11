import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/app/router/route_names.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/widgets/empty_state_widget.dart';

/// Main application screen displaying the user's document folders.
class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    color: AppColors.darkGreen,
                    iconSize: AppDimensions.iconSizeMd,
                    tooltip: 'Settings',
                    onPressed: () => context.push(RouteNames.settings),
                  ),
                ],
              ),
            ),
            // Ready to swap in populated folder list when folder provider is added.
            const Expanded(
              child: EmptyStateWidget(
                icon: Icons.folder_outlined,
                title: 'No folders yet',
                description:
                    'Create your first folder to organize your important documents.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

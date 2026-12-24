import 'dart:io';

import 'package:flutter/material.dart';
import 'package:memorae/core/constants/storage_constants.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/file_utils.dart';
import 'package:memorae/core/widgets/loading_widget.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Screen displaying app-private local storage usage and backup information.
class StorageBackupScreen extends StatefulWidget {
  const StorageBackupScreen({super.key});

  @override
  State<StorageBackupScreen> createState() => _StorageBackupScreenState();
}

class _StorageBackupScreenState extends State<StorageBackupScreen> {
  late Future<({int fileCount, int totalBytes})> _usageFuture;

  @override
  void initState() {
    super.initState();
    _usageFuture = _calculateStorageUsage();
  }

  Future<({int fileCount, int totalBytes})> _calculateStorageUsage() async {
    final appDir = await getApplicationDocumentsDirectory();
    final docsDir = Directory(
      p.join(appDir.path, StorageConstants.documentsDirectoryName),
    );
    if (!await docsDir.exists()) {
      return (fileCount: 0, totalBytes: 0);
    }

    var count = 0;
    var bytes = 0;
    await for (final entity in docsDir.list(recursive: true)) {
      if (entity is File) {
        count++;
        bytes += await entity.length();
      }
    }
    return (fileCount: count, totalBytes: bytes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(title: const Text('Storage & Backup')),
      body: SafeArea(
        child: FutureBuilder<({int fileCount, int totalBytes})>(
          future: _usageFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const LoadingWidget();
            }

            final usage = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Local Document Storage',
                          style: AppTextStyles.headingSmall.copyWith(
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Stored Files',
                                style: AppTextStyles.bodyMedium),
                            Text(
                              '${usage.fileCount}',
                              style: AppTextStyles.headingSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spacingSm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Space Used',
                                style: AppTextStyles.bodyMedium),
                            Text(
                              FileUtils.formatFileSize(usage.totalBytes),
                              style: AppTextStyles.headingSmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingLg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Privacy & Backup',
                          style: AppTextStyles.headingSmall.copyWith(
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingSm),
                        Text(
                          'All documents and metadata are stored locally in app-private storage on your device. Local archive export and optional cloud backup will be available in a future update.',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

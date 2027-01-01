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

typedef _StorageUsage = ({
  int fileCount,
  int filesBytes,
  int dbBytes,
});

/// Screen displaying app-private local storage breakdown and privacy info.
class StorageBackupScreen extends StatefulWidget {
  const StorageBackupScreen({super.key});

  @override
  State<StorageBackupScreen> createState() => _StorageBackupScreenState();
}

class _StorageBackupScreenState extends State<StorageBackupScreen> {
  late Future<_StorageUsage> _usageFuture;

  @override
  void initState() {
    super.initState();
    _usageFuture = _calculateStorageUsage();
  }

  void _refresh() {
    setState(() {
      _usageFuture = _calculateStorageUsage();
    });
  }

  Future<_StorageUsage> _calculateStorageUsage() async {
    final appDir = await getApplicationDocumentsDirectory();
    final docsDir = Directory(
      p.join(appDir.path, StorageConstants.documentsDirectoryName),
    );

    var count = 0;
    var filesBytes = 0;
    if (await docsDir.exists()) {
      await for (final entity in docsDir.list(recursive: true)) {
        if (entity is File) {
          count++;
          filesBytes += await entity.length();
        }
      }
    }

    final dbFile = File(p.join(appDir.path, StorageConstants.databaseName));
    final dbBytes = await dbFile.exists() ? await dbFile.length() : 0;

    return (fileCount: count, filesBytes: filesBytes, dbBytes: dbBytes);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Storage & Backup'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _refresh,
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<_StorageUsage>(
          future: _usageFuture,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const LoadingWidget();
            }

            final usage = snapshot.data!;
            final totalBytes = usage.filesBytes + usage.dbBytes;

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
                          'Local Storage Breakdown',
                          style: AppTextStyles.headingSmall.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        _MetricRow(
                          label: 'Stored Files',
                          value: '${usage.fileCount}',
                        ),
                        const SizedBox(height: AppDimensions.spacingSm),
                        _MetricRow(
                          label: 'Documents Space',
                          value: FileUtils.formatFileSize(usage.filesBytes),
                        ),
                        const SizedBox(height: AppDimensions.spacingSm),
                        _MetricRow(
                          label: 'Database Metadata',
                          value: FileUtils.formatFileSize(usage.dbBytes),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppDimensions.spacingSm,
                          ),
                          child: Divider(),
                        ),
                        _MetricRow(
                          label: 'Total Space Used',
                          value: FileUtils.formatFileSize(totalBytes),
                          highlight: true,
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
                          'Offline-First Storage',
                          style: AppTextStyles.headingSmall.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingSm),
                        Text(
                          'All documents and notes are saved inside MEMORAE’s app-private directory, isolated from public media galleries. Local archive export and optional cloud backup will be added in a future update.',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colorScheme.onSurfaceVariant,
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

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: highlight
              ? AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                )
              : AppTextStyles.bodyMedium.copyWith(color: colorScheme.onSurface),
        ),
        Text(
          value,
          style: AppTextStyles.headingSmall.copyWith(
            fontSize: 16,
            color: highlight ? AppColors.primaryGreen : colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

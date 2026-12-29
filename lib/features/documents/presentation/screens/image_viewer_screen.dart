import 'dart:io';

import 'package:flutter/material.dart';
import 'package:memorae/core/theme/app_colors.dart';

/// Full-screen pinch-to-zoom image viewer for stored image documents.
class ImageViewerScreen extends StatelessWidget {
  const ImageViewerScreen({
    required this.filePath,
    required this.title,
    super.key,
  });

  final String filePath;
  final String title;

  @override
  Widget build(BuildContext context) {
    final file = File(filePath);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: AppColors.white,
        title: Text(
          title,
          style: const TextStyle(color: AppColors.white),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: file.existsSync()
              ? InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 5.0,
                  child: Image.file(file),
                )
              : const Text(
                  'Image file not found.',
                  style: TextStyle(color: AppColors.white),
                ),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/file_utils.dart';
import 'package:memorae/core/utils/validators.dart';
import 'package:memorae/core/widgets/app_button.dart';
import 'package:memorae/core/widgets/app_text_field.dart';
import 'package:memorae/features/documents/presentation/providers/documents_provider.dart';
import 'package:path/path.dart' as p;

/// Entry mode for [AddDocumentScreen].
enum AddDocumentMode {
  camera,
  photo,
  document,
  note;

  static AddDocumentMode fromQuery(String? value) {
    return switch (value) {
      'camera' => AddDocumentMode.camera,
      'photo' => AddDocumentMode.photo,
      'note' => AddDocumentMode.note,
      _ => AddDocumentMode.document,
    };
  }
}

/// Screen for importing a PDF/image/camera photo or saving a text note.
class AddDocumentScreen extends ConsumerStatefulWidget {
  const AddDocumentScreen({
    required this.folderId,
    this.initialMode = AddDocumentMode.document,
    super.key,
  });

  final String folderId;
  final AddDocumentMode initialMode;

  @override
  ConsumerState<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends ConsumerState<AddDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _imagePicker = ImagePicker();

  File? _selectedFile;
  bool _isSaving = false;
  String? _fileError;

  bool get _isNoteMode => widget.initialMode == AddDocumentMode.note;

  @override
  void initState() {
    super.initState();
    if (!_isNoteMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _triggerPickerForMode();
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _triggerPickerForMode() async {
    switch (widget.initialMode) {
      case AddDocumentMode.camera:
        await _pickFromCamera();
      case AddDocumentMode.photo:
        await _pickFromGallery();
      case AddDocumentMode.document:
        await _pickDocumentFile();
      case AddDocumentMode.note:
        break;
    }
  }

  Future<void> _pickFromCamera() async {
    final xFile = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
    );
    if (xFile == null || !mounted) return;
    _setSelectedFile(File(xFile.path));
  }

  Future<void> _pickFromGallery() async {
    final xFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
    );
    if (xFile == null || !mounted) return;
    _setSelectedFile(File(xFile.path));
  }

  Future<void> _pickDocumentFile() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    final path = files.isEmpty ? null : files.first.path;
    if (path == null || !mounted) return;
    if (!FileUtils.isSupportedFile(path)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unsupported file. Use PDF, Word, PPT, Excel, TXT, or Image.',
          ),
        ),
      );
      return;
    }
    _setSelectedFile(File(path));
  }

  void _setSelectedFile(File file) {
    setState(() {
      _selectedFile = file;
      _fileError = null;
      if (_titleController.text.trim().isEmpty) {
        _titleController.text = p.basenameWithoutExtension(file.path);
      }
    });
  }

  String _deriveNoteTitle(String text) {
    final firstLine = text
        .split('\n')
        .map((line) => line.trim())
        .firstWhere((line) => line.isNotEmpty, orElse: () => 'Untitled Note');
    return firstLine.length > 50 ? firstLine.substring(0, 50) : firstLine;
  }

  Future<void> _submit() async {
    if (_isNoteMode) {
      final noteText = _notesController.text.trim();
      if (noteText.isEmpty || _isSaving) {
        if (noteText.isEmpty && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please write something first')),
          );
        }
        return;
      }

      setState(() => _isSaving = true);
      try {
        await ref.read(documentsRepositoryProvider).addNote(
              folderId: widget.folderId,
              title: _deriveNoteTitle(noteText),
              notes: noteText,
            );
        if (!mounted) return;
        context.pop();
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
      return;
    }

    final formValid = _formKey.currentState?.validate() ?? false;
    if (_selectedFile == null) {
      setState(() => _fileError = 'Please select a file or photo');
    }
    if (!formValid || _selectedFile == null || _isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(documentsRepositoryProvider).addDocument(
            folderId: widget.folderId,
            title: _titleController.text,
            sourceFile: _selectedFile!,
            notes: _notesController.text,
          );
      if (!mounted) return;
      context.pop();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isNoteMode) {
      final colorScheme = Theme.of(context).colorScheme;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Note'),
          actions: [
            IconButton(
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check, color: AppColors.primaryGreen),
              tooltip: 'Save Note',
              onPressed: _isSaving ? null : _submit,
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.screenPadding,
              AppDimensions.spacingSm,
              AppDimensions.screenPadding,
              AppDimensions.screenPadding,
            ),
            child: TextField(
              controller: _notesController,
              autofocus: true,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              keyboardType: TextInputType.multiline,
              style: AppTextStyles.bodyLarge.copyWith(
                height: 1.6,
                color: colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'Start writing...',
                hintStyle: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textMuted,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      );
    }

    final screenTitle = switch (widget.initialMode) {
      AddDocumentMode.camera => 'Capture Photo',
      AddDocumentMode.photo => 'Add Photo',
      AddDocumentMode.document => 'Add Document',
      AddDocumentMode.note => 'Note',
    };

    final buttonLabel = switch (widget.initialMode) {
      AddDocumentMode.camera || AddDocumentMode.photo => 'Save Photo',
      _ => 'Save Document',
    };

    return Scaffold(
      appBar: AppBar(title: Text(screenTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.screenPadding),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FilePreviewCard(
                        file: _selectedFile,
                        mode: widget.initialMode,
                        hasError: _fileError != null,
                        onTap: _triggerPickerForMode,
                      ),
                      if (_fileError != null) ...[
                        const SizedBox(height: AppDimensions.spacingXs),
                        Text(
                          _fileError!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppDimensions.spacingXl),
                      AppTextField(
                        controller: _titleController,
                        label: 'Document Title',
                        hint: 'e.g. Passport, Insurance Policy',
                        textInputAction: TextInputAction.next,
                        validator: Validators.documentName,
                      ),
                      const SizedBox(height: AppDimensions.spacingLg),
                      AppTextField(
                        controller: _notesController,
                        label: 'Notes (Optional)',
                        hint: 'Remarks or reference details',
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.screenPadding,
                AppDimensions.spacingSm,
                AppDimensions.screenPadding,
                AppDimensions.screenPadding,
              ),
              child: AppButton(
                label: buttonLabel,
                isLoading: _isSaving,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilePreviewCard extends StatelessWidget {
  const _FilePreviewCard({
    required this.file,
    required this.mode,
    required this.hasError,
    required this.onTap,
  });

  final File? file;
  final AddDocumentMode mode;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (file == null) {
      final icon = switch (mode) {
        AddDocumentMode.camera => Icons.camera_alt_outlined,
        AddDocumentMode.photo => Icons.photo_library_outlined,
        _ => Icons.upload_file_outlined,
      };
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        child: Container(
          width: double.infinity,
          height: 168,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withValues(
                  alpha: 0.65,
                ),
            borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
            border: Border.all(
              color: hasError
                  ? AppColors.error
                  : Theme.of(context).dividerColor,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: AppDimensions.iconSizeLg,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                'Tap to select',
                style: AppTextStyles.subtitle.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'PDF, Word, PPT, Excel, TXT, Images',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      );
    }

    final isImage = FileUtils.getFileType(file!.path) == DocumentFileType.image;
    final sizeText = FileUtils.formatFileSize(file!.lengthSync());

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isImage)
              Image.file(file!, fit: BoxFit.cover)
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 52,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(height: AppDimensions.spacingSm),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingLg,
                    ),
                    child: Text(
                      p.basename(file!.path),
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            Positioned(
              left: AppDimensions.spacingMd,
              bottom: AppDimensions.spacingMd,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingSm + 2,
                  vertical: AppDimensions.spacingXs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  sizeText,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.warmIvory,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Positioned(
              right: AppDimensions.spacingMd,
              bottom: AppDimensions.spacingMd,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingMd,
                  vertical: AppDimensions.spacingXs + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
                ),
                child: Text(
                  'Change',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

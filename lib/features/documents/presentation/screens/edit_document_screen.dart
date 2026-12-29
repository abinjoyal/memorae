import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/date_utils.dart';
import 'package:memorae/core/utils/validators.dart';
import 'package:memorae/core/widgets/app_button.dart';
import 'package:memorae/core/widgets/app_text_field.dart';
import 'package:memorae/core/widgets/loading_widget.dart';
import 'package:memorae/features/documents/presentation/providers/documents_provider.dart';
import 'package:path/path.dart' as p;

/// Screen for updating an existing document's metadata or replacing its file.
class EditDocumentScreen extends ConsumerStatefulWidget {
  const EditDocumentScreen({
    required this.documentId,
    super.key,
  });

  final String documentId;

  @override
  ConsumerState<EditDocumentScreen> createState() => _EditDocumentScreenState();
}

class _EditDocumentScreenState extends ConsumerState<EditDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();

  bool _initialized = false;
  File? _replacementFile;
  DateTime? _issueDate;
  DateTime? _expiryDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _initFromDocument(Document doc) {
    if (_initialized) return;
    _titleController.text = doc.title;
    _notesController.text = doc.notes ?? '';
    _issueDate = doc.issueDate;
    _expiryDate = doc.expiryDate;
    _initialized = true;
  }

  Future<void> _pickReplacementFile() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    final path = files.isEmpty ? null : files.first.path;
    if (path == null || !mounted) return;
    setState(() => _replacementFile = File(path));
  }

  Future<void> _pickDate({required bool isExpiry}) async {
    final now = DateTime.now();
    final initial = isExpiry ? (_expiryDate ?? now) : (_issueDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isExpiry) {
        _expiryDate = picked;
      } else {
        _issueDate = picked;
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

  Future<void> _submit(Document existing) async {
    if (existing.fileType == 'note') {
      final noteText = _notesController.text.trim();
      if (noteText.isEmpty || _isSaving) return;

      setState(() => _isSaving = true);
      try {
        await ref.read(documentsRepositoryProvider).updateDocument(
              existing: existing,
              title: _deriveNoteTitle(noteText),
              notes: noteText,
            );
        ref.invalidate(documentByIdProvider(existing.id));
        if (!mounted) return;
        context.pop();
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(documentsRepositoryProvider).updateDocument(
            existing: existing,
            title: _titleController.text,
            replacementFile: _replacementFile,
            issueDate: _issueDate,
            expiryDate: _expiryDate,
            notes: _notesController.text,
          );
      ref.invalidate(documentByIdProvider(existing.id));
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
    final docAsync = ref.watch(documentByIdProvider(widget.documentId));

    return docAsync.when(
      loading: () => const Scaffold(
        body: LoadingWidget(),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('Edit')),
        body: const Center(child: Text('Unable to load document')),
      ),
      data: (doc) {
        if (doc == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit')),
            body: const Center(child: Text('Document not found')),
          );
        }
        _initFromDocument(doc);

        if (doc.fileType == 'note') {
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
                  onPressed: _isSaving ? null : () => _submit(doc),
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
                    color: Theme.of(context).colorScheme.onSurface,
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

        return Scaffold(
          appBar: AppBar(title: const Text('Edit Document')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.screenPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      controller: _titleController,
                      label: 'Document Title',
                      validator: Validators.documentName,
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    OutlinedButton.icon(
                      onPressed: _pickReplacementFile,
                      icon: const Icon(Icons.swap_horiz),
                      label: Text(
                        _replacementFile == null
                            ? 'Replace File (${p.basename(doc.filePath)})'
                            : 'New: ${p.basename(_replacementFile!.path)}',
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _pickDate(isExpiry: false),
                            child: Text(
                              _issueDate == null
                                  ? 'Set Issue Date'
                                  : 'Issue: ${AppDateUtils.formatDate(_issueDate)}',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingMd),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _pickDate(isExpiry: true),
                            child: Text(
                              _expiryDate == null
                                  ? 'Set Expiry Date'
                                  : 'Expiry: ${AppDateUtils.formatDate(_expiryDate)}',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    AppTextField(
                      controller: _notesController,
                      label: 'Notes (Optional)',
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppDimensions.spacing2xl),
                    AppButton(
                      label: 'Save Changes',
                      isLoading: _isSaving,
                      onPressed: () => _submit(doc),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

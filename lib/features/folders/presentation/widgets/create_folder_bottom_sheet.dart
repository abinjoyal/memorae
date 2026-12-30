import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/core/database/app_database.dart';
import 'package:memorae/core/theme/app_colors.dart';
import 'package:memorae/core/theme/app_dimensions.dart';
import 'package:memorae/core/theme/app_text_styles.dart';
import 'package:memorae/core/utils/validators.dart';
import 'package:memorae/features/folders/presentation/providers/folders_provider.dart';
import 'package:memorae/features/folders/presentation/widgets/folder_card.dart';

/// Shows a minimal "New folder" or "Rename folder" bottom sheet.
Future<void> showCreateFolderBottomSheet(
  BuildContext context, {
  Folder? folderToRename,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _CreateFolderBottomSheet(folderToRename: folderToRename),
  );
}

class _CreateFolderBottomSheet extends ConsumerStatefulWidget {
  const _CreateFolderBottomSheet({this.folderToRename});

  final Folder? folderToRename;

  @override
  ConsumerState<_CreateFolderBottomSheet> createState() =>
      _CreateFolderBottomSheetState();
}

class _CreateFolderBottomSheetState
    extends ConsumerState<_CreateFolderBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _isSaving = false;

  bool get _isRename => widget.folderToRename != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.folderToRename?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(foldersRepositoryProvider);
      if (_isRename) {
        await repo.renameFolder(
          existing: widget.folderToRename!,
          newName: _nameController.text,
        );
      } else {
        await repo.createFolder(
          name: _nameController.text,
          iconKey: 'folder',
          colorValue: FolderCard.defaultFolderYellow.toARGB32(),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.spacingMd,
        0,
        AppDimensions.spacingMd,
        bottomInset + AppDimensions.spacingMd,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingXl,
          AppDimensions.spacingXl,
          AppDimensions.spacingXl,
          AppDimensions.spacingSm,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isRename ? 'Rename folder' : 'New folder',
                style: AppTextStyles.headingSmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _nameController,
                builder: (context, value, _) {
                  return TextFormField(
                    controller: _nameController,
                    autofocus: true,
                    maxLength: 50,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: Validators.folderName,
                    decoration: InputDecoration(
                      hintText: 'Folder name',
                      counterText: '${value.text.length}/50',
                      suffixIcon: value.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.cancel, size: 18),
                              color: AppColors.textMuted,
                              onPressed: _nameController.clear,
                            ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed:
                          _isSaving ? null : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textSecondary,
                        minimumSize: const Size(0, 44),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 20,
                    color: AppColors.divider,
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: _isSaving ? null : _submit,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryGreen,
                        minimumSize: const Size(0, 44),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'OK',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

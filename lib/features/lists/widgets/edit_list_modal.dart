import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:genie_mobile/core/theme.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/ui/widgets/custom_input_field.dart';
import 'package:genie_mobile/ui/widgets/custom_button.dart';
import 'package:genie_mobile/ui/widgets/toast_message.dart';
import 'package:genie_mobile/features/lists/services/list_service.dart';

/// Show edit list modal bottom sheet
Future<void> showEditListModal(
  BuildContext context, {
  required String listId,
  required String currentName,
  required VoidCallback onSaved,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (_) => EditListModal(
      listId: listId,
      currentName: currentName,
      onSaved: onSaved,
    ),
  );
}

class EditListModal extends StatefulWidget {
  const EditListModal({
    super.key,
    required this.listId,
    required this.currentName,
    required this.onSaved,
  });
  final String listId;
  final String currentName;
  final VoidCallback onSaved;

  @override
  State<EditListModal> createState() => _EditListModalState();
}

class _EditListModalState extends State<EditListModal> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.currentName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ListService.updateList(
        listId: widget.listId,
        name: _nameController.text.trim(),
      );

      if (mounted) {
        ToastMessage.showSuccess(
          context,
          message: 'List updated successfully',
        );
        Navigator.of(context).pop(); // ignore: unawaited_futures
        widget.onSaved();
      }
    } on HttpException catch (e) {
      if (mounted) {
        ToastMessage.showError(
          context,
          message: e.message,
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ToastMessage.showError(
          context,
          message: 'Failed to update list: ${e}',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.grey300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),

                // Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Edit List',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: AppTheme.fontSizeTitleLarge,
                            fontWeight: AppTheme.fontWeightSemiBold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close,
                            color: AppTheme.textPrimary),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.of(context).pop(); // ignore: discarded_futures
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Form fields
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: CustomInputField(
                    controller: _nameController,
                    label: 'List Name',
                    placeholder: 'Enter list name',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'List name is required';
                      }
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 24),

                // Save button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: CustomButton(
                    text: 'Save Changes',
                    onPressed: _isLoading ? null : _handleSave,
                    isLoading: _isLoading,
                  ),
                ),

                SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Create List Modal
///
/// Modal for creating a new list in a collection
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';
import 'package:genie_mobile/features/lists/services/list_service.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/ui/widgets/toast_message.dart';
import 'package:genie_mobile/ui/widgets/custom_input_field.dart';
import 'package:genie_mobile/ui/widgets/keyboard_aware_scroll_view.dart';
import 'package:genie_mobile/features/collections/providers/collection_provider.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';

/// Show the create list modal
Future<bool?> showCreateListModal(
  BuildContext context, {
  required String collectionId,
  String? initialName,
  String? initialDescription,
  String? initialCategory,
  String? initialPrivacy,
}) async {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (context) => CreateListModal(
      collectionId: collectionId,
      initialName: initialName,
      initialDescription: initialDescription,
      initialCategory: initialCategory,
      initialPrivacy: initialPrivacy,
    ),
  );
}

class CreateListModal extends ConsumerStatefulWidget {
  const CreateListModal({
    super.key,
    required this.collectionId,
    this.initialName,
    this.initialDescription,
    this.initialCategory,
    this.initialPrivacy,
  });
  final String collectionId;
  final String? initialName;
  final String? initialDescription;
  final String? initialCategory;
  final String? initialPrivacy;

  @override
  ConsumerState<CreateListModal> createState() => _CreateListModalState();
}

class _CreateListModalState extends ConsumerState<CreateListModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  String? _privacy;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _descriptionController =
        TextEditingController(text: widget.initialDescription ?? '');
    _privacy = widget.initialPrivacy ?? 'PRIVATE';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ToastMessage.showError(
        context,
        message: 'Please enter a list name',
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      HapticFeedback.mediumImpact();

      final createdList = await ListService.createList(
        collectionId: widget.collectionId,
        name: name,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        // Note: category is not sent - API doesn't accept it for list creation
        privacy: _privacy ?? 'PRIVATE', // Default privacy
      );

      // CRITICAL: Verify the response structure
      if (createdList.isEmpty) {
        AppLogger.e('[CREATE_LIST_MODAL] Empty response from API');
        throw const HttpException(
            'List creation returned empty response. Please try again.');
      }

      // Verify the list was created with an ID
      final listId = createdList['id'] as String?;
      final listName = createdList['name'] as String? ?? name;

      if (listId == null || listId.isEmpty) {
        AppLogger.e(
            '[CREATE_LIST_MODAL] List created but has no ID. Response structure: $createdList');
        throw const HttpException(
            'List created but missing ID. The list may not have been saved. Please check and try again.');
      }

      // CRITICAL: Immediately test if we can fetch the list back
      try {
        final repository = ref.read(savesRepositoryProvider);
        // Wait a moment for backend
        await Future.delayed(const Duration(milliseconds: 1000));

        // Fetch collection to see if list appears
        final testCollection =
            await repository.fetchCollectionById(widget.collectionId);

        final foundInTest = testCollection.lists.any(
          (l) => l.id == listId || l.title == listName,
        );

        if (!foundInTest) {
          // Retry with longer delays
          for (var retry = 1; retry <= 5; retry++) {
            await Future.delayed(Duration(milliseconds: 1000 * retry));
            final retryCollection =
                await repository.fetchCollectionById(widget.collectionId);

            final found = retryCollection.lists.any(
              (l) => l.id == listId || l.title == listName,
            );

            if (found) {
              break;
            }
          }
        }
      } on Exception catch (e, stackTrace) {
        AppLogger.e(
            '[CREATE_LIST_MODAL] Error testing list fetch: $e', e, stackTrace);
      }

      // Refresh collections on home screen
      ref.invalidate(mySavesControllerProvider);

      // Refresh collection detail provider
      ref.invalidate(collectionDetailProvider(widget.collectionId));

      if (!context.mounted) return;
      ToastMessage.showSuccess(
        context,
        message: 'List created successfully',
      );

      if (!context.mounted) return;
      Navigator.of(context).pop(true); // ignore: unawaited_futures
    } on HttpException catch (e) {
      if (!context.mounted) return;
      ToastMessage.showError(
        context,
        message: e.message,
      );
    } on Exception catch (e) {
      if (!context.mounted) return;
      ToastMessage.showError(
        context,
        message: 'Failed to create list: ${e}',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final viewInsets = MediaQuery.of(context).viewInsets;
    final keyboardHeight = viewInsets.bottom;
    final sheetHeight = (screenHeight * 0.85).clamp(400.0, 751.0);

    return Container(
      height: sheetHeight + keyboardHeight,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: _formKey,
            child: KeyboardAwareScrollView(
              padding: EdgeInsets.only(bottom: keyboardHeight + 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),

                  // Drag handle
                  Center(
                    child: Container(
                      width: 32,
                      height: 6,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            width: 3,
                            color: const Color(0xFF121212).withOpacity(0.2),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Title
                  const Text(
                    'Create New List',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      height: 28 / 24,
                      color: Color(0xFF121212),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // List name field
                  CustomInputField(
                    controller: _nameController,
                    label: 'List Name',
                    placeholder: 'Enter list name',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a list name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Description field (optional)
                  CustomInputField(
                    controller: _descriptionController,
                    label: 'Description',
                    placeholder: 'Enter description (optional)',
                  ),

                  const SizedBox(height: 24),

                  // Create button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed:
                          _isSaving || _nameController.text.trim().isEmpty
                              ? null
                              : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7D54E3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        disabledBackgroundColor: const Color(0xFFE7E7E7),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Create List',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  // Bottom padding for home indicator
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

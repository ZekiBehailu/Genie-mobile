/// Create List Modal
///
/// Modal for creating a new list in a collection

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../saves/presentation/my_saves_page.dart';
import '../services/list_service.dart';
import '../../../core/errors.dart';
import '../../../ui/widgets/toast_message.dart';
import '../../../ui/widgets/custom_input_field.dart';
import '../../../ui/widgets/keyboard_aware_scroll_view.dart';
import '../../collections/providers/collection_provider.dart';
import '../../saves/data/saves_repository.dart';

/// Show the create list modal
Future<bool?> showCreateListModal(
  BuildContext context, {
  required String collectionId,
  String? initialName,
  String? initialDescription,
  String? initialCategory,
  String? initialPrivacy,
}) async {
  return await showModalBottomSheet<bool>(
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
  final String collectionId;
  final String? initialName;
  final String? initialDescription;
  final String? initialCategory;
  final String? initialPrivacy;

  const CreateListModal({
    super.key,
    required this.collectionId,
    this.initialName,
    this.initialDescription,
    this.initialCategory,
    this.initialPrivacy,
  });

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
    _descriptionController = TextEditingController(text: widget.initialDescription ?? '');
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
      print('🔄 [CREATE_LIST_MODAL] Starting list creation...');
      print('   Collection ID: ${widget.collectionId}');
      print('   List Name: $name');
      
      final createdList = await ListService.createList(
        collectionId: widget.collectionId,
        name: name,
        description: _descriptionController.text.trim().isEmpty 
            ? null 
            : _descriptionController.text.trim(),
        // Note: category is not sent - API doesn't accept it for list creation
        privacy: _privacy ?? 'PRIVATE', // Default privacy
      );

      print('✅ [CREATE_LIST_MODAL] List creation API call successful');
      print('📋 [CREATE_LIST_MODAL] Created list data: $createdList');
      
      // CRITICAL: Verify the response structure
      if (createdList.isEmpty) {
        print('❌ [CREATE_LIST_MODAL] CRITICAL: Empty response from API!');
        throw HttpException('List creation returned empty response. Please try again.');
      }
      
      // Verify the list was created with an ID
      final listId = createdList['id'] as String?;
      final listName = createdList['name'] as String? ?? name;
      
      print('📋 [CREATE_LIST_MODAL] Created list details:');
      print('   ID: $listId');
      print('   Name: $listName');
      print('   Full data keys: ${createdList.keys.toList()}');
      print('   Full data: $createdList');
      
      if (listId == null || listId.isEmpty) {
        print('❌ [CREATE_LIST_MODAL] CRITICAL: List created but has no ID!');
        print('   Response structure: $createdList');
        print('   This means the list may not have been saved properly.');
        throw HttpException('List created but missing ID. The list may not have been saved. Please check and try again.');
      }
      
      print('✅ [CREATE_LIST_MODAL] List has valid ID: $listId');

      if (!mounted) return;

      // CRITICAL: Immediately test if we can fetch the list back
      print('🔍 [CREATE_LIST_MODAL] Testing if list can be fetched immediately...');
      try {
        final repository = ref.read(savesRepositoryProvider);
        // Wait a moment for backend
        await Future.delayed(const Duration(milliseconds: 1000));
        
        // Fetch collection to see if list appears
        final testCollection = await repository.fetchCollectionById(widget.collectionId);
        print('📊 [CREATE_LIST_MODAL] Test fetch: Collection has ${testCollection.lists.length} lists');
        
        final foundInTest = testCollection.lists.any((l) => 
          l.id == listId || l.title == listName
        );
        
        if (foundInTest) {
          print('✅ [CREATE_LIST_MODAL] SUCCESS: List found in collection immediately!');
        } else {
          print('⚠️ [CREATE_LIST_MODAL] List not found in first test. Retrying...');
          
          // Retry with longer delays
          for (int retry = 1; retry <= 5; retry++) {
            await Future.delayed(Duration(milliseconds: 1000 * retry));
            final retryCollection = await repository.fetchCollectionById(widget.collectionId);
            print('🔄 [CREATE_LIST_MODAL] Retry $retry: Collection has ${retryCollection.lists.length} lists');
            
            final found = retryCollection.lists.any((l) => 
              l.id == listId || l.title == listName
            );
            
            if (found) {
              print('✅ [CREATE_LIST_MODAL] List found on retry $retry!');
              break;
            } else {
              // Log what lists we DO have
              print('   Lists in collection:');
              for (final l in retryCollection.lists) {
                print('     - ${l.title} (ID: ${l.id})');
              }
            }
          }
        }
      } catch (e) {
        print('❌ [CREATE_LIST_MODAL] Error testing list fetch: $e');
      }

      // Refresh collections on home screen
      ref.invalidate(mySavesControllerProvider);
      
      // Refresh collection detail provider
      ref.invalidate(collectionDetailProvider(widget.collectionId));

      ToastMessage.showSuccess(
        context,
        message: 'List created successfully',
      );

      Navigator.of(context).pop(true);
    } on HttpException catch (e) {
      if (!mounted) return;
      ToastMessage.showError(
        context,
        message: e.message,
      );
    } catch (e) {
      if (!mounted) return;
      ToastMessage.showError(
        context,
        message: 'Failed to create list: ${e.toString()}',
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
                      onPressed: _isSaving || _nameController.text.trim().isEmpty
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
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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


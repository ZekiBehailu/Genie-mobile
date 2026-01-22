/// Create Collection Bottom Sheet
///
/// Implements the exact Figma design with:
/// - Modal bottom sheet with dimmed background (rgba(0,0,0,0.4))
/// - Rounded top corners (16px)
/// - Drag handle at top (32px wide, 6px high)
/// - Collection details title (24px, Inter 600)
/// - Folder name text field with placeholder "Wedding"
/// - Privacy selector with three toggle switches
/// - Create button at bottom
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';
import 'package:genie_mobile/ui/widgets/keyboard_aware_scroll_view.dart';
import 'package:genie_mobile/features/saves/presentation/create_collection_popup/widgets/collection_text_field.dart';
import 'package:genie_mobile/features/saves/presentation/create_collection_popup/widgets/privacy_selector.dart';
import 'package:genie_mobile/features/saves/presentation/create_collection_popup/widgets/confirm_button.dart';

/// Show the create/edit collection bottom sheet.
/// Returns the updated [CollectionSection] when editing, otherwise null.
Future<CollectionSection?> showCreateCollectionBottomSheet(
  BuildContext context, {
  CollectionSection? initialCollection,
  String? initialPrivacy,
}) async {
  return showModalBottomSheet<CollectionSection>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (_) => CreateCollectionBottomSheet(
      initialCollection: initialCollection,
      initialPrivacy: initialPrivacy,
    ),
  );
}

class CreateCollectionBottomSheet extends ConsumerStatefulWidget {
  const CreateCollectionBottomSheet({
    super.key,
    this.initialCollection,
    this.initialPrivacy,
  });
  final CollectionSection? initialCollection;
  final String? initialPrivacy;

  @override
  ConsumerState<CreateCollectionBottomSheet> createState() =>
      _CreateCollectionBottomSheetState();
}

class _CreateCollectionBottomSheetState
    extends ConsumerState<CreateCollectionBottomSheet> {
  late String _collectionName;
  late String _privacy; // Defaults handled in initState
  bool _isSaving = false;

  bool get _isEditMode => widget.initialCollection != null;

  @override
  void initState() {
    super.initState();
    _collectionName = widget.initialCollection?.title ?? '';
    _privacy = widget.initialPrivacy ?? 'Private';
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final sheetHeight = (screenHeight * 0.85).clamp(400.0, 751.0);

    return Container(
      height: sheetHeight,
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
          child: KeyboardAwareScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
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
                  'Collection details',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    height: 28 / 24, // line-height: 28px
                    color: Color(0xFF121212),
                  ),
                ),

                const SizedBox(height: 24),

                // Folder name field
                CollectionTextField(
                  initialValue: _collectionName,
                  onChanged: (value) {
                    setState(() {
                      _collectionName = value;
                    });
                  },
                ),

                const SizedBox(height: 20),

                // Privacy selector
                PrivacySelector(
                  initialOption: _privacyOptionFromString(_privacy),
                  onChanged: (value) {
                    setState(() {
                      _privacy = value;
                    });
                  },
                ),

                const SizedBox(height: 20),

                // Create button
                ConfirmButton(
                  onPressed: (!_isSaving && _collectionName.trim().isNotEmpty)
                      ? _handleSubmit
                      : null,
                  isEnabled: !_isSaving && _collectionName.trim().isNotEmpty,
                  label:
                      _isEditMode ? 'Save changes' : 'Create a new collection',
                ),

                // Bottom padding for home indicator
                SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final trimmedName = _collectionName.trim();

    if (trimmedName.isEmpty) {
      HapticFeedback.mediumImpact();
      return;
    }

    final payload = {
      'title': trimmedName,
      'privacy': _privacy,
      'mode': _isEditMode ? 'edit' : 'create',
    };
    AppLogger.i(
        '[CREATE_COLLECTION] Collection ${_isEditMode ? 'Saved' : 'Created'}: ${jsonEncode(payload)}');

    setState(() {
      _isSaving = true;
    });

    try {
      HapticFeedback.mediumImpact();
      final repository = ref.read(savesRepositoryProvider);

      if (_isEditMode) {
        final existing = widget.initialCollection!;
        final updatedSummary = await repository.updateCollection(
          id: existing.id,
          title: trimmedName,
          privacy: _privacy,
        );

        if (!mounted) return;

        final updatedSection = existing.copyWith(
          title: updatedSummary.title,
          updatedAt: updatedSummary.updatedAt,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Collection updated successfully'),
            backgroundColor: Color(0xFF7D54E3),
          ),
        );

        Navigator.of(context).pop(updatedSection); // ignore: unawaited_futures
      } else {
        await repository.createCollection(trimmedName, privacy: _privacy);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Collection created successfully'),
            backgroundColor: Color(0xFF7D54E3),
          ),
        );

        // Refresh collections immediately
        ref.invalidate(mySavesControllerProvider);

        // Close the bottom sheet
        Navigator.of(context).pop(); // ignore: unawaited_futures

        // Return null to indicate creation (not editing)
        // The parent widget will handle refresh
      }
    } catch (e) {
      if (mounted) {
        // Extract user-friendly error message
        var errorMessage = e.toString();
        if (e is HttpException) {
          errorMessage = e.message;
        } else if (errorMessage.contains('HttpException')) {
          // Extract message from HttpException string
          final match = RegExp('HttpException: (.+)').firstMatch(errorMessage);
          if (match != null) {
            errorMessage = match.group(1) ?? errorMessage;
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode
                  ? 'Failed to update collection: $errorMessage'
                  : 'Failed to create collection: $errorMessage',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  PrivacyOption _privacyOptionFromString(String value) {
    switch (value.toLowerCase()) {
      case 'public':
      case 'public list':
        return PrivacyOption.public;
      case 'me only':
        return PrivacyOption.meOnly;
      case 'private':
      default:
        return PrivacyOption.private;
    }
  }
}

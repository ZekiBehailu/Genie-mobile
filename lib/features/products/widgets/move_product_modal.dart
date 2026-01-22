import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/features/products/services/product_service.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/theme.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';

/// Show the move product modal bottom sheet
Future<void> showMoveProductModal(
  BuildContext context, {
  required String productId,
  required String currentCollectionId,
  required VoidCallback onMoved,
  String? currentListId,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (_) => MoveProductModal(
      productId: productId,
      currentCollectionId: currentCollectionId,
      currentListId: currentListId,
      onMoved: onMoved,
    ),
  );
}

class MoveProductModal extends ConsumerStatefulWidget {
  const MoveProductModal({
    super.key,
    required this.productId,
    required this.currentCollectionId,
    required this.currentListId,
    required this.onMoved,
  });
  final String productId;
  final String currentCollectionId;
  final String? currentListId;
  final VoidCallback onMoved;

  @override
  ConsumerState<MoveProductModal> createState() => _MoveProductModalState();
}

class _MoveProductModalState extends ConsumerState<MoveProductModal> {
  String? _selectedCollectionId;
  String? _selectedListId;
  bool _isLoading = false;
  List<CollectionSection> _collections = [];

  @override
  void initState() {
    super.initState();
    unawaited(_loadCollections());
  }

  Future<void> _loadCollections() async {
    try {
      final repository = ref.read(savesRepositoryProvider);
      final collections = await repository.fetchHomeCollections();
      if (mounted) {
        setState(() {
          _collections = collections;
          // Auto-select first collection and list if available
          if (collections.isNotEmpty) {
            _selectedCollectionId = collections.first.id;
            if (collections.first.lists.isNotEmpty) {
              _selectedListId = collections.first.lists.first.id;
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load collections: ${e}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Future<void> _handleMove() async {
    if (_selectedCollectionId == null || _selectedListId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a collection and list'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ProductService.moveProduct(
        productId: widget.productId,
        targetCollectionId: _selectedCollectionId!,
        targetListId: _selectedListId!,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Product moved successfully',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        Navigator.of(context).pop(); // ignore: unawaited_futures
        // Call the callback to refresh UI
        widget.onMoved();
        // Also refresh collections to ensure UI is up to date
        ref.invalidate(mySavesControllerProvider);
      }
    } on HttpException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to move product: ${e}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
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
    final screenHeight = MediaQuery.of(context).size.height;
    final sheetHeight = (screenHeight * 0.7).clamp(400.0, 600.0);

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
        child: Column(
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
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Move Product',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: AppTheme.fontSizeHeadlineSmall,
                  fontWeight: AppTheme.fontWeightSemiBold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Collections List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _collections.length,
                itemBuilder: (context, collectionIndex) {
                  final collection = _collections[collectionIndex];
                  return _CollectionSection(
                    collection: collection,
                    isSelected: _selectedCollectionId == collection.id,
                    selectedListId: _selectedListId,
                    onCollectionSelected: (collectionId) {
                      setState(() {
                        _selectedCollectionId = collectionId;
                        _selectedListId = null; // Reset list selection
                      });
                    },
                    onListSelected: (listId) {
                      setState(() {
                        _selectedListId = listId;
                      });
                    },
                  );
                },
              ),
            ),

            // Move Button
            Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).padding.bottom + 16,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ||
                          _selectedCollectionId == null ||
                          _selectedListId == null
                      ? null
                      : _handleMove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                    ),
                    disabledBackgroundColor: AppTheme.grey300,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Move Product'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionSection extends StatelessWidget {
  const _CollectionSection({
    required this.collection,
    required this.isSelected,
    required this.selectedListId,
    required this.onCollectionSelected,
    required this.onListSelected,
  });
  final CollectionSection collection;
  final bool isSelected;
  final String? selectedListId;
  final ValueChanged<String> onCollectionSelected;
  final ValueChanged<String> onListSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Collection Header
        InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onCollectionSelected(collection.id);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryColor.withOpacity(0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSelected ? AppTheme.primaryColor : AppTheme.grey500,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    collection.title,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: AppTheme.fontSizeBodyLarge,
                      fontWeight: isSelected
                          ? AppTheme.fontWeightSemiBold
                          : AppTheme.fontWeightRegular,
                      color: isSelected
                          ? AppTheme.primaryColor
                          : AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Lists in Collection
        if (isSelected && collection.lists.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 40, top: 8),
            child: Column(
              children: collection.lists.map((list) {
                final isListSelected = selectedListId == list.id;
                return InkWell(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onListSelected(list.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 16),
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: isListSelected
                          ? AppTheme.primaryColor.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isListSelected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: isListSelected
                              ? AppTheme.primaryColor
                              : AppTheme.grey500,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            list.title,
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: AppTheme.fontSizeBodyMedium,
                              fontWeight: isListSelected
                                  ? AppTheme.fontWeightSemiBold
                                  : AppTheme.fontWeightRegular,
                              color: isListSelected
                                  ? AppTheme.primaryColor
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

        const SizedBox(height: 8),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/theme.dart';
import 'package:genie_mobile/features/products/services/product_service.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';
import 'package:genie_mobile/ui/widgets/custom_button.dart';
import 'package:genie_mobile/ui/widgets/custom_input_field.dart';
import 'package:genie_mobile/ui/widgets/keyboard_aware_scroll_view.dart';

/// Show the add product modal bottom sheet
Future<Map<String, dynamic>?> showAddProductModal(
  BuildContext context, {
  required String collectionId,
  required String listId,
}) async {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha:0.4),
    builder: (_) => AddProductModal(
      collectionId: collectionId,
      listId: listId,
    ),
  );
}

class AddProductModal extends ConsumerStatefulWidget {
  const AddProductModal({
    required this.collectionId, required this.listId, super.key,
  });
  final String collectionId;
  final String listId;

  @override
  ConsumerState<AddProductModal> createState() => _AddProductModalState();
}

class _AddProductModalState extends ConsumerState<AddProductModal> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _linkController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController();
  final _imageUrlController = TextEditingController();

  bool _isLoading = false;
  String? _titleError;
  String? _linkError;
  String? _priceError;

  @override
  void dispose() {
    _titleController.dispose();
    _linkController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _titleController.text.isNotEmpty &&
        _linkController.text.isNotEmpty &&
        _titleError == null &&
        _linkError == null &&
        _priceError == null;
  }

  /// Normalizes a URL by adding https:// scheme if missing
  String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return trimmed;

    // If it already has a scheme, return as is
    if (trimmed.contains('://')) {
      return trimmed;
    }

    // Add https:// if missing
    return 'https://$trimmed';
  }

  /// Validates if a string is a valid URL (with or without scheme)
  bool _isValidUrl(String url) {
    if (url.trim().isEmpty) return false;

    // Try parsing with the original URL
    var uri = Uri.tryParse(url);
    if (uri != null && uri.hasScheme) {
      return true;
    }

    // Try parsing with https:// prepended
    final normalized = _normalizeUrl(url);
    uri = Uri.tryParse(normalized);
    return uri != null && uri.hasScheme && uri.host.isNotEmpty;
  }

  Future<void> _handleAdd() async {
    if (!_formKey.currentState!.validate() || !_isFormValid) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final price = _priceController.text.isNotEmpty
          ? double.tryParse(_priceController.text)
          : null;

      // Normalize the URL before sending (add https:// if missing)
      final normalizedLink = _normalizeUrl(_linkController.text.trim());
      final normalizedImageUrl = _imageUrlController.text.trim().isNotEmpty
          ? _normalizeUrl(_imageUrlController.text.trim())
          : null;

      await ProductService.addProduct(
        collectionId: widget.collectionId,
        listId: widget.listId,
        title: _titleController.text.trim(),
        link: normalizedLink,
        price: price,
        category: _categoryController.text.trim().isNotEmpty
            ? _categoryController.text.trim()
            : null,
        imageUrl: normalizedImageUrl,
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
                    'Product added successfully',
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

        // Refresh collections to show new product
        ref.invalidate(mySavesControllerProvider);

        // Also invalidate the list items provider to force refresh
        // This ensures the list screen will refetch items when it rebuilds
        AppLogger.d(
            '[ADD_PRODUCT_MODAL] Invalidating list items provider for listId: ${widget.listId}',);

        Navigator.of(context).pop({
          'success': true,
          'collectionId': widget.collectionId,
          'listId': widget.listId,
        });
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
            content: Text('Failed to add product: $e'),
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
          child: Form(
            key: _formKey,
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
                            color: const Color(0xFF121212).withValues(alpha:0.2),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Title
                  const Text(
                    'Add Product',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: AppTheme.fontSizeHeadlineSmall,
                      fontWeight: AppTheme.fontWeightSemiBold,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title Field
                  CustomInputField(
                    controller: _titleController,
                    label: 'Product Title',
                    placeholder: 'Enter product title',
                    errorText: _titleError,
                    onChanged: (value) {
                      setState(() {
                        if (value.isEmpty) {
                          _titleError = 'Title is required';
                        } else {
                          _titleError = null;
                        }
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Link Field
                  CustomInputField(
                    controller: _linkController,
                    label: 'Link',
                    placeholder: 'Enter product link',
                    errorText: _linkError,
                    keyboardType: TextInputType.url,
                    onChanged: (value) {
                      setState(() {
                        if (value.isEmpty) {
                          _linkError = 'Link is required';
                        } else if (!_isValidUrl(value)) {
                          _linkError = 'Please enter a valid URL';
                        } else {
                          _linkError = null;
                        }
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Link is required';
                      }
                      if (!_isValidUrl(value)) {
                        return 'Please enter a valid URL';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Price Field
                  CustomInputField(
                    controller: _priceController,
                    label: 'Price (Optional)',
                    placeholder: '0.00',
                    errorText: _priceError,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      setState(() {
                        if (value.isNotEmpty &&
                            double.tryParse(value) == null) {
                          _priceError = 'Please enter a valid price';
                        } else {
                          _priceError = null;
                        }
                      });
                    },
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid price';
                        }
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // Category Field
                  CustomInputField(
                    controller: _categoryController,
                    label: 'Category (Optional)',
                    placeholder: 'e.g., Shopping, Stays',
                    onChanged: (value) {},
                  ),

                  const SizedBox(height: 16),

                  // Image URL Field
                  CustomInputField(
                    controller: _imageUrlController,
                    label: 'Image URL (Optional)',
                    placeholder: 'Enter image URL',
                    keyboardType: TextInputType.url,
                    onChanged: (value) {},
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        if (!_isValidUrl(value)) {
                          return 'Please enter a valid URL';
                        }
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 32),

                  // Add Button
                  CustomButton(
                    text: 'Add Product',
                    onPressed: _isLoading || !_isFormValid ? null : _handleAdd,
                    isLoading: _isLoading,
                  ),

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

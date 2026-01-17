import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../collections/services/collection_service.dart';
import '../services/product_service.dart';
import '../../../core/errors.dart';
import '../../../core/theme.dart';
import '../../../ui/widgets/custom_input_field.dart';
import '../../../ui/widgets/custom_button.dart';
import '../../../ui/widgets/keyboard_aware_scroll_view.dart';

/// Edit Product Screen
/// 
/// Allows users to edit product details:
/// - Title
/// - Link
/// - Price
/// - Category
/// - Image URL
class EditProductScreen extends ConsumerStatefulWidget {
  final CollectionItem product;

  const EditProductScreen({
    super.key,
    required this.product,
  });

  @override
  ConsumerState<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends ConsumerState<EditProductScreen> {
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
  void initState() {
    super.initState();
    // Pre-fill with current product data
    _titleController.text = widget.product.title;
    _linkController.text = widget.product.link;
    _priceController.text = widget.product.price?.toStringAsFixed(2) ?? '';
    _categoryController.text = widget.product.category;
    _imageUrlController.text = widget.product.imageUrl;
  }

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

  Future<void> _handleSave() async {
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

      await ProductService.updateProduct(
        productId: widget.product.id,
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
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Product updated successfully',
                    style: const TextStyle(fontSize: 16),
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

        Navigator.of(context).pop(true);
      }
    } on HttpException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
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
            content: Text('Failed to update product: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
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
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: null, // Hide bottom nav on edit screens
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppTheme.textPrimary),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Edit Product',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: AppTheme.fontSizeTitleMedium,
            fontWeight: AppTheme.fontWeightSemiBold,
            color: AppTheme.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: KeyboardAwareScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (value) {
                    setState(() {
                      if (value.isNotEmpty && double.tryParse(value) == null) {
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
                      final uri = Uri.tryParse(value);
                      if (uri == null || !uri.hasScheme) {
                        return 'Please enter a valid URL';
                      }
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),

                // Save Button
                CustomButton(
                  text: 'Save Changes',
                  onPressed: _isLoading || !_isFormValid ? null : _handleSave,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


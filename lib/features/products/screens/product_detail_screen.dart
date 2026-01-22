import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:genie_mobile/features/collections/services/collection_service.dart';
import 'package:genie_mobile/features/collections/presentation/product_action_sheet.dart';
import 'package:genie_mobile/features/products/services/product_service.dart';
import 'package:genie_mobile/features/products/widgets/add_affiliate_utms_modal.dart';
import 'package:genie_mobile/features/products/widgets/move_product_modal.dart';
import 'package:genie_mobile/features/saves/presentation/share_bottom_sheet.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/theme.dart';

/// Product Detail Screen
///
/// Displays full product details with:
/// - Product image
/// - Product title and description
/// - Price information
/// - Link
/// - Action buttons (Share, Edit, Delete)
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    this.collectionId,
    this.listId,
  });
  final String productId;
  final String? collectionId;
  final String? listId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  CollectionItem? _product;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final product = await ProductService.getProductDetails(widget.productId);
      if (mounted) {
        setState(() {
          _product = product;
          _isLoading = false;
        });
      }
    } on HttpException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load product details';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleEdit() async {
    if (_product == null) return;

    HapticFeedback.lightImpact();
    final result = await NavigationService.navigateTo(
      '/edit-product',
      arguments: {'product': _product},
    );

    if (result == true && mounted) {
      // Reload product after edit
      _loadProduct();
    }
  }

  Future<void> _handleDelete() async {
    if (_product == null) return;

    HapticFeedback.lightImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteProductDialog(product: _product!),
    );

    if ((confirmed ?? false) && mounted) {
      try {
        await ProductService.deleteProduct(widget.productId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Product deleted successfully',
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
          Navigator.of(context).pop(true);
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
      }
    }
  }

  Future<void> _handleMove() async {
    if (_product == null || widget.collectionId == null) return;

    HapticFeedback.lightImpact();
    await showMoveProductModal(
      context,
      productId: widget.productId,
      currentCollectionId: widget.collectionId!,
      currentListId: widget.listId,
      onMoved: () {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      },
    );
  }

  Future<void> _handleAddAffiliateUTMs() async {
    if (_product == null) return;

    HapticFeedback.lightImpact();
    await showAddAffiliateUTMsModal(
      context,
      productId: widget.productId,
      onSaved: () {
        if (mounted) {
          // Reload product to show updated UTMs
          _loadProduct();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Affiliate UTMs added successfully',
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
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            _buildAppBar(),

            // Content
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? _buildErrorView()
                      : _product != null
                          ? _buildProductContent()
                          : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0x1A000000),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF121212)),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
          const Expanded(
            child: Text(
              'Product Details',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeTitleMedium,
                fontWeight: AppTheme.fontWeightSemiBold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if (_product != null)
            IconButton(
              icon: const Icon(Icons.more_vert, color: Color(0xFF121212)),
              onPressed: () {
                HapticFeedback.lightImpact();
                showProductActionSheet(
                  context,
                  item: _product!,
                  onEdit: _handleEdit,
                  onAddAffiliateUtms: _handleAddAffiliateUTMs,
                  onMove: _handleMove,
                  onDelete: _handleDelete,
                );
              },
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppTheme.errorColor,
            ),
            const SizedBox(height: 16),
            Text(
              _error ?? 'Failed to load product',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeBodyLarge,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductContent() {
    if (_product == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          _buildProductImage(),

          // Product Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  _product!.title,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: AppTheme.fontSizeHeadlineSmall,
                    fontWeight: AppTheme.fontWeightSemiBold,
                    color: AppTheme.textPrimary,
                  ),
                ),

                const SizedBox(height: 8),

                // Price
                if (_product!.price != null)
                  Text(
                    '\$${_product!.price!.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: AppTheme.fontSizeTitleLarge,
                      fontWeight: AppTheme.fontWeightSemiBold,
                      color: AppTheme.primaryColor,
                    ),
                  ),

                const SizedBox(height: 16),

                // Category
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.grey100,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                  ),
                  child: Text(
                    _product!.category,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: AppTheme.fontSizeBodySmall,
                      fontWeight: AppTheme.fontWeightMedium,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Link Section
                _buildLinkSection(),

                const SizedBox(height: 24),

                // Action Buttons
                _buildActionButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage() {
    return Container(
      width: double.infinity,
      height: 300,
      color: AppTheme.grey100,
      child: CachedNetworkImage(
        imageUrl: _product!.imageUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(),
        ),
        errorWidget: (context, url, error) => ColoredBox(
          color: AppTheme.grey100,
          child: const Icon(
            Icons.image_not_supported,
            size: 64,
            color: AppTheme.grey500,
          ),
        ),
      ),
    );
  }

  Widget _buildLinkSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Link',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: AppTheme.fontSizeTitleSmall,
            fontWeight: AppTheme.fontWeightSemiBold,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.grey100,
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
            border: Border.all(
              color: AppTheme.grey300,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.link,
                size: 20,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _product!.link,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: AppTheme.fontSizeBodyMedium,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Share Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              HapticFeedback.lightImpact();
              final shareLink = _product?.shareLink;
              await showShareBottomSheet(
                context,
                shareLink: shareLink,
                title: _product?.title,
              );
            },
            icon: const Icon(Icons.share_outlined),
            label: const Text('Share'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              side: const BorderSide(color: AppTheme.primaryColor),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Edit Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _handleEdit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Product'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DeleteProductDialog extends StatelessWidget {
  const _DeleteProductDialog({required this.product});
  final CollectionItem product;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      title: const Text(
        'Delete Product',
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: AppTheme.fontSizeTitleLarge,
          fontWeight: AppTheme.fontWeightSemiBold,
        ),
      ),
      content: Text(
        'Are you sure you want to delete "${product.title}"? This action cannot be undone.',
        style: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: AppTheme.fontSizeBodyLarge,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.errorColor,
          ),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

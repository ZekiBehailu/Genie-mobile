import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/core/theme.dart';
import 'package:genie_mobile/features/collections/presentation/product_action_sheet.dart';
import 'package:genie_mobile/features/collections/providers/collection_provider.dart';
import 'package:genie_mobile/features/collections/screens/empty_collection_list_screen.dart';
import 'package:genie_mobile/features/collections/services/collection_service.dart';
import 'package:genie_mobile/features/collections/services/collection_share_service.dart';
import 'package:genie_mobile/features/products/services/product_service.dart';
import 'package:genie_mobile/features/products/widgets/add_affiliate_utms_modal.dart';
import 'package:genie_mobile/features/products/widgets/add_product_modal.dart';
import 'package:genie_mobile/features/products/widgets/move_product_modal.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/collection_action_sheet.dart';
import 'package:genie_mobile/features/saves/presentation/create_collection_popup/create_collection_bottom_sheet.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';
import 'package:genie_mobile/features/saves/presentation/share_bottom_sheet.dart';
import 'package:genie_mobile/ui/widgets/bottom_nav_bar.dart';
import 'package:genie_mobile/ui/widgets/empty_state.dart';
import 'package:genie_mobile/ui/widgets/skeleton_loader.dart';
import 'package:genie_mobile/ui/widgets/toast_message.dart';
import 'package:url_launcher/url_launcher.dart';

class CollectionDetailScreen extends ConsumerStatefulWidget {
  const CollectionDetailScreen({
    required this.collection,
    super.key,
  });
  final CollectionSection collection;

  @override
  ConsumerState<CollectionDetailScreen> createState() =>
      _CollectionDetailScreenState();
}

class _CollectionDetailScreenState
    extends ConsumerState<CollectionDetailScreen> {
  static const double _horizontalPadding = 16;
  static const double _sectionSpacing = 20;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final safeBottom = mediaQuery.padding.bottom;
    const desiredFabOffset = 106.0;
    final defaultFabOffset = 16.0 + safeBottom;
    final extraFabPadding = math.max(desiredFabOffset - defaultFabOffset, 0);

    final asyncState = ref.watch(
      collectionDetailProvider(widget.collection.id),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopNavigationBar(
              title: widget.collection.title,
              onBack: () {
                HapticFeedback.lightImpact();
                unawaited(Navigator.of(context).maybePop());
              },
              onAdd: () async {
                HapticFeedback.lightImpact();
                // Use the collection's lists from widget.collection
                if (widget.collection.lists.isNotEmpty) {
                  final firstList = widget.collection.lists.first;
                  final result = await showAddProductModal(
                    context,
                    collectionId: widget.collection.id,
                    listId: firstList.id,
                  );
                  if (result != null && mounted) {
                    // Refresh the collection detail
                    ref.invalidate(
                      collectionDetailProvider(widget.collection.id),
                    );
                    // Also refresh the parent collections list
                    ref.invalidate(mySavesControllerProvider);
                  }
                } else {
                  if (mounted) {
                    ToastMessage.showWarning(
                      context,
                      message: 'Please create a list first',
                    );
                  }
                }
              },
              onShare: () async {
                HapticFeedback.lightImpact();
                try {
                  final shareLink = await CollectionShareService.getShareLink(
                    widget.collection.id,
                  );
                  if (!context.mounted) return;
                  await showShareBottomSheet(
                    context,
                    shareLink: shareLink,
                    title: widget.collection.title,
                  );
                } on Exception catch (e) {
                  if (!context.mounted) return;
                  ToastMessage.showError(
                    context,
                    message: 'Failed to get share link: $e',
                  );
                }
              },
              onMore: () {
                HapticFeedback.lightImpact();
                showCollectionActionSheet(
                  context,
                  onEdit: () async {
                    final updatedCollection =
                        await showCreateCollectionBottomSheet(
                      context,
                      initialCollection: widget.collection,
                      initialPrivacy: 'Private',
                    );

                    if (updatedCollection != null) {
                      if (!context.mounted) return;
                      unawaited(Navigator.of(context).maybePop());
                      if (!context.mounted) return;
                      unawaited(
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => CollectionDetailScreen(
                              collection: updatedCollection,
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  onDelete: () async {
                    await _handleDelete(context);
                  },
                );
              },
            ),
            // Search Bar
            _SearchBar(
              controller: _searchController,
              onChanged: (query) {
                setState(() {
                  _searchQuery = query;
                });
              },
            ),
            Expanded(
              child: asyncState.when(
                loading: () => const _LoadingView(),
                error: (error, stackTrace) => _ErrorView(
                  error: error,
                  onRetry: () => ref
                      .read(
                        collectionDetailProvider(widget.collection.id).notifier,
                      )
                      .refresh(),
                ),
                data: (detailState) {
                  // Check if collection has lists, not just items
                  // A new list might have no items yet, but it still exists
                  final hasLists = widget.collection.lists.isNotEmpty;
                  final hasItems = detailState.detail.items.isNotEmpty;

                  // Only show empty screen if there are no lists AND no items
                  if (!hasLists && !hasItems) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => EmptyCollectionListScreen(
                            collection: widget.collection,
                          ),
                        ),
                      );
                    });
                    return const SizedBox.shrink();
                  }

                  // Filter products by search query
                  final filteredState = _searchQuery.isEmpty
                      ? detailState
                      : _filterStateBySearch(detailState, _searchQuery);

                  // Show empty state only if no products after filtering AND no lists
                  if (filteredState.detail.items.isEmpty && !hasLists) {
                    if (_searchQuery.isNotEmpty) {
                      return EmptyState.noSearchResults(query: _searchQuery);
                    }
                    return EmptyState.emptyLists();
                  }

                  // If we have lists but no items, still show the content (lists will be visible)
                  // The lists might be empty, but they exist and can be clicked to add items

                  return _CollectionDetailContent(
                    state: filteredState,
                    horizontalPadding: _horizontalPadding,
                    sectionSpacing: _sectionSpacing,
                    searchQuery: _searchQuery,
                    onChipTap: (category) => ref
                        .read(
                          collectionDetailProvider(widget.collection.id)
                              .notifier,
                        )
                        .selectCategory(category),
                    onSeeAll: (category) {
                      // Navigate to filtered view showing all products in this category
                      // For now, filter the current view by category
                      ref
                          .read(
                            collectionDetailProvider(widget.collection.id)
                                .notifier,
                          )
                          .selectCategory(category);
                    },
                    onProductTap: (item) async {
                      final result = await NavigationService.navigateTo(
                        AppRoutes.productDetail,
                        arguments: {
                          'productId': item.id,
                          'collectionId': widget.collection.id,
                          'listId': widget.collection.lists.isNotEmpty
                              ? widget.collection.lists.first.id
                              : null,
                        },
                      );
                      // If product was deleted, refresh the collection
                      if (result == true && mounted) {
                        unawaited(
                          ref
                              .read(
                                collectionDetailProvider(widget.collection.id)
                                    .notifier,
                              )
                              .refresh(),
                        );
                        ref.invalidate(mySavesControllerProvider);
                      }
                    },
                    onMoreTap: (item) {
                      unawaited(
                        showProductActionSheet(
                          context,
                          item: item,
                          onEdit: () async {
                            final result = await NavigationService.navigateTo(
                              AppRoutes.editProduct,
                              arguments: {'product': item},
                            );
                            if (result == true) {
                              // Refresh the collection
                              unawaited(
                                ref
                                    .read(
                                      collectionDetailProvider(
                                        widget.collection.id,
                                      ).notifier,
                                    )
                                    .refresh(),
                              );
                            }
                          },
                          onAddAffiliateUtms: () {
                            unawaited(
                              showAddAffiliateUTMsModal(
                                context,
                                productId: item.id,
                                onSaved: () {
                                  // Refresh the collection to show updated product
                                  unawaited(
                                    ref
                                        .read(
                                          collectionDetailProvider(
                                            widget.collection.id,
                                          ).notifier,
                                        )
                                        .refresh(),
                                  );
                                },
                              ),
                            );
                          },
                          onMove: () {
                            unawaited(
                              showMoveProductModal(
                                context,
                                productId: item.id,
                                currentCollectionId: widget.collection.id,
                                currentListId:
                                    widget.collection.lists.isNotEmpty
                                        ? widget.collection.lists.first.id
                                        : null,
                                onMoved: () {
                                  // Refresh the collection
                                  unawaited(
                                    ref
                                        .read(
                                          collectionDetailProvider(
                                            widget.collection.id,
                                          ).notifier,
                                        )
                                        .refresh(),
                                  );
                                },
                              ),
                            );
                          },
                          onDelete: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                title: const Text('Delete Product'),
                                content: Text(
                                  'Are you sure you want to delete "${item.title}"? This action cannot be undone.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: const Color(0xFFE30808),
                                    ),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );

                            if (confirmed ?? false) {
                              try {
                                await ProductService.deleteProduct(item.id);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: Colors.white,
                                          ),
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
                                  // Refresh the collection
                                  unawaited(
                                    ref
                                        .read(
                                          collectionDetailProvider(
                                            widget.collection.id,
                                          ).notifier,
                                        )
                                        .refresh(),
                                  );
                                }
                              } on HttpException catch (e) {
                                if (context.mounted) {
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
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: extraFabPadding.toDouble()),
        child: _FloatingActionButton(
          onPressed: () async {
            HapticFeedback.lightImpact();
            if (widget.collection.lists.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please create a list first'),
                  backgroundColor: Colors.orange,
                ),
              );
              return;
            }
            final result = await showAddProductModal(
              context,
              collectionId: widget.collection.id,
              listId: widget.collection.lists.first.id,
            );
            if (result != null && result['success'] == true) {
              // Refresh the collection
              unawaited(
                ref
                    .read(
                        collectionDetailProvider(widget.collection.id).notifier)
                    .refresh(),
              );
            }
          },
        ),
      ),
      bottomNavigationBar: const BottomNavBar(activeIndex: 0),
    );
  }

  Future<void> _handleDelete(BuildContext context) async {
    Navigator.of(context).pop();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Collection'),
        content: Text(
          'Are you sure you want to delete "${widget.collection.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFE30808),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      if (!context.mounted) return;
      try {
        final repository = ref.read(savesRepositoryProvider);
        await repository.deleteCollection(widget.collection.id);
        if (!context.mounted) return;
        ToastMessage.showSuccess(
          context,
          message: 'Collection deleted successfully',
        );
        // Refresh parent collections
        ref.invalidate(mySavesControllerProvider);
        // Navigate back
        Navigator.of(context).pop();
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
          message: 'Failed to delete collection: $e',
        );
      }
    }
  }

  CollectionDetailState _filterStateBySearch(
    CollectionDetailState state,
    String query,
  ) {
    final queryLower = query.toLowerCase();
    final filteredItems = state.detail.items.where((item) {
      return item.title.toLowerCase().contains(queryLower) ||
          item.category.toLowerCase().contains(queryLower) ||
          (item.link.toLowerCase().contains(queryLower));
    }).toList();

    final filteredCategories =
        filteredItems.map((item) => item.category).toSet().toList();

    return CollectionDetailState(
      detail: CollectionDetail(
        id: state.detail.id,
        name: state.detail.name,
        categories: filteredCategories,
        items: filteredItems,
      ),
      selectedCategory: state.selectedCategory,
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color.fromRGBO(18, 18, 18, 0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFFE7E7E7),
          ),
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Color(0xFF121212),
          ),
          decoration: InputDecoration(
            hintText: 'Search products...',
            hintStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x99121212),
            ),
            prefixIcon: const Icon(
              Icons.search,
              size: 20,
              color: Color(0x99121212),
            ),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      size: 20,
                      color: Color(0x99121212),
                    ),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionDetailContent extends StatelessWidget {
  const _CollectionDetailContent({
    required this.state,
    required this.horizontalPadding,
    required this.sectionSpacing,
    required this.onChipTap,
    required this.onSeeAll,
    required this.onProductTap,
    required this.onMoreTap,
    this.searchQuery = '',
  });
  final CollectionDetailState state;
  final double horizontalPadding;
  final double sectionSpacing;
  final String searchQuery;
  final ValueChanged<String> onChipTap;
  final ValueChanged<String> onSeeAll;
  final ValueChanged<CollectionItem> onProductTap;
  final ValueChanged<CollectionItem> onMoreTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -37,
          left: 0,
          right: 0,
          child: Container(
            height: 81,
            decoration: const BoxDecoration(
              color: Color(0xFF7D54E3),
              boxShadow: [
                BoxShadow(
                  color: Color(0x1A7D54E3),
                  blurRadius: 75,
                ),
              ],
            ),
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            color: Color.fromRGBO(248, 247, 252, 0.6),
          ),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    if (searchQuery.isEmpty)
                      _CategoryChipsRow(
                        categories: state.categories,
                        selectedCategory: state.selectedCategory,
                        onChipTap: onChipTap,
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Search results for "$searchQuery"',
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF121212),
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final category = state.visibleCategories.elementAt(index);
                      final items = state.itemsForCategory(category);
                      final count = state.itemCountFor(category);
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == state.visibleCategories.length - 1
                              ? 120
                              : sectionSpacing,
                        ),
                        child: _CategorySection(
                          category: category,
                          itemCount: count,
                          items: items,
                          onSeeAll: () => onSeeAll(category),
                          onProductTap: onProductTap,
                          onMoreTap: onMoreTap,
                        ),
                      );
                    },
                    childCount: state.visibleCategories.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChipsRow extends StatelessWidget {
  const _CategoryChipsRow({
    required this.categories,
    required this.selectedCategory,
    required this.onChipTap,
  });
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onChipTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;
          return GestureDetector(
            onTap: () => onChipTap(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF7D54E3) : Colors.white,
                borderRadius: BorderRadius.circular(100),
                border: isSelected
                    ? null
                    : Border.all(
                        color: const Color.fromRGBO(18, 18, 18, 0.08),
                      ),
                boxShadow: isSelected
                    ? [
                        const BoxShadow(
                          color: Color(0x1A7D54E3),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 20 / 14,
                    color: isSelected ? Colors.white : const Color(0xFF121212),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.category,
    required this.itemCount,
    required this.items,
    required this.onSeeAll,
    required this.onProductTap,
    required this.onMoreTap,
  });
  final String category;
  final int itemCount;
  final List<CollectionItem> items;
  final VoidCallback onSeeAll;
  final ValueChanged<CollectionItem> onProductTap;
  final ValueChanged<CollectionItem> onMoreTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  category,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 28 / 18,
                    color: Color(0xFF121212),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _formatCount(itemCount, category),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 20 / 14,
                    color: Color.fromRGBO(18, 18, 18, 0.8),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: onSeeAll,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFEFEF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'See all',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 20 / 14,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _ProductGrid(
          items: items,
          onProductTap: onProductTap,
          onMoreTap: onMoreTap,
        ),
      ],
    );
  }

  static String _formatCount(int count, String category) {
    final suffix = category.toLowerCase() == 'shopping' ? 'products' : 'lists';
    return '$count $suffix';
  }
}

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({
    required this.items,
    required this.onProductTap,
    required this.onMoreTap,
  });
  final List<CollectionItem> items;
  final ValueChanged<CollectionItem> onProductTap;
  final ValueChanged<CollectionItem> onMoreTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Wrap(
          spacing: 23,
          runSpacing: 20,
          children: items
              .map(
                (item) => _ProductCard(
                  item: item,
                  onTap: () => onProductTap(item),
                  onMoreTap: () => onMoreTap(item),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.item,
    required this.onTap,
    required this.onMoreTap,
  });
  final CollectionItem item;
  final VoidCallback onTap;
  final VoidCallback onMoreTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 160,
        height: 246,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: item.imageUrl,
                    width: 160,
                    height: 196,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 160,
                      height: 196,
                      color: AppTheme.grey100,
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 160,
                      height: 196,
                      color: AppTheme.grey100,
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 32,
                        color: AppTheme.grey500,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onMoreTap();
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F3F3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.more_vert,
                          size: 18,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                if (item.price != null)
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        '\$${item.price!.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 20 / 14,
                          color: Color(0xFF121212),
                        ),
                      ),
                    ),
                  ),
                if (item.hasNote)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(125, 84, 227, 0.08),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.edit_note,
                          size: 16,
                          color: Color(0xFF7D54E3),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 24 / 16,
                color: Color(0xFF121212),
              ),
            ),
            const SizedBox(height: 2),
            Builder(
              builder: (context) => GestureDetector(
                onTap: () async {
                  if (item.link.isNotEmpty) {
                    try {
                      final uri = Uri.parse(item.link);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      } else {
                        if (!context.mounted) return;
                        ToastMessage.showError(
                          context,
                          message: 'Could not open link',
                        );
                      }
                    } catch (e) {
                      if (!context.mounted) return;
                      ToastMessage.showError(
                        context,
                        message: 'Invalid link: $e',
                      );
                    }
                  }
                },
                child: Text(
                  item.link,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 16 / 12,
                    color: Color(0xFF1675FA),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopNavigationBar extends StatelessWidget {
  const _TopNavigationBar({
    required this.title,
    required this.onBack,
    required this.onAdd,
    required this.onShare,
    required this.onMore,
  });
  final String title;
  final VoidCallback onBack;
  final VoidCallback onAdd;
  final VoidCallback onShare;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color.fromRGBO(18, 18, 18, 0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            child: const Icon(
              Icons.chevron_left,
              size: 20,
              color: Color(0xFF121212),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 24 / 16,
                color: Color(0xFF121212),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _IconButton(icon: Icons.add_circle_outline, onTap: onAdd),
          const SizedBox(width: 12),
          _IconButton(icon: Icons.ios_share, onTap: onShare),
          const SizedBox(width: 12),
          _IconButton(icon: Icons.more_vert, onTap: onMore),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.onTap,
  });
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 20,
        height: 20,
        child: Icon(
          icon,
          size: 20,
          color: const Color(0xFF121212),
        ),
      ),
    );
  }
}

class _FloatingActionButton extends StatelessWidget {
  const _FloatingActionButton({
    required this.onPressed,
  });
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Material(
        color: const Color(0xFF7D54E3),
        elevation: 10,
        shadowColor: const Color.fromRGBO(125, 84, 227, 0.35),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: const Center(
            child: Icon(
              Icons.auto_awesome,
              size: 24,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 160 / 246,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return const ProductCardSkeleton();
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.error,
    required this.onRetry,
  });
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final errorMessage = error.toString().replaceAll('HttpException: ', '');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Color(0xFF7D54E3),
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load collection',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF121212),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0x80121212),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7D54E3),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

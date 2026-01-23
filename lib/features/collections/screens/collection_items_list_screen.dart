import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/features/collections/presentation/product_action_sheet.dart';
import 'package:genie_mobile/features/collections/providers/collection_items_provider.dart';
import 'package:genie_mobile/features/collections/services/collection_items_service.dart';
import 'package:genie_mobile/features/collections/services/collection_service.dart';
import 'package:genie_mobile/features/lists/services/list_service.dart';
import 'package:genie_mobile/features/lists/widgets/edit_list_modal.dart';
import 'package:genie_mobile/features/products/services/product_service.dart';
import 'package:genie_mobile/features/products/widgets/add_affiliate_utms_modal.dart';
import 'package:genie_mobile/features/products/widgets/add_product_modal.dart';
import 'package:genie_mobile/features/products/widgets/move_product_modal.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/collection_action_sheet.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';
import 'package:genie_mobile/features/saves/presentation/share_bottom_sheet.dart';
import 'package:genie_mobile/ui/widgets/bottom_nav_bar.dart';
import 'package:genie_mobile/ui/widgets/skeleton_loader.dart';
import 'package:genie_mobile/ui/widgets/toast_message.dart';
import 'package:url_launcher/url_launcher.dart';

class CollectionItemsListScreen extends ConsumerStatefulWidget {
  const CollectionItemsListScreen({
    required this.list,
    required this.collectionId,
    super.key,
  });
  final SavedListCard list;
  final String collectionId;

  @override
  ConsumerState<CollectionItemsListScreen> createState() =>
      _CollectionItemsListScreenState();
}

class _CollectionItemsListScreenState
    extends ConsumerState<CollectionItemsListScreen> {
  bool _isGridView = true;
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

    // Create a stable string key to avoid map equality issues
    final providerKey = '${widget.list.id}|${widget.collectionId}';

    debugPrint('👀 [COLLECTION_ITEMS_LIST] Watching provider');
    debugPrint('   listId: ${widget.list.id}');
    debugPrint('   collectionId: ${widget.collectionId}');
    debugPrint('   key: $providerKey');

    final asyncState = ref.watch(
      listItemsProvider(providerKey),
    );

    // Log state changes - this runs on every build
    debugPrint(
      '🔄 [COLLECTION_ITEMS_LIST] Building widget, checking asyncState...',
    );
    debugPrint('   asyncState.hasValue: ${asyncState.hasValue}');
    debugPrint('   asyncState.hasError: ${asyncState.hasError}');
    debugPrint('   asyncState.isLoading: ${asyncState.isLoading}');
    debugPrint('   asyncState.isRefreshing: ${asyncState.isRefreshing}');

    if (asyncState.hasValue) {
      final data = asyncState.value!;
      debugPrint(
        '✅ [COLLECTION_ITEMS_LIST] Provider HAS VALUE: ${data.items.length} items',
      );
      debugPrint(
        '   First item: ${data.items.isNotEmpty ? data.items.first.title : "none"}',
      );
    }

    asyncState.when(
      data: (data) {
        debugPrint(
          '✅ [COLLECTION_ITEMS_LIST] Provider state: DATA with ${data.items.length} items',
        );
        debugPrint(
          '   First item: ${data.items.isNotEmpty ? data.items.first.title : "none"}',
        );
      },
      loading: () {
        debugPrint('⏳ [COLLECTION_ITEMS_LIST] Provider state: LOADING');
      },
      error: (err, stack) {
        debugPrint('❌ [COLLECTION_ITEMS_LIST] Provider state: ERROR - $err');
        debugPrint('   Stack: $stack');
      },
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _TopNavigationBar(
              title: widget.list.title,
              isGridView: _isGridView,
              onBack: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).maybePop(); // ignore: discarded_futures
              },
              onToggleView: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _isGridView = !_isGridView;
                });
              },
              onAdd: () async {
                HapticFeedback.lightImpact();
                final result = await showAddProductModal(
                  context,
                  collectionId: widget.collectionId,
                  listId: widget.list.id,
                );
                if (result != null && mounted) {
                  debugPrint(
                    '🔄 [COLLECTION_ITEMS_LIST] Product added, refreshing list...',
                  );

                  // Invalidate the provider first to force a fresh fetch
                  ref.invalidate(listItemsProvider(providerKey));

                  // Wait a bit for API to sync, then refresh with retry logic
                  final provider =
                      ref.read(listItemsProvider(providerKey).notifier);

                  // Retry up to 5 times with progressive delays
                  for (var attempt = 1; attempt <= 5; attempt++) {
                    await Future.delayed(Duration(milliseconds: 500 * attempt));
                    if (mounted) {
                      debugPrint(
                        '🔄 [COLLECTION_ITEMS_LIST] Refresh attempt $attempt/5...',
                      );
                      try {
                        await provider.refresh();
                        // Check if we got items
                        final currentState =
                            ref.read(listItemsProvider(providerKey));
                        currentState.whenData((listItems) {
                          debugPrint(
                            '✅ [COLLECTION_ITEMS_LIST] Found ${listItems.items.length} items after attempt $attempt',
                          );
                          if (listItems.items.isNotEmpty || attempt == 5) {
                            return; // Stop retrying if we have items or this is the last attempt
                          }
                        });
                        if (attempt == 5) break; // Stop after last attempt
                      } on Exception catch (e) {
                        debugPrint(
                          '⚠️ [COLLECTION_ITEMS_LIST] Error on attempt $attempt: $e',
                        );
                        if (attempt == 5) {
                          // Last attempt failed, show error
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Product added but failed to refresh list. Please pull to refresh.',
                              ),
                              backgroundColor: Colors.orange,
                              duration: Duration(seconds: 3),
                            ),
                          );
                        }
                      }
                    }
                  }
                }
              },
              onShare: () async {
                HapticFeedback.lightImpact();
                try {
                  // Get list share link
                  final shareLink =
                      await ListService.getShareLink(widget.list.id);
                  if (!context.mounted) return;
                  await showShareBottomSheet(
                    context,
                    shareLink: shareLink,
                    title: widget.list.title,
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
                unawaited(
                  showCollectionActionSheet(
                    context,
                    onEdit: () async {
                      Navigator.of(context).pop(); // Close action sheet first
                      await showEditListModal(
                        context,
                        listId: widget.list.id,
                        currentName: widget.list.title,
                        onSaved: () {
                          // Refresh the list
                          ref.invalidate(listItemsProvider(providerKey));
                          // Optionally refresh parent collections
                          ref.invalidate(mySavesControllerProvider);
                        },
                      );
                    },
                    onDelete: () async {
                      await _handleDelete(context);
                    },
                  ),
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
              child: RefreshIndicator(
                onRefresh: () async {
                  debugPrint(
                    '🔄 [COLLECTION_ITEMS_LIST] Pull to refresh triggered',
                  );
                  ref.invalidate(listItemsProvider(providerKey));
                  await ref
                      .read(listItemsProvider(providerKey).notifier)
                      .refresh();
                },
                child: asyncState.when(
                  loading: () {
                    debugPrint(
                      '⏳ [COLLECTION_ITEMS_LIST] Showing loading view',
                    );
                    return const _LoadingView();
                  },
                  error: (error, stackTrace) {
                    debugPrint(
                      '❌ [COLLECTION_ITEMS_LIST] Showing error view: $error',
                    );
                    return _ErrorView(
                      error: error,
                      onRetry: () async {
                        debugPrint(
                          '🔄 [COLLECTION_ITEMS_LIST] Retry button clicked',
                        );
                        ref.invalidate(listItemsProvider(providerKey));
                        await ref
                            .read(listItemsProvider(providerKey).notifier)
                            .refresh();
                      },
                    );
                  },
                  data: (listItems) {
                    // Use debugPrint which works in release mode
                    debugPrint(
                      '🎯 [COLLECTION_ITEMS_LIST] DATA STATE REACHED! Rendering with ${listItems.items.length} items',
                    );
                    debugPrint(
                      '   📦 listItems.items.length: ${listItems.items.length}',
                    );
                    debugPrint(
                      '   📦 listItems.items.isEmpty: ${listItems.items.isEmpty}',
                    );
                    debugPrint(
                      '   📦 listItems.productsCount: ${listItems.productsCount}',
                    );
                    debugPrint('   List ID: ${listItems.listId}');
                    debugPrint('   List Name: ${listItems.listName}');
                    debugPrint('   Category: ${listItems.category}');
                    debugPrint('   Products Count: ${listItems.productsCount}');

                    if (listItems.items.isEmpty) {
                      debugPrint(
                        '⚠️ [COLLECTION_ITEMS_LIST] No items to display - showing empty state',
                      );
                      return _EmptyStateView(
                        listId: widget.list.id,
                        collectionId: widget.collectionId,
                        itemsCount: listItems.productsCount,
                        onAdd: () async {
                          HapticFeedback.lightImpact();
                          final result = await showAddProductModal(
                            context,
                            collectionId: widget.collectionId,
                            listId: widget.list.id,
                          );
                          if (result != null && mounted) {
                            debugPrint(
                              '🔄 [COLLECTION_ITEMS_LIST] Product added, invalidating provider...',
                            );
                            ref.invalidate(listItemsProvider(providerKey));
                            // Wait and refresh
                            await Future.delayed(
                              const Duration(milliseconds: 1500),
                            );
                            if (mounted) {
                              await ref
                                  .read(listItemsProvider(providerKey).notifier)
                                  .refresh();
                            }
                          }
                        },
                      );
                    }

                    // Filter items by search query
                    debugPrint(
                      '🔍 [COLLECTION_ITEMS_LIST] Search query: "$_searchQuery"',
                    );
                    final filteredItems = _searchQuery.isEmpty
                        ? listItems
                        : _filterItemsBySearch(listItems, _searchQuery);

                    debugPrint(
                      '📦 [COLLECTION_ITEMS_LIST] After filtering: ${filteredItems.items.length} items',
                    );
                    debugPrint(
                      '🎨 [COLLECTION_ITEMS_LIST] Building _ListItemsContent widget',
                    );

                    return _ListItemsContent(
                      listItems: filteredItems,
                      isGridView: _isGridView,
                      collectionId: widget.collectionId,
                      listId: widget.list.id,
                      searchQuery: _searchQuery,
                      onProductTap: (item) async {
                        final result = await NavigationService.navigateTo(
                          AppRoutes.productDetail,
                          arguments: {
                            'productId': item.id,
                            'collectionId': widget.collectionId,
                            'listId': widget.list.id,
                          },
                        );
                        // If product was deleted or edited, refresh the list
                        if (result == true && mounted) {
                          unawaited(
                            ref
                                .read(listItemsProvider(providerKey).notifier)
                                .refresh(),
                          );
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
                                // Refresh the list
                                unawaited(
                                  ref
                                      .read(
                                        listItemsProvider(providerKey).notifier,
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
                                    // Refresh the list to show updated product
                                    unawaited(
                                      ref
                                          .read(
                                            listItemsProvider(providerKey)
                                                .notifier,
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
                                  currentCollectionId: widget.collectionId,
                                  currentListId: widget.list.id,
                                  onMoved: () {
                                    // Refresh the list
                                    unawaited(
                                      ref
                                          .read(
                                            listItemsProvider(providerKey)
                                                .notifier,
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
                                        foregroundColor:
                                            const Color(0xFFE30808),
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
                                            const SizedBox(width: 12),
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
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                    );
                                    // Refresh the list
                                    unawaited(
                                      ref
                                          .read(
                                            listItemsProvider(providerKey)
                                                .notifier,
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
                                          borderRadius:
                                              BorderRadius.circular(10),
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
            final result = await showAddProductModal(
              context,
              collectionId: widget.collectionId,
              listId: widget.list.id,
            );
            if (result != null && result['success'] == true) {
              debugPrint(
                '🔄 [COLLECTION_ITEMS_LIST] Product added via FAB, refreshing list...',
              );

              // Invalidate the provider first to force a fresh fetch
              ref.invalidate(listItemsProvider(providerKey));

              // Wait a bit for API to sync, then refresh with retry logic
              final provider =
                  ref.read(listItemsProvider(providerKey).notifier);

              // Retry up to 5 times with progressive delays
              for (var attempt = 1; attempt <= 5; attempt++) {
                await Future.delayed(Duration(milliseconds: 500 * attempt));
                if (mounted) {
                  debugPrint(
                    '🔄 [COLLECTION_ITEMS_LIST] FAB refresh attempt $attempt/5...',
                  );
                  try {
                    await provider.refresh();
                    // Check if we got items
                    final currentState =
                        ref.read(listItemsProvider(providerKey));
                    currentState.whenData((listItems) {
                      debugPrint(
                        '✅ [COLLECTION_ITEMS_LIST] Found ${listItems.items.length} items after attempt $attempt',
                      );
                    });
                    if (attempt == 5) break; // Stop after last attempt
                  } on Exception catch (e) {
                    debugPrint(
                      '⚠️ [COLLECTION_ITEMS_LIST] Error on FAB attempt $attempt: $e',
                    );
                  }
                }
              }
            }
          },
        ),
      ),
      bottomNavigationBar: const BottomNavBar(activeIndex: 0),
    );
  }

  Future<void> _handleDelete(BuildContext context) async {
    Navigator.of(context).pop(); // Close action sheet first

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete List'),
        content: Text(
          'Are you sure you want to delete "${widget.list.title}"? This action cannot be undone.',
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
        await ListService.deleteList(widget.list.id);
        if (!context.mounted) return;
        ToastMessage.showSuccess(
          context,
          message: 'List deleted successfully',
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
          message: 'Failed to delete list: $e',
        );
      }
    }
  }

  ListItemsResponse _filterItemsBySearch(
    ListItemsResponse listItems,
    String query,
  ) {
    final queryLower = query.toLowerCase();
    final filteredItems = listItems.items.where((item) {
      return item.title.toLowerCase().contains(queryLower) ||
          item.category.toLowerCase().contains(queryLower) ||
          (item.link.toLowerCase().contains(queryLower));
    }).toList();

    return ListItemsResponse(
      listId: listItems.listId,
      listName: listItems.listName,
      category: listItems.category,
      productsCount: filteredItems.length,
      items: filteredItems,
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

class _ListItemsContent extends StatelessWidget {
  const _ListItemsContent({
    required this.listItems,
    required this.isGridView,
    required this.collectionId,
    required this.listId,
    required this.onProductTap,
    required this.onMoreTap,
    this.searchQuery = '',
  });
  final ListItemsResponse listItems;
  final bool isGridView;
  final String collectionId;
  final String listId;
  final String searchQuery;
  final ValueChanged<CollectionItem> onProductTap;
  final ValueChanged<CollectionItem> onMoreTap;

  @override
  Widget build(BuildContext context) {
    debugPrint(
      '🎨 [LIST_ITEMS_CONTENT] Building with ${listItems.items.length} items',
    );
    debugPrint('   isGridView: $isGridView');
    debugPrint('   category: ${listItems.category}');
    debugPrint('   count: ${listItems.productsCount}');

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
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _SectionTitleRow(
                        category: listItems.category,
                        count: listItems.productsCount,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              if (isGridView)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: _ProductGrid(
                    items: listItems.items,
                    onProductTap: onProductTap,
                    onMoreTap: onMoreTap,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  sliver: _ProductList(
                    items: listItems.items,
                    onProductTap: onProductTap,
                    onMoreTap: onMoreTap,
                  ),
                ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 120),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitleRow extends StatelessWidget {
  const _SectionTitleRow({
    required this.category,
    required this.count,
  });
  final String category;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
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
          '$count products',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 20 / 14,
            color: Color.fromRGBO(18, 18, 18, 0.8),
          ),
        ),
      ],
    );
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
    debugPrint('📦 [PRODUCT_GRID] Building grid with ${items.length} items');
    if (items.isEmpty) {
      debugPrint('⚠️ [PRODUCT_GRID] Items list is EMPTY!');
    } else {
      debugPrint('✅ [PRODUCT_GRID] First item: ${items.first.title}');
    }

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 165.5 / 246,
        crossAxisSpacing: 12,
        mainAxisSpacing: 20,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = items[index];
          debugPrint('🎴 [PRODUCT_GRID] Building card $index: ${item.title}');
          return _ProductCard(
            item: item,
            onTap: () => onProductTap(item),
            onMoreTap: () => onMoreTap(item),
          );
        },
        childCount: items.length,
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList({
    required this.items,
    required this.onProductTap,
    required this.onMoreTap,
  });
  final List<CollectionItem> items;
  final ValueChanged<CollectionItem> onProductTap;
  final ValueChanged<CollectionItem> onMoreTap;

  @override
  Widget build(BuildContext context) {
    debugPrint('📋 [PRODUCT_LIST] Building list with ${items.length} items');
    if (items.isEmpty) {
      debugPrint('⚠️ [PRODUCT_LIST] Items list is EMPTY!');
    } else {
      debugPrint('✅ [PRODUCT_LIST] First item: ${items.first.title}');
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = items[index];
          debugPrint('📄 [PRODUCT_LIST] Building row $index: ${item.title}');
          return Column(
            children: [
              _ProductListItemRow(
                item: item,
                onTap: () => onProductTap(item),
                onMoreTap: () => onMoreTap(item),
              ),
              if (index < items.length - 1)
                const SizedBox(
                  width: 343,
                  height: 1,
                  child: ColoredBox(
                    color: Color.fromRGBO(18, 18, 18, 0.1),
                  ),
                ),
            ],
          );
        },
        childCount: items.length,
      ),
    );
  }
}

class _ProductListItemRow extends StatelessWidget {
  const _ProductListItemRow({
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
      child: Container(
        width: 343,
        height: 88,
        padding: const EdgeInsets.symmetric(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image thumbnail
            _buildImageThumbnail(),
            const SizedBox(width: 12),
            // Text content
            Expanded(
              child: _buildTextContent(),
            ),
            // More button
            GestureDetector(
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
          ],
        ),
      ),
    );
  }

  Widget _buildImageThumbnail() {
    return Container(
      width: 120,
      height: 88,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.03),
            offset: Offset(0, 5),
            blurRadius: 15,
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: item.imageUrl,
              width: 120,
              height: 88,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 120,
                height: 88,
                color: const Color(0xFFF3F3F3),
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFF7D54E3)),
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                width: 120,
                height: 88,
                color: const Color(0xFFF3F3F3),
                child: const Icon(
                  Icons.image_not_supported,
                  color: Color(0xFF999999),
                  size: 24,
                ),
              ),
            ),
          ),
          if (item.price != null)
            Positioned(
              left: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '\$${item.price!.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 16 / 12,
                    color: Color(0xFF121212),
                  ),
                ),
              ),
            ),
          if (item.hasNote)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(125, 84, 227, 0.08),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Center(
                  child: Icon(
                    Icons.edit_note,
                    size: 14,
                    color: Color(0xFF7D54E3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Title
        Text(
          item.title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 24 / 16,
            color: Color(0xFF121212),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        // Link
        Builder(
          builder: (context) => GestureDetector(
            onTap: () async {
              if (item.link.isNotEmpty) {
                try {
                  final uri = Uri.parse(item.link);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } else {
                    if (!context.mounted) return;
                    ToastMessage.showError(
                      context,
                      message: 'Could not open link',
                    );
                  }
                } on Exception catch (e) {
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
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 16 / 12,
                color: Color(0xFF1675FA),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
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
        width: 165.5,
        height: 246,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                SizedBox(
                  width: 165.5,
                  height: 196,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: item.imageUrl,
                      width: 165.5,
                      height: 196,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 165.5,
                        height: 196,
                        color: const Color(0xFFF3F3F3),
                        child: const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF7D54E3),
                              ),
                            ),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 165.5,
                        height: 196,
                        color: const Color(0xFFF3F3F3),
                        child: const Icon(
                          Icons.image_not_supported,
                          size: 32,
                          color: Color(0xFF999999),
                        ),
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
                    } on Exception catch (e) {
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
    required this.isGridView,
    required this.onBack,
    required this.onToggleView,
    required this.onAdd,
    required this.onShare,
    required this.onMore,
  });
  final String title;
  final bool isGridView;
  final VoidCallback onBack;
  final VoidCallback onToggleView;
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
          GestureDetector(
            onTap: onToggleView,
            child: SizedBox(
              width: 20,
              height: 20,
              child: Icon(
                isGridView ? Icons.view_list : Icons.grid_view_outlined,
                size: 20,
                color: const Color(0xFF121212),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onAdd,
            child: const SizedBox(
              width: 20,
              height: 20,
              child: Icon(
                Icons.add_circle_outline,
                size: 20,
                color: Color(0xFF121212),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onShare,
            child: const SizedBox(
              width: 20,
              height: 20,
              child: Icon(
                Icons.ios_share,
                size: 20,
                color: Color(0xFF121212),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onMore,
            child: const SizedBox(
              width: 20,
              height: 20,
              child: Icon(
                Icons.more_vert,
                size: 20,
                color: Color(0xFF121212),
              ),
            ),
          ),
        ],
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
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      itemBuilder: (context, index) {
        return const ListItemSkeleton();
      },
    );
  }
}

class _EmptyStateView extends StatelessWidget {
  const _EmptyStateView({
    required this.onAdd,
    required this.listId,
    required this.collectionId,
    this.itemsCount = 0,
  });
  final VoidCallback onAdd;
  final String listId;
  final String collectionId;
  final int itemsCount;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height - 200,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(125, 84, 227, 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    size: 40,
                    color: Color(0xFF7D54E3),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'No items yet',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF121212),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  itemsCount > 0
                      ? "API shows $itemsCount items but they couldn't be loaded. Try pull to refresh."
                      : 'Start by adding your first product to this list',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Color(0x80121212),
                  ),
                  textAlign: TextAlign.center,
                ),
                if (itemsCount > 0) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'This might be a parsing issue. Check console logs or run in debug mode.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0x80121212),
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: onAdd,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7D54E3),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Add Product'),
                ),
                const SizedBox(height: 16),
                Text(
                  'List ID: ${listId.substring(0, listId.length > 20 ? 20 : listId.length)}...',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    color: Color(0x80121212),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height - 200,
        child: Center(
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
                  'Failed to load items',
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

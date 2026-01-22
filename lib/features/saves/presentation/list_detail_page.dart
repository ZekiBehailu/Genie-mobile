/// List Detail Page
///
/// Shows individual list items with:
/// - List header with title and item count
/// - List of items from API
/// - Add item functionality
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/collections/providers/collection_items_provider.dart';
import 'package:genie_mobile/features/collections/services/collection_items_service.dart';
import 'package:genie_mobile/features/collections/services/collection_service.dart';
import 'package:genie_mobile/features/products/widgets/add_product_modal.dart';
import 'package:genie_mobile/features/lists/services/list_service.dart';
import 'package:genie_mobile/features/lists/widgets/edit_list_modal.dart';
import 'package:genie_mobile/features/saves/presentation/share_bottom_sheet.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/ui/widgets/empty_state.dart';
import 'package:genie_mobile/ui/widgets/skeleton_loader.dart';
import 'package:genie_mobile/ui/widgets/toast_message.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';

class ListDetailPage extends ConsumerWidget {
  const ListDetailPage({
    super.key,
    required this.list,
    this.collectionId,
  });
  final SavedListCard list;
  final String? collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Always try to fetch list items - collectionId is optional
    final effectiveCollectionId = collectionId ?? '';

    // Always fetch list items - API can work with just listId
    final providerKey = '${list.id}|$effectiveCollectionId';
    final listItemsAsync = ref.watch(listItemsProvider(providerKey));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: _buildAppBar(context, ref, effectiveCollectionId),
      body: _buildBodyWithData(context, ref, collectionId, listItemsAsync),
      floatingActionButton:
          _buildFloatingActionButton(context, ref, effectiveCollectionId),
    );
  }

  PreferredSizeWidget _buildAppBar(
      BuildContext context, WidgetRef ref, String effectiveCollectionId) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios,
          color: Color(0xFF121212),
        ),
        onPressed: () => Navigator.of(context).pop(), // ignore: discarded_futures
      ),
      title: Text(
        list.title,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF121212),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.share,
            color: Color(0xFF121212),
          ),
          onPressed: () async {
            try {
              final shareLink = await ListService.getShareLink(list.id);
              if (context.mounted) {
                await showShareBottomSheet(
                  context,
                  shareLink: shareLink,
                  title: list.title,
                );
              }
            } catch (e) {
              if (context.mounted) {
                ToastMessage.showError(
                  context,
                  message: 'Failed to get share link: ${e}',
                );
              }
            }
          },
        ),
        IconButton(
          icon: const Icon(
            Icons.more_vert,
            color: Color(0xFF121212),
          ),
          onPressed: () {
            _showListOptions(context, ref, effectiveCollectionId);
          },
        ),
      ],
    );
  }

  Widget _buildBodyWithData(
    BuildContext context,
    WidgetRef ref,
    String? collectionId,
    AsyncValue<ListItemsResponse> listItemsAsync,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // List info
          _buildListInfo(),

          const SizedBox(height: 24),

          // Items list
          Expanded(
            child: listItemsAsync.when(
              data: (listItems) {
                if (listItems.items.isEmpty) {
                  return EmptyState.emptyLists();
                }
                return _buildItemsListFromData(
                    context, ref, collectionId ?? '', listItems.items);
              },
              loading: () => ListView.builder(
                itemCount: 6,
                itemBuilder: (context, index) => const ListItemSkeleton(),
              ),
              error: (error, stack) => Center(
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
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Text(
                        error.toString().replaceAll('HttpException: ', ''),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          color: Color(0x80121212),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        final effectiveCollectionId = collectionId ?? '';
                        final key = '${list.id}|$effectiveCollectionId';
                        ref.read(listItemsProvider(key).notifier).refresh();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7D54E3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyPlaceholder(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // List info
          _buildListInfo(),

          const SizedBox(height: 24),

          // Items list - placeholder
          Expanded(
            child: _buildItemsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildListInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // List preview image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFEBE8F7),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: list.previewImages.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: list.previewImages.first,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => ColoredBox(
                        color: const Color(0xFFF3F3F3),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF7D54E3)),
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => ColoredBox(
                        color: const Color(0xFFF3F3F3),
                        child: const Icon(
                          Icons.list_alt,
                          color: Color(0xFF7D54E3),
                          size: 24,
                        ),
                      ),
                    )
                  : ColoredBox(
                      color: const Color(0xFFF3F3F3),
                      child: const Icon(
                        Icons.list_alt,
                        color: Color(0xFF7D54E3),
                        size: 24,
                      ),
                    ),
            ),
          ),

          const SizedBox(width: 16),

          // List details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  list.title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF121212),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${list.itemsCount} items',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: Color(0x80121212),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    // Placeholder for when collectionId is not available
    if (list.itemsCount == 0) {
      return _buildEmptyState();
    }

    return ListView.builder(
      itemCount: list.itemsCount,
      itemBuilder: (context, index) {
        return _buildItemCardPlaceholder('Item ${index + 1}', index);
      },
    );
  }

  Widget _buildItemsListFromData(
    BuildContext context,
    WidgetRef ref,
    String? collectionId,
    List<CollectionItem> items,
  ) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildItemCardFromData(
            context, ref, collectionId, items[index], index);
      },
    );
  }

  Widget _buildItemCardPlaceholder(String title, int index) {
    return _buildItemCardBase(
      title: title,
      index: index,
      onTap: () {
        // Placeholder items don't have IDs, so navigation is not available
      },
    );
  }

  Widget _buildItemCardFromData(
    BuildContext context,
    WidgetRef ref,
    String? collectionId,
    CollectionItem item,
    int index,
  ) {
    return _buildItemCardBase(
      title: item.title,
      index: index,
      onTap: () async {
        final result = await NavigationService.navigateTo(
          AppRoutes.productDetail,
          arguments: {
            'productId': item.id,
            'collectionId': collectionId ?? '',
            'listId': list.id,
          },
        );
        // If product was deleted or edited, refresh the list
        if (result == true && context.mounted && collectionId != null) {
          final key = '${list.id}|$collectionId';
          ref.read(listItemsProvider(key).notifier).refresh();
        }
      },
    );
  }

  Widget _buildItemCardBase({
    required String title,
    required int index,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Item number
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFF7D54E3).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7D54E3),
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Item title
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF121212),
              ),
            ),
          ),

          // More options
          IconButton(
            icon: const Icon(
              Icons.more_vert,
              color: Color(0x80121212),
            ),
            onPressed: onTap,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF7D54E3).withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: const Icon(
              Icons.add_circle_outline,
              color: Color(0xFF7D54E3),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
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
          const Text(
            'Start by adding your first item to this list',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x80121212),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton(
      BuildContext context, WidgetRef ref, String? collectionId) {
    return FloatingActionButton(
      onPressed: () async {
        if (collectionId == null || collectionId.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Collection ID is required to add items'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        // Find first list or use current list
        final listId = list.id;
        final result = await showAddProductModal(
          context,
          collectionId: collectionId,
          listId: listId,
        );
        if (result != null && context.mounted) {
          // Refresh the list items
          final key = '${list.id}|${collectionId ?? ''}';
          ref.read(listItemsProvider(key).notifier).refresh();
        }
      },
      backgroundColor: const Color(0xFF7D54E3),
      child: const Icon(
        Icons.add,
        color: Colors.white,
      ),
    );
  }

  void _showListOptions(
      BuildContext context, WidgetRef ref, String effectiveCollectionId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Options
            _buildOptionItem(
              icon: Icons.edit,
              title: 'Edit List',
              onTap: () async {
                Navigator.pop(context);
                await showEditListModal(
                  context,
                  listId: list.id,
                  currentName: list.title,
                  onSaved: () {
                    // Refresh the list items if we have collectionId
                    if (effectiveCollectionId.isNotEmpty) {
                      final key = '${list.id}|$effectiveCollectionId';
                      ref.read(listItemsProvider(key).notifier).refresh();
                    }
                    // Also refresh parent collections
                    ref.invalidate(mySavesControllerProvider);
                    if (context.mounted) {
                      ToastMessage.showSuccess(
                        context,
                        message: 'List updated successfully',
                      );
                    }
                  },
                );
              },
            ),
            _buildOptionItem(
              icon: Icons.share,
              title: 'Share List',
              onTap: () async {
                Navigator.pop(context);
                try {
                  final shareLink = await ListService.getShareLink(list.id);
                  if (context.mounted) {
                    await showShareBottomSheet(
                      context,
                      shareLink: shareLink,
                      title: list.title,
                    );
                  }
                } on HttpException catch (e) {
                  if (context.mounted) {
                    ToastMessage.showError(
                      context,
                      message: e.message,
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ToastMessage.showError(
                      context,
                      message: 'Failed to get share link: ${e}',
                    );
                  }
                }
              },
            ),
            _buildOptionItem(
              icon: Icons.delete_outline,
              title: 'Delete List',
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context);
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: const Color(0xFF121212),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Color(0xFF121212),
        ),
      ),
      onTap: onTap,
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Delete List',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF121212),
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${list.title}"? This action cannot be undone.',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: Color(0xFF121212),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(), // ignore: discarded_futures
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Inter',
                color: Color(0xFF7D54E3),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop(); // ignore: unawaited_futures
              try {
                await ListService.deleteList(list.id);
                if (context.mounted) {
                  ToastMessage.showSuccess(
                    context,
                    message: 'List deleted successfully',
                  );
                  Navigator.of(context).pop(); // ignore: unawaited_futures - Go back to previous screen
                }
              } on HttpException catch (e) {
                if (context.mounted) {
                  ToastMessage.showError(
                    context,
                    message: e.message,
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ToastMessage.showError(
                    context,
                    message: 'Failed to delete list: ${e}',
                  );
                }
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                fontFamily: 'Inter',
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

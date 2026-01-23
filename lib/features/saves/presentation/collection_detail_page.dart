/// Collection Detail Page
///
/// Shows all lists within a specific collection with:
/// - Collection header with title and count
/// - Grid of all lists in the collection
/// - Search and filter options (placeholder)
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/features/collections/screens/collection_items_list_screen.dart';
import 'package:genie_mobile/features/lists/widgets/create_list_modal.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/collection_action_sheet.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';
import 'package:genie_mobile/features/saves/presentation/widgets/collage_card.dart';
import 'package:genie_mobile/features/saves/presentation/widgets/large_card.dart';
import 'package:genie_mobile/ui/widgets/toast_message.dart';

class CollectionDetailPage extends ConsumerStatefulWidget {
  const CollectionDetailPage({
    required this.collection, super.key,
  });
  final CollectionSection collection;

  @override
  ConsumerState<CollectionDetailPage> createState() =>
      _CollectionDetailPageState();
}

class _CollectionDetailPageState extends ConsumerState<CollectionDetailPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;
  String?
      _selectedFilter; // null = all, 'collage' = collage only, 'large' = large only

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  List<SavedListCard> _getFilteredLists() {
    var lists = widget.collection.lists;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      final queryLower = _searchQuery.toLowerCase();
      lists = lists.where((list) {
        return list.title.toLowerCase().contains(queryLower);
      }).toList();
    }

    // Apply type filter
    if (_selectedFilter == 'collage') {
      lists = lists.where((list) => list.isCollage).toList();
    } else if (_selectedFilter == 'large') {
      lists = lists.where((list) => !list.isCollage).toList();
    }

    return lists;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: _buildAppBar(context),
      body: _buildBody(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    if (_isSearching) {
      return AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Color(0xFF121212),
          ),
          onPressed: () {
            setState(() {
              _isSearching = false;
              _searchController.clear();
              _searchQuery = '';
            });
          },
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            color: Color(0xFF121212),
          ),
          decoration: const InputDecoration(
            hintText: 'Search lists...',
            hintStyle: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              color: Color(0x80121212),
            ),
            border: InputBorder.none,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.clear,
              color: Color(0xFF121212),
            ),
            onPressed: _searchController.clear,
          ),
        ],
      );
    }

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios,
          color: Color(0xFF121212),
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        widget.collection.title,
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
            Icons.search,
            color: Color(0xFF121212),
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            setState(() {
              _isSearching = true;
            });
          },
        ),
        IconButton(
          icon: const Icon(
            Icons.filter_list,
            color: Color(0xFF121212),
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            unawaited(showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: _buildFilterBottomSheet,
            ),);
          },
        ),
        IconButton(
          icon: const Icon(
            Icons.more_vert,
            color: Color(0xFF121212),
          ),
          onPressed: () {
            HapticFeedback.lightImpact();
            unawaited(showCollectionActionSheet(
              context,
              onEdit: () async {
                // TODO: Implement edit collection
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Edit collection feature coming soon'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              onDelete: () => _handleDeleteCollection(context),
            ),);
          },
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Collection info
          _buildCollectionInfo(),

          const SizedBox(height: 24),

          // Lists grid
          Expanded(
            child: widget.collection.lists.isEmpty
                ? _buildEmptyState(context)
                : _buildListsGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Collection icon
          const SizedBox(
            width: 48,
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.fromRGBO(125, 84, 227, 0.1),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: const Icon(
                Icons.folder_outlined,
                color: Color(0xFF7D54E3),
                size: 24,
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Collection details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.collection.title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF121212),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.collection.listsCount} lists',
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

  Widget _buildListsGrid() {
    final filteredLists = _getFilteredLists();

    if (filteredLists.isEmpty) {
      if (_searchQuery.isNotEmpty || _selectedFilter != null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.search_off,
                size: 64,
                color: Color(0x80121212),
              ),
              const SizedBox(height: 16),
              const Text(
                'No lists found',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF121212),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _searchQuery.isNotEmpty
                    ? 'Try a different search term'
                    : 'Try a different filter',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: Color(0x80121212),
                ),
              ),
            ],
          ),
        );
      }
      return const SizedBox.shrink();
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 220 / 192,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: filteredLists.length,
      itemBuilder: (context, index) {
        final list = filteredLists[index];

        return GestureDetector(
          onTap: () => _navigateToListDetail(context, list),
          child:
              list.isCollage ? CollageCard(list: list) : LargeCard(list: list),
        );
      },
    );
  }

  Widget _buildFilterBottomSheet(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filter Lists',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF121212),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildFilterOption(
            context,
            title: 'All Lists',
            isSelected: _selectedFilter == null,
            onTap: () {
              setState(() {
                _selectedFilter = null;
              });
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 12),
          _buildFilterOption(
            context,
            title: 'Collage Lists',
            isSelected: _selectedFilter == 'collage',
            onTap: () {
              setState(() {
                _selectedFilter = 'collage';
              });
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 12),
          _buildFilterOption(
            context,
            title: 'Large Lists',
            isSelected: _selectedFilter == 'large',
            onTap: () {
              setState(() {
                _selectedFilter = 'large';
              });
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 24),
          if (_selectedFilter != null)
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  setState(() {
                    _selectedFilter = null;
                  });
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Clear Filter',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF7D54E3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterOption(
    BuildContext context, {
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF7D54E3).withValues(alpha:0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? const Color(0xFF7D54E3) : const Color(0xFFE0E0E0),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: const Color(0xFF121212),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF7D54E3),
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 80,
            height: 80,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.fromRGBO(125, 84, 227, 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.list_alt_outlined,
                color: Color(0xFF7D54E3),
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No lists yet',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF121212),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start by adding your first list to this collection',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x80121212),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              HapticFeedback.mediumImpact();
              final result = await showCreateListModal(
                context,
                collectionId: widget.collection.id,
              );
              if ((result ?? false) && mounted) {
                // Refresh collections
                ref.invalidate(mySavesControllerProvider);
                // Optionally refresh this page
                setState(() {});
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7D54E3),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Add List'),
          ),
        ],
      ),
    );
  }

  void _navigateToListDetail(BuildContext context, SavedListCard list) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CollectionItemsListScreen(
          list: list,
          collectionId: widget.collection.id,
        ),
      ),
    );
  }

  Future<void> _handleDeleteCollection(BuildContext context) async {
    try {
      final repository = ref.read(savesRepositoryProvider);
      await repository.deleteCollection(widget.collection.id);

      if (!mounted) return;

      // Refresh collections
      ref.invalidate(mySavesControllerProvider);

      // Navigate back
      if (!context.mounted) return;
      Navigator.of(context).pop();

      // Show success message
      if (!context.mounted) return;
      ToastMessage.showSuccess(
        context,
        message: 'Collection deleted successfully',
      );
    } catch (e) {
      if (!mounted) return;

      ToastMessage.showError(
        context,
        message: e is HttpException
            ? e.message
            : 'Failed to delete collection: $e',
      );
      rethrow; // Re-throw so action sheet can handle it
    }
  }
}

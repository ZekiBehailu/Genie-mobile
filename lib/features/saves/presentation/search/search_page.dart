/// Search Collections Page
///
/// Implements the exact Figma design with:
/// - Search input with debounced search
/// - Create collection button
/// - List of search results
/// - Empty state and loading states
/// - Bottom navigation integration
library;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/src/providers/future_provider.dart';

import 'package:genie_mobile/features/saves/data/saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/ui/widgets/bottom_nav_bar.dart';
import 'package:genie_mobile/features/saves/presentation/search/widgets/search_appbar.dart';
import 'package:genie_mobile/features/saves/presentation/search/widgets/create_collection_button.dart';
import 'package:genie_mobile/features/saves/presentation/search/widgets/collection_result_tile.dart';

/// Provider for search query state
final searchQueryProvider =
    NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

/// Provider for search results
final FutureProviderFamily<List<CollectionSummary>, String>
    searchControllerProvider =
    FutureProvider.family<List<CollectionSummary>, String>((ref, query) async {
  if (query.trim().isEmpty) {
    return [];
  }

  final repository = ref.read(savesRepositoryProvider);
  return repository.searchCollections(query);
});

class SearchCollectionsPage extends ConsumerStatefulWidget {
  const SearchCollectionsPage({super.key});

  @override
  ConsumerState<SearchCollectionsPage> createState() =>
      _SearchCollectionsPageState();
}

class _SearchCollectionsPageState extends ConsumerState<SearchCollectionsPage>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      ref.read(searchQueryProvider.notifier).setQuery(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    final searchQuery = ref.watch(searchQueryProvider);
    final searchResultsAsync = ref.watch(searchControllerProvider(searchQuery));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      body: SafeArea(
        child: Column(
          children: [
            // Search app bar
            SearchAppBar(
              controller: _searchController,
              onCancel: () => Navigator.of(context).pop(), // ignore: discarded_futures
            ),

            // Main content
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(searchControllerProvider(searchQuery));
                },
                color: const Color(0xFF7D54E3),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // Create collection button
                      CreateCollectionButton(
                        onTap: () => _handleCreateCollection(context),
                      ),

                      const SizedBox(height: 12),

                      // Search results
                      Expanded(
                        child: searchResultsAsync.when(
                          data: (results) =>
                              _buildResultsList(results, searchQuery),
                          loading: _buildLoadingState,
                          error: (error, stack) => _buildErrorState(error),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(activeIndex: 0),
    );
  }

  Widget _buildResultsList(List<CollectionSummary> results, String query) {
    if (query.trim().isEmpty) {
      return _buildEmptySearchState();
    }

    if (results.isEmpty) {
      return _buildNoResultsState(query);
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final item = results[index];
        return CollectionResultTile(
          item: item,
          onTap: () => _navigateToCollection(item),
        );
      },
    );
  }

  Widget _buildEmptySearchState() {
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
              Icons.search,
              color: Color(0xFF7D54E3),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Search collections',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF121212),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Type to find your collections',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x80121212),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(String query) {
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
              Icons.search_off,
              color: Color(0xFF7D54E3),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No collections found',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF121212),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No collections match "$query"',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x80121212),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () =>
                _handleCreateCollection(context, suggestedTitle: query),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7D54E3),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text('Create "$query"'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          width: 343,
          height: 48,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF7D54E3),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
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
            'Search failed',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF121212),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x80121212),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final currentQuery = ref.read(searchQueryProvider);
              ref.invalidate(searchControllerProvider(currentQuery));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7D54E3),
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCreateCollection(
    BuildContext context, {
    String? suggestedTitle,
  }) async {
    var title = suggestedTitle;

    if (title == null || title.trim().isEmpty) {
      // Show dialog to enter collection title
      title = await _showCreateCollectionDialog(context);
      if (title == null || title.trim().isEmpty) return;
    }

    try {
      // Show loading
      if (!context.mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF7D54E3),
          ),
        ),
      );

      // Create collection
      final repository = ref.read(savesRepositoryProvider);
      final newCollection =
          await repository.createCollection(title, privacy: 'Private');

      // Hide loading
      if (!context.mounted) return;
      Navigator.of(context).pop();

      // Show success message
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Collection created'),
          backgroundColor: Color(0xFF7D54E3),
        ),
      );

      // Navigate to the new collection
      _navigateToCollection(newCollection);
    } catch (e) {
      // Hide loading
      if (!context.mounted) return;
      Navigator.of(context).pop();

      // Show error message
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to create collection: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<String?> _showCreateCollectionDialog(BuildContext context) async {
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Create Collection',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF121212),
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Collection name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final title = controller.text.trim();
              if (title.isNotEmpty) {
                Navigator.of(context).pop(title);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7D54E3),
              foregroundColor: Colors.white,
            ),
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _navigateToCollection(CollectionSummary collection) {
    // Convert CollectionSummary to CollectionSection for navigation
    final collectionSection = CollectionSection(
      id: collection.id,
      title: collection.title,
      listsCount: collection.listsCount,
      createdAt: collection.createdAt,
      updatedAt: collection.updatedAt,
      lists: [], // Empty for now, will be loaded in detail page
    );

    NavigationService.navigateTo(
      AppRoutes.collection,
      arguments: {'collection': collectionSection},
    );
  }
}

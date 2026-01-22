/// My Saves Page - Main screen for viewing collections and saved lists
///
/// This page implements the exact Figma design with:
/// - Blurred purple ellipse header
/// - App bar with Genie logo, title, and action icons
/// - Collection sections with horizontal scrolling cards
/// - Bottom navigation integration
library;

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/features/collections/screens/collection_items_list_screen.dart';
import 'package:genie_mobile/features/saves/application/sort_provider.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/collection_list_page.dart';
import 'package:genie_mobile/features/saves/presentation/create_collection_popup/create_collection_bottom_sheet.dart';
import 'package:genie_mobile/features/saves/presentation/widgets/collection_row.dart';
import 'package:genie_mobile/features/saves/presentation/widgets/sort_sheet.dart';
import 'package:genie_mobile/ui/widgets/bottom_nav_bar.dart';

/// Provider for the My Saves view model
final mySavesControllerProvider =
    FutureProvider<List<CollectionSection>>((ref) async {
  final repository = ref.read(savesRepositoryProvider);
  return repository.fetchHomeCollections();
});

class MySavesPage extends ConsumerStatefulWidget {
  const MySavesPage({super.key});

  @override
  ConsumerState<MySavesPage> createState() => _MySavesPageState();
}

class _MySavesPageState extends ConsumerState<MySavesPage> {
  @override
  Widget build(BuildContext context) {
    final collectionsAsync = ref.watch(mySavesControllerProvider);
    final sortedCollections = ref.watch(sortedCollectionsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC), // rgba(248, 247, 252, 0.6)
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar with blurred background
            _buildAppBar(),

            // Main content
            Expanded(
              child: collectionsAsync.when(
                data: (collections) => _buildContent(sortedCollections),
                loading: _buildLoadingState,
                error: (error, stack) => _buildErrorState(error),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(activeIndex: 0),
    );
  }

  Widget _buildAppBar() {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0x1A121212), // rgba(18, 18, 18, 0.1)
            width: 0.5,
          ),
        ),
      ),
      child: Stack(
        children: [
          // Blurred purple ellipse background
          Positioned(
            top: -37,
            left: 0,
            right: 0,
            child: Container(
              height: 81,
              decoration: BoxDecoration(
                color: const Color(0xFF7D54E3),
                borderRadius: BorderRadius.circular(375 / 2),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF7D54E3).withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(375 / 2),
                  ),
                ),
              ),
            ),
          ),

          // App bar content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Genie logo
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7D54E3),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Center(
                    child: Text(
                      'G',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Title
                const Expanded(
                  child: Text(
                    'My Saves',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 24 / 16, // line-height: 24px
                      color: Color(0xFF121212),
                    ),
                  ),
                ),

                // Action icons
                Row(
                  children: [
                    _buildActionIcon(Icons.search, _handleSearch),
                    const SizedBox(width: 12),
                    _buildActionIcon(Icons.swap_vert, _handleSort),
                    const SizedBox(width: 12),
                    _buildActionIcon(
                      Icons.add_circle_outline,
                      _handleAdd,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          border: Border.all(
            color: const Color(0xFF121212),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(
          icon,
          size: 16,
          color: const Color(0xFF121212),
        ),
      ),
    );
  }

  Widget _buildContent(List<CollectionSection> collections) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(mySavesControllerProvider);
      },
      color: const Color(0xFF7D54E3),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        itemCount: collections.length,
        itemBuilder: (context, index) {
          final collection = collections[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: CollectionRow(
              collection: collection,
              onSeeAll: () => _navigateToCollectionDetail(collection),
              onCardTap: (list) => _navigateToListDetail(list, collection.id),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: Color(0xFF7D54E3),
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    var errorMessage = 'Failed to load collections';
    if (error is HttpException) {
      errorMessage = error.message;
    } else {
      final errorStr = error.toString();
      if (errorStr.contains('HttpException:')) {
        errorMessage = errorStr.replaceAll('HttpException: ', '');
      } else if (errorStr.contains('SocketException') ||
          errorStr.contains('network')) {
        errorMessage = 'No internet connection. Please check your network.';
      } else {
        errorMessage = errorStr;
      }
    }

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
            'Failed to load collections',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF121212),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              errorMessage,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: Color(0x80121212),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              ref.invalidate(mySavesControllerProvider);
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

  void _handleSearch() {
    NavigationService.navigateTo(AppRoutes.savesSearch);
  }

  Future<void> _handleSort() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color.fromRGBO(0, 0, 0, 0.4),
      builder: (_) => const SortSheet(),
    );
  }

  Future<void> _handleAdd() async {
    await showCreateCollectionBottomSheet(context);
    // Refresh the collections list after creating a new collection
    if (mounted) {
      ref.invalidate(mySavesControllerProvider);
    }
  }

  void _navigateToCollectionDetail(CollectionSection collection) {
    // Navigate to CollectionListPage (shows lists in collection)
    // This matches the Figma design flow
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CollectionListPage(collection: collection),
      ),
    );
  }

  void _navigateToListDetail(SavedListCard list, String collectionId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CollectionItemsListScreen(
          list: list,
          collectionId: collectionId,
        ),
      ),
    );
  }
}

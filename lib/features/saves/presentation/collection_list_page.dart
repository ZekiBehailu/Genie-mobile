/// Collection List Page
///
/// Displays lists within a collection in a 2-column grid layout or list layout.
/// This screen opens when clicking "See all" on a collection in My Saves.
///
/// Implements the exact Figma design with:
/// - Custom header with back arrow, title, and 4 action icons
/// - Toggle between Grid view (default) and List view
/// - 2-column grid layout with proper spacing
/// - Vertical list layout with horizontal rows
/// - List cards with image, chip overlay, title, and item count
/// - Bottom navigation bar
/// - Background: rgba(248,247,252,0.6)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../domain/models/collection.dart';
import '../../../ui/widgets/bottom_nav_bar.dart';
import 'create_collection_popup/create_collection_bottom_sheet.dart';
import 'share_bottom_sheet.dart';
import 'collection_action_sheet.dart';
import '../../collections/screens/collection_items_list_screen.dart';
import '../../collections/services/collection_share_service.dart';
import '../../lists/widgets/create_list_modal.dart';
import '../../../ui/widgets/toast_message.dart';
import '../data/saves_repository.dart';
import 'my_saves_page.dart';
import '../../../../core/navigation_service.dart';

class CollectionListPage extends ConsumerStatefulWidget {
  final CollectionSection collection;

  const CollectionListPage({
    super.key,
    required this.collection,
  });

  @override
  ConsumerState<CollectionListPage> createState() => _CollectionListPageState();
}

class _CollectionListPageState extends ConsumerState<CollectionListPage> {
  bool _isGridView = true; // Default to grid view
  late CollectionSection _collection;

  @override
  void initState() {
    super.initState();
    _collection = widget.collection;
    print('📋 [COLLECTION_LIST_PAGE] Initialized with ${_collection.lists.length} lists');
    
    // Refresh collection data immediately to get latest
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshCollection();
    });
  }

  @override
  void didUpdateWidget(CollectionListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If collection ID changed, refresh
    if (oldWidget.collection.id != widget.collection.id) {
      _refreshCollection();
    } else if (oldWidget.collection.lists.length != widget.collection.lists.length) {
      // If lists count changed, update
      setState(() {
        _collection = widget.collection;
      });
    }
  }

  Future<void> _refreshCollection() async {
    try {
      print('🔄 [COLLECTION_LIST_PAGE] Refreshing collection ${widget.collection.id}...');
      final repository = ref.read(savesRepositoryProvider);
      final updated = await repository.fetchCollectionById(widget.collection.id);
      
      print('✅ [COLLECTION_LIST_PAGE] Refresh complete: ${updated.lists.length} lists');
      for (final list in updated.lists) {
        print('   📋 ${list.title} (ID: ${list.id})');
      }
      
      if (mounted) {
        final hadLists = _collection.lists.length > 0;
        final hasLists = updated.lists.length > 0;
        
        setState(() {
          _collection = updated;
        });
        
        if (!hadLists && hasLists) {
          print('✅ [COLLECTION_LIST_PAGE] Lists appeared! UI should update now.');
        }
      }
    } catch (e) {
      print('❌ [COLLECTION_LIST_PAGE] Error refreshing: $e');
      print('   Stack trace: ${StackTrace.current}');
      // Keep current collection on error
    }
  }

  @override
  Widget build(BuildContext context) {
    // Always sync with widget.collection if it's different
    // This ensures we show the latest data when navigating with updated collection
    if (widget.collection.lists.length != _collection.lists.length ||
        widget.collection.id != _collection.id ||
        widget.collection.title != _collection.title) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          print('🔄 [COLLECTION_LIST_PAGE] Syncing with widget.collection: ${widget.collection.lists.length} lists');
          setState(() {
            _collection = widget.collection;
          });
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC).withOpacity(0.6),
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header Bar
            _buildHeaderBar(context),

            // Content (Grid or List) with pull-to-refresh
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  print('🔄 [COLLECTION_LIST_PAGE] Pull-to-refresh triggered');
                  await _refreshCollection();
                },
                child: _isGridView
                    ? _buildGridContent(context)
                    : _buildListContent(context),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(activeIndex: 0),
    );
  }

  /// Custom Header Bar matching Figma design
  Widget _buildHeaderBar(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0x1A121212), // rgba(18, 18, 18, 0.1)
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Back arrow
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
            child: const Icon(
              Icons.chevron_left,
              size: 20,
              color: Color(0xFF121212),
            ),
          ),

          const SizedBox(width: 10),

          // Title
          Expanded(
            child: Text(
              _collection.title,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 24 / 16, // line-height: 24px
                color: Color(0xFF121212),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const SizedBox(width: 12),

          // Action icons
          _buildActionIcon(
            icon: _isGridView ? Icons.view_list : Icons.grid_view_outlined,
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
          const SizedBox(width: 12),
          _buildActionIcon(
            icon: Icons.share_outlined,
            onTap: () async {
              HapticFeedback.lightImpact();
              // Get collection share link
              try {
                final shareLink = await CollectionShareService.getShareLink(
                  widget.collection.id,
                );
                if (mounted) {
                  await showShareBottomSheet(
                    context,
                    shareLink: shareLink,
                    title: widget.collection.title,
                  );
                }
              } catch (e) {
                if (mounted) {
                  ToastMessage.showError(
                    context,
                    message: 'Failed to get share link: ${e.toString()}',
                  );
                }
              }
            },
          ),
          const SizedBox(width: 12),
          _buildActionIcon(
            icon: Icons.add_circle_outline,
            onTap: () async {
              HapticFeedback.lightImpact();
              final result = await showCreateListModal(
                context,
                collectionId: widget.collection.id,
              );
              if (result == true && mounted) {
                print('🔄 [COLLECTION_LIST_PAGE] List created, refreshing...');
                
                // Refresh collections to show new list
                ref.invalidate(mySavesControllerProvider);
                
                // Refresh with retry logic
                final repository = ref.read(savesRepositoryProvider);
                CollectionSection? updatedCollection;
                
                // Retry up to 3 times
                for (int attempt = 1; attempt <= 3; attempt++) {
                  try {
                    print('🔄 [COLLECTION_LIST_PAGE] Refresh attempt $attempt/3...');
                    
                    // Wait progressively longer
                    await Future.delayed(Duration(milliseconds: 600 * attempt));
                    
                    // Fetch collection directly by ID
                    updatedCollection = await repository.fetchCollectionById(widget.collection.id);
                    
                    print('✅ [COLLECTION_LIST_PAGE] Fetched: ${updatedCollection.lists.length} lists');
                    
                    // Log all lists
                    for (final list in updatedCollection.lists) {
                      print('  📋 List: ${list.title} (ID: ${list.id}, Items: ${list.itemsCount})');
                    }
                    
                    // If we have lists or this is the last attempt, break
                    if (updatedCollection.lists.isNotEmpty || attempt == 3) {
                      break;
                    }
                  } catch (e) {
                    print('❌ [COLLECTION_LIST_PAGE] Attempt $attempt failed: $e');
                    if (attempt == 3) {
                      // Last attempt - use current collection
                      updatedCollection = _collection;
                    }
                  }
                }
                
                if (mounted && updatedCollection != null) {
                  setState(() {
                    _collection = updatedCollection!;
                  });
                  print('✅ [COLLECTION_LIST_PAGE] UI updated with ${_collection.lists.length} lists');
                }
              }
            },
          ),
          const SizedBox(width: 12),
          _buildActionIcon(
            icon: Icons.more_vert,
            onTap: () {
              HapticFeedback.lightImpact();
              showCollectionActionSheet(
                context,
                onEdit: () async {
                  final updatedCollection =
                      await showCreateCollectionBottomSheet(
                    context,
                    initialCollection: _collection,
                    initialPrivacy: 'Private',
                  );

                  if (updatedCollection != null) {
                    setState(() {
                      _collection = updatedCollection;
                    });
                  }
                },
                onDelete: () async {
                  await _handleDeleteCollection();
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionIcon({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        icon,
        size: 20,
        color: const Color(0xFF121212),
      ),
    );
  }

  /// Grid Content Section
  Widget _buildGridContent(BuildContext context) {
    print('📊 [COLLECTION_LIST_PAGE] Building grid with ${_collection.lists.length} lists');
    
    if (_collection.lists.isEmpty) {
      return _buildEmptyState(context);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 165.5 / 164, // width / height from Figma
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
        ),
        itemCount: _collection.lists.length,
        itemBuilder: (context, index) {
          final list = _collection.lists[index];
          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _navigateToListDetail(context, list);
            },
            child: CollectionItemCard(
              list: list,
            ),
          );
        },
      ),
    );
  }

  /// List Content Section
  Widget _buildListContent(BuildContext context) {
    print('📊 [COLLECTION_LIST_PAGE] Building list with ${_collection.lists.length} lists');
    
    if (_collection.lists.isEmpty) {
      return _buildEmptyState(context);
    }

    return Container(
      color: Colors.white,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        itemCount: _collection.lists.length,
        separatorBuilder: (context, index) => Container(
          width: 343,
          height: 1,
          color: const Color.fromRGBO(18, 18, 18, 0.1),
        ),
        itemBuilder: (context, index) {
          final list = _collection.lists[index];
          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _navigateToListDetail(context, list);
            },
            child: CollectionListItemRow(
              list: list,
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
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
              Icons.list_alt_outlined,
              color: Color(0xFF7D54E3),
              size: 40,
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
        ],
      ),
    );
  }

  void _navigateToListDetail(BuildContext context, SavedListCard list) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CollectionItemsListScreen(
          list: list,
          collectionId: _collection.id,
        ),
      ),
    );
  }

  Future<void> _handleDeleteCollection() async {
    try {
      final repository = ref.read(savesRepositoryProvider);
      await repository.deleteCollection(_collection.id);
      
      if (!mounted) return;
      
      // Show success message
      ToastMessage.showSuccess(
        context,
        message: 'Collection deleted successfully',
      );
      
      // Refresh the parent My Saves page
      ref.invalidate(mySavesControllerProvider);
      
      // Navigate back to My Saves
      Navigator.of(context).popUntil((route) => route.isFirst || route.settings.name == AppRoutes.saves);
      if (!Navigator.of(context).canPop()) {
        NavigationService.navigateAndReplace(AppRoutes.saves);
      }
    } catch (e) {
      if (!mounted) return;
      
      ToastMessage.showError(
        context,
        message: 'Failed to delete collection: ${e.toString()}',
      );
    }
  }
}

/// Reusable Collection Item Card Widget (Grid View)
///
/// Displays a list card in the grid with:
/// - Image container (165.5px x 112px)
/// - "List" chip overlay in top-left
/// - Title and item count below image
class CollectionItemCard extends StatelessWidget {
  final SavedListCard list;

  const CollectionItemCard({
    super.key,
    required this.list,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Image container
        _buildImageContainer(),

        const SizedBox(height: 10),

        // Title and count
        _buildTextContent(),
      ],
    );
  }

  Widget _buildImageContainer() {
    final hasImages = list.previewImages.isNotEmpty;
    final imageUrl = hasImages ? list.previewImages.first : '';

    return Container(
      width: 165.5,
      height: 112,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFEBE8F7),
          width: 1,
        ),
        color: const Color(0xFFF3F3F3), // Background color for empty state
      ),
      child: Stack(
        children: [
          // Background image or empty state
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: hasImages && imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 165.5,
                    height: 112,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 165.5,
                      height: 112,
                      color: const Color(0xFFF3F3F3),
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7D54E3)),
                          ),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => _buildEmptyImageState(),
                  )
                : _buildEmptyImageState(),
          ),

          // List chip overlay
          Positioned(
            left: 8,
            top: 8,
            child: _buildListChip(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyImageState() {
    return Container(
      width: 165.5,
      height: 112,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Icon(
          Icons.list_alt,
          color: const Color(0xFF7D54E3).withOpacity(0.3),
          size: 36,
        ),
      ),
    );
  }

  Widget _buildListChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEBE8F7),
        border: Border.all(
          color: const Color(0xFFEBE8F7),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(100),
      ),
      child: const Text(
        'List',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 16 / 12, // line-height: 16px
          color: Color(0xFF121212),
        ),
      ),
    );
  }

  Widget _buildTextContent() {
    return SizedBox(
      width: 165.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Title
          Text(
            list.title,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 24 / 16, // line-height: 24px
              color: Color(0xFF121212),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 2),

          // Item count
          Text(
            '${list.itemsCount} items',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 16 / 12, // line-height: 16px
              color: Color(0x80121212), // rgba(18, 18, 18, 0.8)
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Collection List Item Row Widget (List View)
///
/// Displays a list item in horizontal row format with:
/// - Image thumbnail (120px x 88px) on left
/// - "List" chip overlay on image
/// - Title and metadata on right
/// - Item count chip and "U" badge
class CollectionListItemRow extends StatelessWidget {
  final SavedListCard list;

  const CollectionListItemRow({
    super.key,
    required this.list,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 343,
      height: 88,
      padding: const EdgeInsets.symmetric(vertical: 0),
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
        ],
      ),
    );
  }

  Widget _buildImageThumbnail() {
    final hasImages = list.previewImages.isNotEmpty;
    final imageUrl = hasImages ? list.previewImages.first : '';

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
        color: const Color(0xFFF3F3F3), // Background color for empty state
      ),
      child: Stack(
        children: [
          // Background image or empty state
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: hasImages && imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: 120,
                    height: 88,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 120,
                      height: 88,
                      color: const Color(0xFFF3F3F3),
                      child: const Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7D54E3)),
                          ),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => _buildEmptyThumbnailState(),
                  )
                : _buildEmptyThumbnailState(),
          ),

          // List chip overlay
          Positioned(
            left: 8,
            top: 8,
            child: _buildListChip(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyThumbnailState() {
    return Container(
      width: 120,
      height: 88,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Icon(
          Icons.list_alt,
          color: const Color(0xFF7D54E3).withOpacity(0.3),
          size: 32,
        ),
      ),
    );
  }

  Widget _buildListChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEBE8F7),
        border: Border.all(
          color: const Color(0xFFEBE8F7),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(100),
      ),
      child: const Text(
        'List',
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w400,
          height: 16 / 12, // line-height: 16px
          color: Color(0xFF121212),
        ),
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
          list.title,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 24 / 16, // line-height: 24px
            color: Color(0xFF121212),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 12),

        // Item count chip and U badge row
        Row(
          children: [
            // Item count chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '${list.itemsCount} items',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  height: 16 / 12, // line-height: 16px
                  color: Color(0x80121212), // rgba(18, 18, 18, 0.8)
                ),
              ),
            ),

            const SizedBox(width: 8),

            // U badge
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFFABD16),
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Center(
                child: Text(
                  'U',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 20 / 14, // line-height: 20px
                    color: Color(0xFFF8F8F8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

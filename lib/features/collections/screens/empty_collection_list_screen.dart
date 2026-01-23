import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/features/collections/providers/collection_provider.dart';
import 'package:genie_mobile/features/collections/services/collection_share_service.dart';
import 'package:genie_mobile/features/lists/widgets/create_list_modal.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/collection_action_sheet.dart';
import 'package:genie_mobile/features/saves/presentation/collection_list_page.dart';
import 'package:genie_mobile/features/saves/presentation/create_collection_popup/create_collection_bottom_sheet.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';
import 'package:genie_mobile/features/saves/presentation/share_bottom_sheet.dart';
import 'package:genie_mobile/ui/widgets/bottom_nav_bar.dart';
import 'package:genie_mobile/ui/widgets/toast_message.dart';

class EmptyCollectionListScreen extends ConsumerStatefulWidget {
  const EmptyCollectionListScreen({
    required this.collection,
    super.key,
  });
  final CollectionSection collection;

  @override
  ConsumerState<EmptyCollectionListScreen> createState() =>
      _EmptyCollectionListScreenState();
}

class _EmptyCollectionListScreenState
    extends ConsumerState<EmptyCollectionListScreen> {
  static const double _horizontalPadding = 16;
  static const double _toolbarHeight = 48;

  late CollectionSection _collection;

  @override
  void initState() {
    super.initState();
    _collection = widget.collection;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopNavBar(context),
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: _horizontalPadding),
                child: _buildEmptyStateContent(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(activeIndex: 0),
    );
  }

  Widget _buildTopNavBar(BuildContext context) {
    return Container(
      height: _toolbarHeight,
      padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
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
          _TopBarIconButton(
            icon: Icons.chevron_left,
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).maybePop(); // ignore: discarded_futures
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _collection.title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 24 / 18,
                color: Color(0xFF121212),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _TopBarIconButton(
            icon: Icons.list_alt_outlined,
            onTap: () async {
              HapticFeedback.lightImpact();
              final result = await showCreateListModal(
                context,
                collectionId: widget.collection.id,
              );
              if ((result ?? false) && mounted) {
                // Refresh collections on home screen
                ref.invalidate(mySavesControllerProvider);

                // Refresh collection detail provider
                ref.invalidate(collectionDetailProvider(widget.collection.id));

                // Fetch updated collection with aggressive retry logic
                final repository = ref.read(savesRepositoryProvider);
                CollectionSection? updatedCollection;
                var foundLists = false;

                // Retry up to 5 times with increasing delays
                for (var attempt = 1; attempt <= 5; attempt++) {
                  try {
                    // Wait progressively longer: 1s, 2s, 3s, 4s, 5s
                    await Future.delayed(
                      Duration(milliseconds: 1000 * attempt),
                    );

                    // Fetch collection directly by ID
                    updatedCollection = await repository
                        .fetchCollectionById(widget.collection.id);

                    // No logging for routine successful fetches - only log errors
                    if (updatedCollection.lists.isNotEmpty) {
                      foundLists = true;
                      break;
                    }
                  } on Exception catch (e, stackTrace) {
                    AppLogger.e(
                      '[EMPTY_SCREEN] Error on attempt $attempt: $e',
                      e,
                      stackTrace,
                    );
                    if (attempt == 5) {
                      // Last attempt failed, try fetching all collections as fallback
                      try {
                        final collections =
                            await repository.fetchHomeCollections();
                        updatedCollection = collections.firstWhere(
                          (c) => c.id == widget.collection.id,
                          orElse: () => widget.collection,
                        );
                      } on Exception catch (e2, stackTrace2) {
                        AppLogger.e(
                          '[EMPTY_SCREEN] Fallback also failed: $e2',
                          e2,
                          stackTrace2,
                        );
                        updatedCollection = widget.collection;
                      }
                    }
                  }
                }

                if (!mounted) return;

                // Use the fetched collection or fallback
                final finalCollection = updatedCollection ?? widget.collection;

                if (finalCollection.lists.isEmpty && !foundLists) {
                  AppLogger.w(
                    '[EMPTY_SCREEN] No lists found after all attempts. This might indicate backend sync delay, API response structure issue, or list not actually created.',
                  );
                }

                // Update local state
                setState(() {
                  _collection = finalCollection;
                });

                // Always navigate to CollectionListPage
                if (!context.mounted) return;
                unawaited(
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => CollectionListPage(
                        collection: finalCollection,
                      ),
                    ),
                  ),
                );
              }
            },
          ),
          const SizedBox(width: 12),
          _TopBarIconButton(
            icon: Icons.ios_share,
            onTap: () async {
              HapticFeedback.lightImpact();
              // Get collection share link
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
          ),
          const SizedBox(width: 12),
          _TopBarIconButton(
            icon: Icons.more_vert,
            onTap: () {
              HapticFeedback.lightImpact();
              unawaited(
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
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateContent() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Circular icon with purple background
          SizedBox(
            width: 80,
            height: 80,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: Color.fromRGBO(125, 84, 227, 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.list_alt_outlined,
                color: Color(0xFF7D54E3),
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No lists yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF121212),
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Start by adding your first list to this collection',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0x80121212),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeleteCollection() async {
    try {
      final repository = ref.read(savesRepositoryProvider);
      await repository.deleteCollection(widget.collection.id);

      if (!mounted) return;

      // Show success message
      ToastMessage.showSuccess(
        context,
        message: 'Collection deleted successfully',
      );

      // Refresh the parent My Saves page
      ref.invalidate(mySavesControllerProvider);

      // Navigate back to My Saves
      Navigator.of(context).popUntil(
        (route) => route.isFirst || route.settings.name == AppRoutes.saves,
      );
      if (!Navigator.of(context).canPop()) {
        unawaited(NavigationService.navigateAndReplace(AppRoutes.saves));
      }
    } on Exception catch (e) {
      if (!mounted) return;

      ToastMessage.showError(
        context,
        message: 'Failed to delete collection: $e',
      );
    }
  }
}

class _TopBarIconButton extends StatelessWidget {
  const _TopBarIconButton({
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
        width: 24,
        height: 24,
        child: Icon(
          icon,
          size: 24,
          color: const Color(0xFF121212),
        ),
      ),
    );
  }
}

/// Large Card Widget
///
/// Displays a single large image card with:
/// - Hero image (220x140)
/// - "List" chip overlay
/// - Title and item count below
library;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';

class LargeCard extends StatelessWidget {
  const LargeCard({
    required this.list, super.key,
  });
  final SavedListCard list;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 192,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image container
          _buildImageContainer(),

          const SizedBox(height: 10),

          // Title and count
          _buildTextContent(),
        ],
      ),
    );
  }

  Widget _buildImageContainer() {
    final hasImages = list.previewImages.isNotEmpty;
    final imageUrl = hasImages ? list.previewImages.first : '';

    return Container(
      width: 220,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFEBE8F7),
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
                    width: 220,
                    height: 140,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 220,
                      height: 140,
                      color: const Color(0xFFF3F3F3),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Color(0xFF7D54E3)),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) =>
                        _buildEmptyImageState(),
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
      width: 220,
      height: 140,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Icon(
          Icons.list_alt,
          color: const Color(0xFF7D54E3).withValues(alpha:0.3),
          size: 48,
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
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          ),
        ],
      ),
    );
  }
}

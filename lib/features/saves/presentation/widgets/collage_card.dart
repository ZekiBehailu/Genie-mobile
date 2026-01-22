/// Collage Card Widget
///
/// Displays a collage-style card with:
/// - 3-image grid layout (2x104x64 + 1x212x64)
/// - "List" chip overlay
/// - Title and item count below
library;

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:genie_mobile/features/saves/domain/models/collection.dart';

class CollageCard extends StatelessWidget {
  const CollageCard({
    super.key,
    required this.list,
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
          // Collage image container
          _buildCollageContainer(),

          const SizedBox(height: 10),

          // Title and count
          _buildTextContent(),
        ],
      ),
    );
  }

  Widget _buildCollageContainer() {
    return Container(
      width: 220,
      height: 140,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFEBE8F7),
        ),
      ),
      child: Stack(
        children: [
          // Collage grid
          _buildCollageGrid(),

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

  Widget _buildCollageGrid() {
    final hasImages = list.previewImages.isNotEmpty;

    if (!hasImages) {
      // Show empty state when no images
      return Center(
        child: Icon(
          Icons.list_alt,
          color: const Color(0xFF7D54E3).withOpacity(0.3),
          size: 48,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        children: [
          // Top row - two equal images
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _buildImageTile(
                    list.previewImages.isNotEmpty ? list.previewImages[0] : '',
                    borderRadius: 8,
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildImageTile(
                    list.previewImages.length > 1 ? list.previewImages[1] : '',
                    borderRadius: 8,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Bottom row - full width image
          Expanded(
            child: _buildImageTile(
              list.previewImages.length > 2 ? list.previewImages[2] : '',
              borderRadius: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageTile(String imageUrl, {required double borderRadius}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: imageUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => ColoredBox(
                color: const Color(0xFFE0E0E0),
                child: const Center(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFF7D54E3)),
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => ColoredBox(
                color: const Color(0xFFE0E0E0),
                child: const Icon(
                  Icons.image_not_supported,
                  color: Color(0xFF999999),
                  size: 24,
                ),
              ),
            )
          : ColoredBox(
              color: const Color(0xFFE0E0E0),
              child: const Icon(
                Icons.image_not_supported,
                color: Color(0xFF999999),
                size: 24,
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

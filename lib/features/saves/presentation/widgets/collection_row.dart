/// Collection Row Widget
///
/// Displays a collection section with:
/// - Title and list count
/// - "See all" button
/// - Horizontal scrolling list of cards
library;

import 'package:flutter/material.dart';

import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/widgets/large_card.dart';
import 'package:genie_mobile/features/saves/presentation/widgets/collage_card.dart';

class CollectionRow extends StatelessWidget {
  const CollectionRow({
    super.key,
    required this.collection,
    required this.onSeeAll,
    required this.onCardTap,
  });
  final CollectionSection collection;
  final VoidCallback onSeeAll;
  final Function(SavedListCard) onCardTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        _buildSectionHeader(),

        const SizedBox(height: 16),

        // Horizontal scrolling cards
        _buildCardsList(),
      ],
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        // Title and count
        Expanded(
          child: Row(
            children: [
              Text(
                collection.title,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 28 / 18, // line-height: 28px
                  color: Color(0xFF121212),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${collection.listsCount} lists',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  height: 20 / 14, // line-height: 20px
                  color: Color(0x80121212), // rgba(18, 18, 18, 0.8)
                ),
              ),
            ],
          ),
        ),

        // See all button
        GestureDetector(
          onTap: onSeeAll,
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFEFEF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'See all',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 20 / 14, // line-height: 20px
                  color: Color(0xFF000000),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardsList() {
    if (collection.lists.isEmpty) {
      return const SizedBox(
        height: 192,
        child: Center(
          child: Text(
            'No lists in this collection',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0x80121212),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 192,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: collection.lists.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final list = collection.lists[index];

          return GestureDetector(
            onTap: () => onCardTap(list),
            child: list.isCollage
                ? CollageCard(list: list)
                : LargeCard(list: list),
          );
        },
      ),
    );
  }
}

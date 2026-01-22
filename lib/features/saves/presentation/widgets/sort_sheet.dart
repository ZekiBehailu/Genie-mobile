/// Sort Sheet Widget
///
/// Implements the exact Figma design with:
/// - Modal bottom sheet with dimmed background
/// - Rounded white container with drag handle
/// - Light gray inner container with sort options
/// - Proper typography and spacing per Figma specs
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/features/saves/domain/sort_option.dart';
import 'package:genie_mobile/features/saves/application/sort_provider.dart';

class SortSheet extends ConsumerWidget {
  const SortSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedOption = ref.watch(sortOptionProvider);

    return Container(
      height: 354,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 6),

            // Drag handle
            Container(
              width: 28,
              height: 6,
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    width: 3,
                    color: Color(0x33121212), // rgba(18, 18, 18, 0.2)
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Inner rounded container
            Container(
              width: 343,
              height: 288,
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7FC),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.fromLTRB(11, 12, 11, 12),
              child: _OptionsList(
                selectedOption: selectedOption,
                onSelect: (option) {
                  HapticFeedback.selectionClick();
                  ref.read(sortOptionProvider.notifier).set(option);
                  Navigator.of(context).maybePop(); // ignore: discarded_futures
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionsList extends StatelessWidget {
  const _OptionsList({
    required this.selectedOption,
    required this.onSelect,
  });
  final SortOption selectedOption;
  final Function(SortOption) onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Created Date
        _buildOptionRow(
          option: SortOption.createdDate,
          isSelected: selectedOption == SortOption.createdDate,
        ),

        _buildDivider(),

        // Recently Updated
        _buildOptionRow(
          option: SortOption.recentlyUpdated,
          isSelected: selectedOption == SortOption.recentlyUpdated,
        ),

        _buildDivider(),

        // Recently added
        _buildOptionRow(
          option: SortOption.recentlyAdded,
          isSelected: selectedOption == SortOption.recentlyAdded,
        ),

        _buildDivider(),

        // Alphabetical a-z
        _buildOptionRow(
          option: SortOption.alphaAZ,
          isSelected: selectedOption == SortOption.alphaAZ,
        ),

        _buildDivider(),

        // Alphabetical z-a
        _buildOptionRow(
          option: SortOption.alphaZA,
          isSelected: selectedOption == SortOption.alphaZA,
        ),
      ],
    );
  }

  Widget _buildOptionRow({
    required SortOption option,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => onSelect(option),
      child: Container(
        width: 321,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Option text
            Expanded(
              child: Text(
                option.label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  height: 24 / 16, // line-height: 24px
                  color: const Color(0xFF000000),
                ),
              ),
            ),

            // Checkmark (only show if selected)
            if (isSelected)
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF7D54E3),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.check,
                  size: 12,
                  color: Color(0xFF7D54E3),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 321,
      height: 0.5,
      color: const Color(0x1A121212), // rgba(18, 18, 18, 0.1)
    );
  }
}

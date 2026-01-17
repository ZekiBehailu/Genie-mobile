/// Sort Provider - State management for sorting options
///
/// Manages the current sort option with persistence to SharedPreferences.
/// Provides sorted collections based on the selected sort option.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sort_option.dart';
import '../domain/models/collection.dart';
import '../presentation/my_saves_page.dart';

/// Provider for the current sort option
final sortOptionProvider =
    StateNotifierProvider<SortOptionNotifier, SortOption>((ref) {
  return SortOptionNotifier();
});

/// Provider for sorted collections
final sortedCollectionsProvider = Provider<List<CollectionSection>>((ref) {
  final collections = ref.watch(mySavesControllerProvider).when(
        data: (data) => data,
        loading: () => <CollectionSection>[],
        error: (_, __) => <CollectionSection>[],
      );

  final sortOption = ref.watch(sortOptionProvider);
  final comparator = SortComparator.sectionComparatorFor(sortOption);

  final sortedCollections = List<CollectionSection>.from(collections);
  sortedCollections.sort(comparator);

  return sortedCollections;
});

/// State notifier for managing sort option with persistence
class SortOptionNotifier extends StateNotifier<SortOption> {
  static const String _storageKey = 'saves.sortOption';

  SortOptionNotifier() : super(SortOption.defaultOption) {
    _loadSortOption();
  }

  /// Load sort option from SharedPreferences
  Future<void> _loadSortOption() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedValue = prefs.getString(_storageKey);
      if (savedValue != null) {
        state = SortOption.fromString(savedValue);
      }
    } catch (e) {
      // If loading fails, keep default option
      print('Failed to load sort option: $e');
    }
  }

  /// Set new sort option and persist it
  Future<void> set(SortOption option) async {
    state = option;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, option.toValue());
    } catch (e) {
      print('Failed to save sort option: $e');
    }
  }
}

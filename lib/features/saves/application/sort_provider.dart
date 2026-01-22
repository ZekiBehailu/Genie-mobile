/// Sort Provider - State management for sorting options
///
/// Manages the current sort option with persistence to SharedPreferences.
/// Provides sorted collections based on the selected sort option.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/features/saves/domain/sort_option.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';

/// Provider for the current sort option
final sortOptionProvider =
    NotifierProvider<SortOptionNotifier, SortOption>(SortOptionNotifier.new);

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
class SortOptionNotifier extends Notifier<SortOption> {
  static const String _storageKey = 'saves.sortOption';

  @override
  SortOption build() {
    unawaited(_loadSortOption());
    return SortOption.defaultOption;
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
      AppLogger.w('[SORT_PROVIDER] Failed to load sort option: $e', e);
    }
  }

  /// Set new sort option and persist it
  Future<void> set(SortOption option) async {
    state = option;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, option.toValue());
    } catch (e) {
      AppLogger.w('[SORT_PROVIDER] Failed to save sort option: $e', e);
    }
  }
}

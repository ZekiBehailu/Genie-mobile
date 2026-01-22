import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod/src/providers/async_notifier.dart';

import 'package:genie_mobile/features/collections/services/collection_service.dart';

final collectionServiceProvider = Provider<CollectionService>((ref) {
  return CollectionService();
});

final AsyncNotifierProviderFamily<CollectionDetailController,
        CollectionDetailState, String> collectionDetailProvider =
    AsyncNotifierProvider.autoDispose
        .family<CollectionDetailController, CollectionDetailState, String>(
  CollectionDetailController.new,
);

class CollectionDetailController extends AsyncNotifier<CollectionDetailState> {
  CollectionDetailController(this._collectionId);

  final String _collectionId;
  late final CollectionService _service;

  @override
  FutureOr<CollectionDetailState> build() async {
    _service = ref.watch(collectionServiceProvider);

    final detail = await _service.fetchCollectionDetail(
      collectionId: _collectionId,
    );

    return CollectionDetailState(
      detail: detail,
      selectedCategory: 'All',
    );
  }

  void selectCategory(String category) {
    final current = state.asData?.value;
    if (current == null || current.selectedCategory == category) {
      return;
    }
    state = AsyncData(current.copyWith(selectedCategory: category));
  }

  Future<void> refresh() async {
    final previousSelected = state.asData?.value.selectedCategory ?? 'All';
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final detail = await _service.fetchCollectionDetail(
        collectionId: _collectionId,
      );
      final normalizedSelected = previousSelected == 'All' ||
              detail.categories.contains(previousSelected)
          ? previousSelected
          : 'All';
      return CollectionDetailState(
        detail: detail,
        selectedCategory: normalizedSelected,
      );
    });
  }
}

class CollectionDetailState {
  const CollectionDetailState({
    required this.detail,
    required this.selectedCategory,
  });
  final CollectionDetail detail;
  final String selectedCategory;

  List<String> get categories {
    final ordered = <String>['All'];
    for (final category in detail.categories) {
      if (!ordered.contains(category)) {
        ordered.add(category);
      }
    }
    return ordered;
  }

  Iterable<String> get visibleCategories {
    if (selectedCategory == 'All') {
      return detail.categories;
    }
    return detail.categories.where((category) => category == selectedCategory);
  }

  List<CollectionItem> itemsForCategory(String category) {
    if (category == 'All') {
      return detail.items;
    }
    return detail.items
        .where((item) => item.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  int itemCountFor(String category) {
    if (category == 'All') {
      return detail.items.length;
    }
    return detail.items
        .where((item) => item.category.toLowerCase() == category.toLowerCase())
        .length;
  }

  CollectionDetailState copyWith({
    CollectionDetail? detail,
    String? selectedCategory,
  }) {
    return CollectionDetailState(
      detail: detail ?? this.detail,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}

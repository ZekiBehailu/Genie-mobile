import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/features/collections/services/collection_items_service.dart';
import 'package:riverpod/src/providers/async_notifier.dart';

final collectionItemsServiceProvider = Provider<CollectionItemsService>((ref) {
  return CollectionItemsService();
});

final AsyncNotifierProviderFamily<ListItemsController, ListItemsResponse,
        String> listItemsProvider =
    AsyncNotifierProvider.autoDispose
        .family<ListItemsController, ListItemsResponse, String>(
  ListItemsController.new,
);

class ListItemsController extends AsyncNotifier<ListItemsResponse> {
  ListItemsController(this._key);

  final String _key;
  late final CollectionItemsService _service;
  late String _listId;
  late String _collectionId;

  @override
  FutureOr<ListItemsResponse> build() async {
    // Keep provider alive to prevent disposal
    ref.keepAlive();

    // Parse the key: format is "listId|collectionId"
    final parts = _key.split('|');
    _listId = parts[0];
    _collectionId = parts.length > 1 ? parts[1] : '';

    _service = ref.watch(collectionItemsServiceProvider);

    debugPrint(
        '🔨 [LIST_ITEMS_PROVIDER] Building provider for listId: $_listId',);
    debugPrint('   Key: $_key');
    final result = await _service.fetchListItems(
      listId: _listId,
      collectionId: _collectionId.isEmpty ? null : _collectionId,
    );
    debugPrint('✅ [LIST_ITEMS_PROVIDER] Provider built successfully');
    debugPrint('   - Items count: ${result.items.length}');
    debugPrint('   - Products count: ${result.productsCount}');
    return result;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return _service.fetchListItems(
        listId: _listId,
        collectionId: _collectionId.isEmpty ? null : _collectionId,
      );
    });
  }
}

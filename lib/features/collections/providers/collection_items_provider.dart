import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/collection_items_service.dart';

final collectionItemsServiceProvider =
    Provider<CollectionItemsService>((ref) {
  return CollectionItemsService();
});

final listItemsProvider = AsyncNotifierProvider.autoDispose
    .family<ListItemsController, ListItemsResponse, String>(
        (key) => ListItemsController(key));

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

    debugPrint('🔨 [LIST_ITEMS_PROVIDER] Building provider for listId: $_listId');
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
      return await _service.fetchListItems(
        listId: _listId,
        collectionId: _collectionId.isEmpty ? null : _collectionId,
      );
    });
  }
}


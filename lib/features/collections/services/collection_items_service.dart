import 'dart:async';
import 'package:genie_mobile/features/collections/services/collection_service.dart';
import 'package:genie_mobile/features/collections/services/list_api_service.dart';

class ListItemsResponse {
  const ListItemsResponse({
    required this.listId,
    required this.listName,
    required this.category,
    required this.productsCount,
    required this.items,
  });
  final String listId;
  final String listName;
  final String category;
  final int productsCount;
  final List<CollectionItem> items;
}

class CollectionItemsService {
  Future<ListItemsResponse> fetchListItems({
    required String listId,
    String? collectionId,
  }) async {
    // Use real API service
    return ListApiService.fetchListItems(
      listId: listId,
      collectionId: collectionId,
    );
  }
}

// Keep old mock implementation commented for reference
/*
class CollectionItemsServiceOld {
  Future<ListItemsResponse> fetchListItems({
    required String listId,
    required String collectionId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final items = <CollectionItem>[
      const CollectionItem(
        id: 'item-1',
        title: 'Izzo core 129',
        price: 2199,
        link: 'buycycle.com',
        imageUrl:
            'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?auto=format&fit=crop&w=900&q=80',
        category: 'Shopping',
        hasNote: true,
      ),
      const CollectionItem(
        id: 'item-2',
        title: 'Izzo core 129',
        price: 2199,
        link: 'buycycle.com',
        imageUrl:
            'https://images.unsplash.com/photo-1616877479357-6d1b5cc8d1cf?auto=format&fit=crop&w=900&q=80',
        category: 'Shopping',
      ),
      const CollectionItem(
        id: 'item-3',
        title: 'Izzo core 129',
        price: 2199,
        link: 'buycycle.com',
        imageUrl:
            'https://images.unsplash.com/photo-1505692794403-56ff5dceb5e5?auto=format&fit=crop&w=900&q=80',
        category: 'Shopping',
      ),
      const CollectionItem(
        id: 'item-4',
        title: 'Izzo core 129',
        price: 2199,
        link: 'buycycle.com',
        imageUrl:
            'https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=900&q=80',
        category: 'Shopping',
      ),
      const CollectionItem(
        id: 'item-5',
        title: 'Izzo core 129',
        price: 2199,
        link: 'buycycle.com',
        imageUrl:
            'https://images.unsplash.com/photo-1505691972353-41fba15a26c7?auto=format&fit=crop&w=900&q=80',
        category: 'Shopping',
      ),
      const CollectionItem(
        id: 'item-6',
        title: 'Izzo core 129',
        price: 2199,
        link: 'buycycle.com',
        imageUrl:
            'https://images.unsplash.com/photo-1523381210434-271e8be1f52b?auto=format&fit=crop&w=900&q=80',
        category: 'Shopping',
      ),
    ];

    return ListItemsResponse(
      listId: listId,
      listName: 'My first list',
      category: 'Shopping',
      productsCount: items.length,
      items: items,
    );
  }
}
*/

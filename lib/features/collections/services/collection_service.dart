import 'dart:async';
import 'package:genie_mobile/features/collections/services/collection_api_service.dart';

class CollectionItem {
  const CollectionItem({
    required this.id,
    required this.title,
    required this.link,
    required this.imageUrl,
    required this.category,
    this.price,
    this.hasNote = false,
    this.shareLink,
  });
  final String id;
  final String title;
  final double? price;
  final String link;
  final String imageUrl;
  final String category;
  final bool hasNote;
  final String? shareLink;
}

class CollectionDetail {
  const CollectionDetail({
    required this.id,
    required this.name,
    required this.categories,
    required this.items,
  });
  final String id;
  final String name;
  final List<String> categories;
  final List<CollectionItem> items;
}

class CollectionService {
  Future<CollectionDetail> fetchCollectionDetail({
    required String collectionId,
  }) async {
    // Use real API service
    return CollectionApiService.fetchCollectionDetail(
      collectionId: collectionId,
    );
  }
}

// Keep old mock implementation commented for reference
/*
class CollectionServiceOld {
  Future<CollectionDetail> fetchCollectionDetail({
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
        title: 'Oceanview Suite',
        price: null,
        link: 'airbnb.com',
        imageUrl:
            'https://images.unsplash.com/photo-1505692794403-56ff5dceb5e5?auto=format&fit=crop&w=900&q=80',
        category: 'Stays',
      ),
      const CollectionItem(
        id: 'item-4',
        title: 'Downtown Loft',
        price: null,
        link: 'booking.com',
        imageUrl:
            'https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=900&q=80',
        category: 'Stays',
      ),
      const CollectionItem(
        id: 'item-5',
        title: 'Weekend Getaway',
        price: null,
        link: 'airbnb.com',
        imageUrl:
            'https://images.unsplash.com/photo-1505691972353-41fba15a26c7?auto=format&fit=crop&w=900&q=80',
        category: 'Stays',
      ),
    ];

    final categories = <String>{
      for (final item in items) item.category,
    }.toList();

    return CollectionDetail(
      id: collectionId,
      name: 'My first list',
      categories: categories,
      items: items,
    );
  }
}
*/

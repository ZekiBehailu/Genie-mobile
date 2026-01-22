/// Saves Repository - Data layer for My Saves feature
///
/// This repository handles all data operations for collections and saved lists.
/// Currently implemented as a mock repository that returns sample data.
///
/// To switch to real API:
/// 1. Create ApiSavesRepository implementing SavesRepository
/// 2. Update savesRepositoryProvider to return ApiSavesRepository
/// 3. Add API endpoints for collections and lists
/// 4. Handle network errors and loading states
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/features/saves/data/api_saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';

abstract class SavesRepository {
  Future<List<CollectionSection>> fetchHomeCollections({
    String? query,
    String? sort,
  });

  Future<CollectionSection> fetchCollectionById(String collectionId);
  Future<SavedListCard> fetchListById(String listId);

  // Search functionality
  Future<List<CollectionSummary>> searchCollections(
    String query, {
    int limit = 20,
  });
  Future<CollectionSummary> createCollection(String title, {String? privacy});
  Future<CollectionSummary> updateCollection({
    required String id,
    required String title,
    String? privacy,
  });
  Future<void> deleteCollection(String id);
}

class MockSavesRepository implements SavesRepository {
  // Mock storage for created collections
  static final List<CollectionSummary> _createdCollections = [];

  // Sample data that matches the Figma design
  static final List<CollectionSection> _mockCollections = [
    CollectionSection(
      id: 'my-first-collection',
      title: 'My first collection',
      listsCount: 5,
      createdAt: DateTime(2024, 1, 15),
      updatedAt: DateTime(2024, 1, 20),
      lists: [
        const SavedListCard(
          id: 'list-1',
          title: 'My first list',
          itemsCount: 12,
          previewImages: [
            'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=300&fit=crop',
          ],
        ),
        const SavedListCard(
          id: 'list-2',
          title: 'My first list',
          itemsCount: 12,
          previewImages: [
            'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=300&fit=crop',
          ],
        ),
      ],
    ),
    CollectionSection(
      id: 'trip-to-france',
      title: 'Trip to France',
      listsCount: 5,
      createdAt: DateTime(2024, 1, 10),
      updatedAt: DateTime(2024, 1, 18),
      lists: [
        const SavedListCard(
          id: 'list-3',
          title: 'For kids',
          itemsCount: 3,
          previewImages: [
            'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=200&h=150&fit=crop',
            'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=200&h=150&fit=crop',
            'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=400&h=150&fit=crop',
          ],
          isCollage: true,
        ),
        const SavedListCard(
          id: 'list-4',
          title: 'My first list',
          itemsCount: 12,
          previewImages: [
            'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=400&h=300&fit=crop',
          ],
        ),
      ],
    ),
    CollectionSection(
      id: 'hb',
      title: 'HB',
      listsCount: 5,
      createdAt: DateTime(2024, 1, 5),
      updatedAt: DateTime(2024, 1, 25),
      lists: [
        const SavedListCard(
          id: 'list-5',
          title: 'My first list',
          itemsCount: 12,
          previewImages: [
            'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=300&fit=crop',
          ],
        ),
        const SavedListCard(
          id: 'list-6',
          title: 'My first list',
          itemsCount: 12,
          previewImages: [
            'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=300&fit=crop',
          ],
        ),
      ],
    ),
  ];

  @override
  Future<List<CollectionSection>> fetchHomeCollections({
    String? query,
    String? sort,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Apply search filter if query is provided
    if (query != null && query.isNotEmpty) {
      return _mockCollections
          .where(
            (collection) =>
                collection.title.toLowerCase().contains(query.toLowerCase()) ||
                collection.lists.any(
                  (list) =>
                      list.title.toLowerCase().contains(query.toLowerCase()),
                ),
          )
          .toList();
    }

    // Apply sorting if provided
    final sortedCollections = List<CollectionSection>.from(_mockCollections);
    if (sort != null) {
      switch (sort) {
        case 'title_asc':
          sortedCollections.sort((a, b) => a.title.compareTo(b.title));
        case 'title_desc':
          sortedCollections.sort((a, b) => b.title.compareTo(a.title));
        case 'count_asc':
          sortedCollections
              .sort((a, b) => a.listsCount.compareTo(b.listsCount));
        case 'count_desc':
          sortedCollections
              .sort((a, b) => b.listsCount.compareTo(a.listsCount));
      }
    }

    return sortedCollections;
  }

  @override
  Future<CollectionSection> fetchCollectionById(String collectionId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    final collection = _mockCollections.firstWhere(
      (collection) => collection.id == collectionId,
      orElse: () => throw Exception('Collection not found: $collectionId'),
    );

    return collection;
  }

  @override
  Future<SavedListCard> fetchListById(String listId) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    for (final collection in _mockCollections) {
      try {
        return collection.lists.firstWhere(
          (list) => list.id == listId,
        );
      } catch (e) {
        continue;
      }
    }

    throw Exception('List not found: $listId');
  }

  @override
  Future<List<CollectionSummary>> searchCollections(
    String query, {
    int limit = 20,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 300));

    if (query.trim().isEmpty) {
      return [];
    }

    // Search in both existing collections and created collections
    final allCollections = [
      ..._mockCollections.map(
        (collection) => CollectionSummary(
          id: collection.id,
          title: collection.title,
          listsCount: collection.listsCount,
          createdAt: collection.createdAt,
          updatedAt: collection.updatedAt,
        ),
      ),
      ..._createdCollections,
    ];

    final filteredCollections = allCollections
        .where(
          (collection) =>
              collection.title.toLowerCase().contains(query.toLowerCase()),
        )
        .take(limit)
        .toList();

    return filteredCollections;
  }

  @override
  Future<CollectionSummary> createCollection(String title,
      {String? privacy,}) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final now = DateTime.now();
    final newCollection = CollectionSummary(
      id: 'collection-${now.millisecondsSinceEpoch}',
      title: title.trim(),
      listsCount: 0,
      createdAt: now,
      updatedAt: now,
    );

    _createdCollections.add(newCollection);

    return newCollection;
  }

  @override
  Future<CollectionSummary> updateCollection({
    required String id,
    required String title,
    String? privacy,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final trimmedTitle = title.trim();
    final now = DateTime.now();

    final createdIndex =
        _createdCollections.indexWhere((collection) => collection.id == id);
    if (createdIndex != -1) {
      final updated = _createdCollections[createdIndex].copyWith(
        title: trimmedTitle,
        updatedAt: now,
      );
      _createdCollections[createdIndex] = updated;
      return updated;
    }

    final mockIndex =
        _mockCollections.indexWhere((collection) => collection.id == id);
    if (mockIndex != -1) {
      final existing = _mockCollections[mockIndex];
      final updatedSection = existing.copyWith(
        title: trimmedTitle,
        updatedAt: now,
      );
      _mockCollections[mockIndex] = updatedSection;

      return CollectionSummary(
        id: updatedSection.id,
        title: updatedSection.title,
        listsCount: updatedSection.listsCount,
        createdAt: updatedSection.createdAt,
        updatedAt: updatedSection.updatedAt,
      );
    }

    throw Exception('Collection not found: $id');
  }

  @override
  Future<void> deleteCollection(String id) async {
    // Mock implementation - not used since we're using ApiSavesRepository
    await Future.delayed(const Duration(milliseconds: 400));
  }
}

/// Provider for the saves repository
///
/// Using real API implementation
final savesRepositoryProvider = Provider<SavesRepository>((ref) {
  return ApiSavesRepository();
});

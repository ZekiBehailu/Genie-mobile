/// Domain models for the My Saves feature
///
/// This file contains the core data models for collections and saved lists.
/// These models are used throughout the saves feature and are independent
/// of any specific data source (API, local storage, etc.).
library;

class CollectionSection {
  const CollectionSection({
    required this.id,
    required this.title,
    required this.listsCount,
    required this.lists,
    required this.createdAt,
    required this.updatedAt,
  });
  final String id;
  final String title;
  final int listsCount;
  final List<SavedListCard> lists;
  final DateTime createdAt;
  final DateTime updatedAt;

  CollectionSection copyWith({
    String? id,
    String? title,
    int? listsCount,
    List<SavedListCard>? lists,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CollectionSection(
      id: id ?? this.id,
      title: title ?? this.title,
      listsCount: listsCount ?? this.listsCount,
      lists: lists ?? this.lists,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionSection &&
        other.id == id &&
        other.title == title &&
        other.listsCount == listsCount &&
        other.lists == lists &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        listsCount.hashCode ^
        lists.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'CollectionSection(id: $id, title: $title, listsCount: $listsCount, lists: $lists, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

class SavedListCard {
  // drives collage layout

  const SavedListCard({
    required this.id,
    required this.title,
    required this.itemsCount,
    required this.previewImages,
    this.isCollage = false,
  });
  final String id;
  final String title;
  final int itemsCount;
  final List<String> previewImages; // 1..3 urls
  final bool isCollage;

  SavedListCard copyWith({
    String? id,
    String? title,
    int? itemsCount,
    List<String>? previewImages,
    bool? isCollage,
  }) {
    return SavedListCard(
      id: id ?? this.id,
      title: title ?? this.title,
      itemsCount: itemsCount ?? this.itemsCount,
      previewImages: previewImages ?? this.previewImages,
      isCollage: isCollage ?? this.isCollage,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SavedListCard &&
        other.id == id &&
        other.title == title &&
        other.itemsCount == itemsCount &&
        other.previewImages == previewImages &&
        other.isCollage == isCollage;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        itemsCount.hashCode ^
        previewImages.hashCode ^
        isCollage.hashCode;
  }

  @override
  String toString() {
    return 'SavedListCard(id: $id, title: $title, itemsCount: $itemsCount, previewImages: $previewImages, isCollage: $isCollage)';
  }
}

class CollectionSummary {
  const CollectionSummary({
    required this.id,
    required this.title,
    required this.listsCount,
    required this.createdAt,
    required this.updatedAt,
  });
  final String id;
  final String title;
  final int listsCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  CollectionSummary copyWith({
    String? id,
    String? title,
    int? listsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CollectionSummary(
      id: id ?? this.id,
      title: title ?? this.title,
      listsCount: listsCount ?? this.listsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CollectionSummary &&
        other.id == id &&
        other.title == title &&
        other.listsCount == listsCount &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        listsCount.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }

  @override
  String toString() {
    return 'CollectionSummary(id: $id, title: $title, listsCount: $listsCount, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

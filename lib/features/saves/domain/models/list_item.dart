/// Domain model for individual list items within a saved list
///
/// This model represents a single item that can be saved in a list.
/// It's used in the list detail pages and for managing individual items.
library;

class ListItem {
  const ListItem({
    required this.id,
    required this.title,
    this.description,
    this.imageUrl,
    this.url,
    required this.createdAt,
    required this.updatedAt,
    this.isCompleted = false,
  });
  final String id;
  final String title;
  final String? description;
  final String? imageUrl;
  final String? url;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isCompleted;

  ListItem copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? url,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isCompleted,
  }) {
    return ListItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      url: url ?? this.url,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ListItem &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.imageUrl == imageUrl &&
        other.url == url &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.isCompleted == isCompleted;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        imageUrl.hashCode ^
        url.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        isCompleted.hashCode;
  }

  @override
  String toString() {
    return 'ListItem(id: $id, title: $title, description: $description, imageUrl: $imageUrl, url: $url, createdAt: $createdAt, updatedAt: $updatedAt, isCompleted: $isCompleted)';
  }
}

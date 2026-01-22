/// Sort Option Domain Model
///
/// Defines the available sorting options for collections with their labels
/// and provides comparison logic for sorting collections.
library;

import 'package:genie_mobile/features/saves/domain/models/collection.dart';

enum SortOption {
  createdDate,
  recentlyUpdated,
  recentlyAdded,
  alphaAZ,
  alphaZA;

  String get label => switch (this) {
        SortOption.createdDate => 'Created Date',
        SortOption.recentlyUpdated => 'Recently Updated',
        SortOption.recentlyAdded => 'Recently added',
        SortOption.alphaAZ => 'Alphabetical a-z',
        SortOption.alphaZA => 'Alphabetical z-a',
      };

  /// Get the default sort option
  static SortOption get defaultOption => SortOption.recentlyAdded;

  /// Convert string to SortOption (for persistence)
  static SortOption fromString(String value) {
    return SortOption.values.firstWhere(
      (option) => option.name == value,
      orElse: () => defaultOption,
    );
  }

  /// Convert SortOption to string (for persistence)
  String toValue() => name;
}

/// Comparator helpers for sorting collections
class SortComparator {
  static int Function(CollectionSummary a, CollectionSummary b) comparatorFor(
    SortOption option,
  ) {
    switch (option) {
      case SortOption.createdDate:
        return (a, b) => a.createdAt.compareTo(b.createdAt);
      case SortOption.recentlyUpdated:
        return (a, b) => b.updatedAt.compareTo(a.updatedAt);
      case SortOption.recentlyAdded:
        return (a, b) => b.createdAt.compareTo(a.createdAt);
      case SortOption.alphaAZ:
        return (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase());
      case SortOption.alphaZA:
        return (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase());
    }
  }

  static int Function(CollectionSection a, CollectionSection b)
      sectionComparatorFor(SortOption option) {
    switch (option) {
      case SortOption.createdDate:
        return (a, b) => a.createdAt.compareTo(b.createdAt);
      case SortOption.recentlyUpdated:
        return (a, b) => b.updatedAt.compareTo(a.updatedAt);
      case SortOption.recentlyAdded:
        return (a, b) => b.createdAt.compareTo(a.createdAt);
      case SortOption.alphaAZ:
        return (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase());
      case SortOption.alphaZA:
        return (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase());
    }
  }
}

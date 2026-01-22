import 'package:flutter/material.dart';
import 'package:genie_mobile/core/theme.dart';

/// Empty state widget for consistent empty states across the app
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title, super.key,
    this.message,
    this.icon,
    this.actionButton,
    this.iconColor,
  });

  /// Empty state for empty collections
  factory EmptyState.emptyCollections({
    Widget? actionButton,
  }) {
    return EmptyState(
      title: 'No collections yet',
      message: 'Create your first collection to get started',
      icon: Icons.folder_outlined,
      iconColor: AppTheme.primaryColor,
      actionButton: actionButton,
    );
  }

  /// Empty state for empty lists
  factory EmptyState.emptyLists({
    Widget? actionButton,
  }) {
    return EmptyState(
      title: 'Your list is empty',
      message: 'Start adding products to view them here',
      icon: Icons.list_outlined,
      iconColor: AppTheme.primaryColor,
      actionButton: actionButton,
    );
  }

  /// Empty state for no search results
  factory EmptyState.noSearchResults({
    String? query,
  }) {
    return EmptyState(
      title: 'No results found',
      message: query != null
          ? 'Try searching for something else'
          : 'Start typing to search',
      icon: Icons.search_off,
      iconColor: AppTheme.grey500,
    );
  }

  /// Empty state for no favorites
  factory EmptyState.noFavorites({
    Widget? actionButton,
  }) {
    return EmptyState(
      title: 'No favorites yet',
      message: 'Items you favorite will appear here',
      icon: Icons.favorite_border,
      iconColor: AppTheme.primaryColor,
      actionButton: actionButton,
    );
  }
  final String title;
  final String? message;
  final IconData? icon;
  final Widget? actionButton;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: (iconColor ?? AppTheme.primaryColor).withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Icon(
                  icon,
                  size: 40,
                  color: iconColor ?? AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: AppTheme.spacingLG),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeTitleMedium,
                fontWeight: AppTheme.fontWeightSemiBold,
                color: AppTheme.textPrimary,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppTheme.spacingSM),
              SizedBox(
                width: 280,
                child: Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: AppTheme.fontSizeBodyMedium,
                    fontWeight: AppTheme.fontWeightRegular,
                    color: AppTheme.textTertiary,
                  ),
                ),
              ),
            ],
            if (actionButton != null) ...[
              const SizedBox(height: AppTheme.spacingLG),
              actionButton!,
            ],
          ],
        ),
      ),
    );
  }
}

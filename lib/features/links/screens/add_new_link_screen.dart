/// Add New Link Screen
///
/// Full screen for adding new links/products to collections.
/// Implements pixel-perfect Figma design with:
/// - Large URL input field
/// - Link preview/metadata section
/// - Collection and list selector
/// - Add button
/// - Loading and error states
library;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/theme.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/ui/widgets/custom_input_field.dart';
import 'package:genie_mobile/ui/widgets/keyboard_aware_scroll_view.dart';
import 'package:genie_mobile/ui/widgets/custom_button.dart';
import 'package:genie_mobile/ui/widgets/bottom_nav_bar.dart';
import 'package:genie_mobile/features/links/services/link_service.dart';
import 'package:genie_mobile/features/links/models/link_model.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/presentation/my_saves_page.dart';

class AddNewLinkScreen extends ConsumerStatefulWidget {
  const AddNewLinkScreen({super.key});

  @override
  ConsumerState<AddNewLinkScreen> createState() => _AddNewLinkScreenState();
}

class _AddNewLinkScreenState extends ConsumerState<AddNewLinkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isLoading = false;
  bool _isExtractingMetadata = false;
  String? _urlError;
  String? _collectionError;
  String? _listError;

  LinkMetadata? _linkMetadata;
  List<CollectionSection> _collections = [];
  String? _selectedCollectionId;
  String? _selectedListId;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _loadCollections();
    _urlController.addListener(_onUrlChanged);
  }

  @override
  void dispose() {
    _urlController.removeListener(_onUrlChanged);
    _urlController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onUrlChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 800), () {
      if (_urlController.text.isNotEmpty) {
        _extractMetadata();
      } else {
        setState(() {
          _linkMetadata = null;
        });
      }
    });
  }

  Future<void> _loadCollections() async {
    try {
      final repository = ref.read(savesRepositoryProvider);
      final collections = await repository.fetchHomeCollections();
      if (mounted) {
        setState(() {
          _collections = collections;
          if (collections.isNotEmpty) {
            _selectedCollectionId = collections.first.id;
            if (collections.first.lists.isNotEmpty) {
              _selectedListId = collections.first.lists.first.id;
            }
          }
        });
      }
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[ADD_NEW_LINK] Error loading collections: $e', e, stackTrace);
    }
  }

  Future<void> _extractMetadata() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      return;
    }

    // Validate URL format
    if (!_isValidUrl(url)) {
      setState(() {
        _linkMetadata = null;
      });
      return;
    }

    // Normalize URL before extracting metadata
    final normalizedUrl = _normalizeUrl(url);

    setState(() {
      _isExtractingMetadata = true;
    });

    try {
      final metadata = await LinkService.extractMetadata(normalizedUrl);
      if (mounted) {
        setState(() {
          _linkMetadata = metadata;
          _isExtractingMetadata = false;
          if (metadata.title != null && _titleController.text.isEmpty) {
            _titleController.text = metadata.title!;
          }
          if (metadata.description != null &&
              _descriptionController.text.isEmpty) {
            _descriptionController.text = metadata.description!;
          }
        });
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() {
          _isExtractingMetadata = false;
          _linkMetadata = null;
        });
        // Silently fail metadata extraction - not critical
        AppLogger.e('[ADD_NEW_LINK] Metadata extraction failed: $e', e);
      }
    }
  }

  bool get _isFormValid {
    return _urlController.text.trim().isNotEmpty &&
        _selectedCollectionId != null &&
        _selectedListId != null &&
        _urlError == null &&
        _collectionError == null &&
        _listError == null;
  }

  /// Normalizes a URL by adding https:// scheme if missing
  String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return trimmed;

    // If it already has a scheme, return as is
    if (trimmed.contains('://')) {
      return trimmed;
    }

    // Add https:// if missing
    return 'https://$trimmed';
  }

  /// Validates if a string is a valid URL (with or without scheme)
  bool _isValidUrl(String url) {
    if (url.trim().isEmpty) return false;

    // Try parsing with the original URL
    var uri = Uri.tryParse(url);
    if (uri != null && uri.hasScheme) {
      return true;
    }

    // Try parsing with https:// prepended
    final normalized = _normalizeUrl(url);
    uri = Uri.tryParse(normalized);
    return uri != null && uri.hasScheme && uri.host.isNotEmpty;
  }

  Future<void> _handleAdd() async {
    if (!_formKey.currentState!.validate() || !_isFormValid) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Normalize the URL before sending (add https:// if missing)
      final normalizedUrl = _normalizeUrl(_urlController.text.trim());

      await LinkService.addLink(
        url: normalizedUrl,
        collectionId: _selectedCollectionId!,
        listId: _selectedListId!,
        title: _titleController.text.trim().isNotEmpty
            ? _titleController.text.trim()
            : null,
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
        imageUrl: _linkMetadata?.imageUrl,
      );

      if (mounted) {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Link added successfully',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        // Clear form
        _urlController.clear();
        _titleController.clear();
        _descriptionController.clear();
        setState(() {
          _linkMetadata = null;
        });

        // Refresh collections to show new item
        ref.invalidate(mySavesControllerProvider);

        // Navigate back after a short delay
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) {
          NavigationService.goBack();
        }
      }
    } on HttpException catch (e) {
      if (mounted) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        HapticFeedback.heavyImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add link: ${e}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Custom App Bar
            _buildAppBar(),

            // Main Content
            Expanded(
              child: KeyboardAwareScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      // Title
                      const Text(
                        'Add New Link',
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: AppTheme.fontSizeHeadlineSmall,
                          fontWeight: AppTheme.fontWeightSemiBold,
                          color: AppTheme.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // URL Input Field
                      CustomInputField(
                        controller: _urlController,
                        label: 'URL',
                        placeholder: 'https://example.com',
                        keyboardType: TextInputType.url,
                        errorText: _urlError,
                        onChanged: (value) {
                          setState(() {
                            if (value.isEmpty) {
                              _urlError = 'URL is required';
                            } else if (!_isValidUrl(value)) {
                              _urlError = 'Please enter a valid URL';
                            } else {
                              _urlError = null;
                            }
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'URL is required';
                          }
                          if (!_isValidUrl(value)) {
                            return 'Please enter a valid URL';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Link Preview Section
                      if (_isExtractingMetadata)
                        _buildLoadingPreview()
                      else if (_linkMetadata != null)
                        _buildLinkPreview()
                      else if (_urlController.text.trim().isNotEmpty)
                        _buildEmptyPreview(),

                      const SizedBox(height: 24),

                      // Title Field (Optional)
                      CustomInputField(
                        controller: _titleController,
                        label: 'Title (Optional)',
                        placeholder: 'Enter title',
                        onChanged: (value) {},
                      ),

                      const SizedBox(height: 16),

                      // Description Field (Optional)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Description (Optional)',
                            style: TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 20 / 14,
                              color: Color(0xCC121212),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F8F8),
                              border: Border.all(
                                color: const Color(0xFFE7E7E7),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextFormField(
                              controller: _descriptionController,
                              maxLines: 3,
                              style: const TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                height: 24 / 16,
                                color: Color(0xFF121212),
                              ),
                              decoration: const InputDecoration(
                                hintText: 'Enter description',
                                hintStyle: TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  height: 24 / 16,
                                  color: Color(0x99121212),
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Collection Selector
                      _buildCollectionSelector(),

                      const SizedBox(height: 16),

                      // List Selector
                      if (_selectedCollectionId != null) _buildListSelector(),

                      const SizedBox(height: 32),

                      // Add Button
                      CustomButton(
                        text: 'Add Link',
                        onPressed:
                            _isLoading || !_isFormValid ? null : _handleAdd,
                        isLoading: _isLoading,
                      ),

                      SizedBox(
                          height: MediaQuery.of(context).padding.bottom + 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(activeIndex: 1),
    );
  }

  Widget _buildAppBar() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0x1A121212), // rgba(18, 18, 18, 0.1)
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Back arrow
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              NavigationService.goBack();
            },
            child: const Icon(
              Icons.chevron_left,
              size: 20,
              color: Color(0xFF121212),
            ),
          ),

          const SizedBox(width: 10),

          // Title
          const Expanded(
            child: Text(
              'Add New Link',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeTitleSmall,
                fontWeight: AppTheme.fontWeightSemiBold,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.grey100,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(
          color: AppTheme.grey300,
        ),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
          ),
          SizedBox(width: 12),
          Text(
            'Extracting link information...',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: AppTheme.fontSizeBodyMedium,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkPreview() {
    if (_linkMetadata == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.grey100,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(
          color: AppTheme.grey300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_linkMetadata!.imageUrl != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: _linkMetadata!.imageUrl!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: double.infinity,
                  height: 200,
                  color: AppTheme.grey100,
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (_linkMetadata!.title != null) ...[
            Text(
              _linkMetadata!.title!,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeTitleSmall,
                fontWeight: AppTheme.fontWeightSemiBold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_linkMetadata!.description != null) ...[
            Text(
              _linkMetadata!.description!,
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeBodyMedium,
                color: AppTheme.textSecondary,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.grey100,
        borderRadius: BorderRadius.circular(AppTheme.radiusSM),
        border: Border.all(
          color: AppTheme.grey300,
        ),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.link,
            size: 20,
            color: AppTheme.textTertiary,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Enter a valid URL to see preview',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeBodyMedium,
                color: AppTheme.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Collection',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: AppTheme.fontSizeBodyMedium,
            fontWeight: AppTheme.fontWeightMedium,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.grey100,
            border: Border.all(
              color: _collectionError != null
                  ? AppTheme.errorColor
                  : AppTheme.grey300,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCollectionId,
              isExpanded: true,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              icon: const Icon(
                Icons.arrow_drop_down,
                color: AppTheme.textPrimary,
              ),
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeBodyLarge,
                color: AppTheme.textPrimary,
              ),
              items: _collections.map((collection) {
                return DropdownMenuItem<String>(
                  value: collection.id,
                  child: Text(collection.title),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCollectionId = value;
                  _selectedListId = null; // Reset list selection
                  _collectionError = null;
                  if (value != null) {
                    final collection = _collections.firstWhere(
                      (c) => c.id == value,
                    );
                    if (collection.lists.isNotEmpty) {
                      _selectedListId = collection.lists.first.id;
                    }
                  }
                });
              },
            ),
          ),
        ),
        if (_collectionError != null) ...[
          const SizedBox(height: 4),
          Text(
            _collectionError!,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: AppTheme.fontSizeBodySmall,
              color: AppTheme.errorColor,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildListSelector() {
    final collection = _collections.firstWhere(
      (c) => c.id == _selectedCollectionId,
      orElse: () => _collections.first,
    );

    if (collection.lists.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'List',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: AppTheme.fontSizeBodyMedium,
              fontWeight: AppTheme.fontWeightMedium,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.grey100,
              borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              border: Border.all(
                color: AppTheme.grey300,
              ),
            ),
            child: const Text(
              'No lists available in this collection',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeBodyMedium,
                color: AppTheme.textTertiary,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'List',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: AppTheme.fontSizeBodyMedium,
            fontWeight: AppTheme.fontWeightMedium,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.grey100,
            border: Border.all(
              color:
                  _listError != null ? AppTheme.errorColor : AppTheme.grey300,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusSM),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedListId,
              isExpanded: true,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              icon: const Icon(
                Icons.arrow_drop_down,
                color: AppTheme.textPrimary,
              ),
              style: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: AppTheme.fontSizeBodyLarge,
                color: AppTheme.textPrimary,
              ),
              items: collection.lists.map((list) {
                return DropdownMenuItem<String>(
                  value: list.id,
                  child: Text(list.title),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedListId = value;
                  _listError = null;
                });
              },
            ),
          ),
        ),
        if (_listError != null) ...[
          const SizedBox(height: 4),
          Text(
            _listError!,
            style: const TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: AppTheme.fontSizeBodySmall,
              color: AppTheme.errorColor,
            ),
          ),
        ],
      ],
    );
  }
}

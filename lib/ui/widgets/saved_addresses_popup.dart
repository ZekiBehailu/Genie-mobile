import 'package:flutter/material.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/data/models/user_model.dart';
import 'package:genie_mobile/data/services/user_service.dart';
import 'package:genie_mobile/ui/widgets/add_address_popup.dart';
import 'package:genie_mobile/ui/widgets/delete_address_popup.dart';
import 'package:genie_mobile/ui/widgets/edit_address_popup.dart';

class SavedAddressesPopup extends StatefulWidget {
  const SavedAddressesPopup({
    super.key,
    this.userAddresses = const [],
  });
  final List<Address> userAddresses;

  @override
  State<SavedAddressesPopup> createState() => _SavedAddressesPopupState();
}

class _SavedAddressesPopupState extends State<SavedAddressesPopup> {
  late List<Address> addresses;
  String? _loadingAddressId; // Track which address is being updated

  @override
  void initState() {
    super.initState();
    // Initialize addresses from widget parameter
    addresses = List.from(widget.userAddresses);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 751,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          _buildDragHandle(),

          // Content
          Expanded(
            child: _buildContent(),
          ),

          // Home indicator
          _buildHomeIndicator(),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 6),
      child: Center(
        child: Container(
          width: 28,
          height: 3,
          decoration: BoxDecoration(
            color: const Color(0x33121212), // rgba(18, 18, 18, 0.2)
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Title
          _buildTitle(),

          const SizedBox(height: 24),

          // Address list
          Expanded(
            child: _buildAddressList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Saved addresses',
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 28 / 24, // line-height: 28px
        color: Color(0xFF121212),
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildAddressList() {
    return Column(
      children: [
        // Add new address button
        _buildAddNewAddressButton(),

        const SizedBox(height: 16),

        // Address cards
        Expanded(
          child: ListView.builder(
            itemCount: addresses.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildAddressCard(addresses[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddNewAddressButton() {
    return GestureDetector(
      onTap: _onAddAddress,
      child: Container(
        width: double.infinity,
        height: 56,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            // Plus icon
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFF121212),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Icon(
                Icons.add,
                size: 16,
                color: Color(0xFF121212),
              ),
            ),

            const SizedBox(width: 12),

            // Text
            const Text(
              'Add new address',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w500,
                height: 24 / 16, // line-height: 24px
                color: Color(0xFF121212),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressCard(Address address) {
    return Container(
      width: double.infinity,
      height: 128,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Left section - Address info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  address.title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 24 / 16, // line-height: 24px
                    color: Color(0xFF121212),
                  ),
                ),

                const SizedBox(height: 8),

                // Address details
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.address,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 20 / 14, // line-height: 20px
                        color: Color(0xCC121212), // rgba(18, 18, 18, 0.8)
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (address.additionalInfo.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        address.additionalInfo,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 20 / 14,
                          color: Color(0xCC121212),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      '${address.city}${address.state.isNotEmpty ? ', ${address.state}' : ''} ${address.zipCode}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 20 / 14,
                        color: Color(0xCC121212),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Right section - Radio button and action buttons
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Radio button
              _buildRadioButton(address),

              // Action buttons
              _buildActionButtons(address),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRadioButton(Address address) {
    // Check if this address is currently being updated
    final isLoading = _loadingAddressId == address.id;

    return GestureDetector(
      onTap: isLoading || address.isDefault
          ? null
          : () => _onSelectDefault(address),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          border: Border.all(
            color: address.isDefault
                ? const Color(0xFF7D54E3)
                : const Color(0xFF121212),
          ),
          borderRadius: BorderRadius.circular(100),
        ),
        child: isLoading
            ? const Padding(
                padding: EdgeInsets.all(3),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7D54E3)),
                ),
              )
            : address.isDefault
                ? Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7D54E3),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  )
                : null,
      ),
    );
  }

  Widget _buildActionButtons(Address address) {
    return Row(
      children: [
        // Edit button
        _buildActionButton(
          text: 'Edit',
          onTap: () => _onEditAddress(address),
        ),

        const SizedBox(width: 5),

        // Delete button
        _buildActionButton(
          text: 'Delete',
          onTap: () => _onDeleteAddress(address),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String text,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F3F3),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 16 / 12, // line-height: 16px
            color: Color(0xFF121212),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeIndicator() {
    return SizedBox(
      width: double.infinity,
      height: 34,
      child: Center(
        child: Container(
          width: 134,
          height: 5,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  // Action handlers
  Future<void> _onAddAddress() async {
    final result = await showModalBottomSheet<List<Address>>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const AddAddressPopup(),
    );

    // If addresses were returned, update the list
    if (result != null && mounted) {
      setState(() {
        addresses = result;
      });
    }
  }

  Future<void> _onEditAddress(Address address) async {
    final result = await showModalBottomSheet<List<Address>>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => EditAddressPopup(address: address),
    );

    // If addresses were returned, update the list
    if (result != null && mounted) {
      setState(() {
        addresses = result;
      });
    }
  }

  Future<void> _onDeleteAddress(Address address) async {
    final result = await showModalBottomSheet<List<Address>>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DeleteAddressPopup(address: address),
    );

    // If addresses were returned, update the list
    if (result != null && mounted) {
      setState(() {
        addresses = result;
      });
    }
  }

  Future<void> _onSelectDefault(Address address) async {
    // Set loading state for this specific address
    setState(() {
      _loadingAddressId = address.id;
    });

    try {
      // Call the set default address API
      final updatedUser = await UserService.setDefaultAddress(address.id);

      if (updatedUser == null) {
        throw Exception('Failed to set default address');
      }

      if (mounted) {
        // Update addresses list with API response
        setState(() {
          addresses = updatedUser.addresses;
          _loadingAddressId = null;
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${address.title} set as default address.',
                    style: const TextStyle(fontSize: 14),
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
      }
    } on HttpException catch (e) {
      // Handle specific HTTP exceptions from our user service
      AppLogger.e('[SAVED_ADDRESSES_POPUP] HTTP Exception: ${e.message}', e);

      if (mounted) {
        setState(() {
          _loadingAddressId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    e.message,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e, stackTrace) {
      // Handle any other exceptions
      AppLogger.e(
          '[SAVED_ADDRESSES_POPUP] Unexpected error: $e', e, stackTrace,);

      if (mounted) {
        setState(() {
          _loadingAddressId = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Failed to update default address. Please try again.',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      // Process completed
    }
  }
}

import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../data/models/user_model.dart';
import '../../data/services/user_service.dart';

class DeleteAddressPopup extends StatefulWidget {
  final Address address;

  const DeleteAddressPopup({
    super.key,
    required this.address,
  });

  @override
  State<DeleteAddressPopup> createState() => _DeleteAddressPopupState();
}

class _DeleteAddressPopupState extends State<DeleteAddressPopup> {
  bool _isLoading = false;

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

          // Main content
          Expanded(
            child: _buildMainContent(),
          ),

          const SizedBox(height: 20),

          // Buttons
          _buildButtons(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Warning icon
        _buildWarningIcon(),

        const SizedBox(height: 16),

        // Title and subtitle
        _buildTextContent(),
      ],
    );
  }

  Widget _buildWarningIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0x1AE30808), // rgba(227, 8, 8, 0.1)
        borderRadius: BorderRadius.circular(100),
      ),
      child: const Center(
        child: Icon(
          Icons.cancel_outlined,
          size: 20,
          color: Color(0xFFE30808),
        ),
      ),
    );
  }

  Widget _buildTextContent() {
    return Column(
      children: [
        // Title
        const Text(
          'Delete Address?',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 24,
            fontWeight: FontWeight.w600,
            height: 28 / 24, // line-height: 28px
            color: Color(0xFF121212),
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 8),

        // Subtitle
        const Text(
          'Deleting your address is permanent',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 20 / 14, // line-height: 20px
            color: Color(0xCC121212), // rgba(18, 18, 18, 0.8)
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildButtons() {
    return Column(
      children: [
        // Cancel button
        _buildCancelButton(),

        const SizedBox(height: 10),

        // Delete button
        _buildDeleteButton(),
      ],
    );
  }

  Widget _buildCancelButton() {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _onCancel,
          child: const Center(
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 24 / 18, // line-height: 24px
                color: Color(0xFF121212),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFE30808),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000), // rgba(0, 0, 0, 0.05)
            offset: Offset(0, 5),
            blurRadius: 15,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _isLoading ? null : _onDeleteAddress,
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Delete',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 24 / 18, // line-height: 24px
                      color: Colors.white,
                    ),
                  ),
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

  void _onDeleteAddress() async {
    setState(() {
      _isLoading = true;
    });

    try {
      print('🚀 Starting address deletion...');
      print('📍 Deleting address: ${widget.address.title}');

      // Call the delete address API
      final updatedUser =
          await UserService.deleteUserAddress(widget.address.id);

      if (updatedUser == null) {
        throw Exception('Failed to delete address');
      }

      print('✅ Address deleted successfully!');
      print(
          '📍 User now has ${updatedUser.addresses.length} addresses remaining');

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Address "${widget.address.title}" deleted successfully.',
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

        print('🎉 Success! Returning updated addresses list...');

        // Wait a moment for user to see the success message
        await Future.delayed(const Duration(milliseconds: 500));

        // Navigate back and pass updated addresses
        if (mounted) {
          Navigator.of(context).pop(updatedUser.addresses);
        }
      }
    } on HttpException catch (e) {
      // Handle specific HTTP exceptions from our user service
      print('❌ HTTP Exception: ${e.toString()}');

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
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
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      // Handle any other exceptions
      print('❌ Unexpected error: ${e.toString()}');

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Failed to delete address. Please try again.',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        print('✅ Address deletion process completed!');
      }
    }
  }

  void _onCancel() {
    print('❌ Address deletion cancelled by user');
    Navigator.of(context).pop(null);
  }
}

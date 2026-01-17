import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../data/models/user_model.dart';
import '../../data/services/user_service.dart';

class EditAddressPopup extends StatefulWidget {
  final Address address;

  const EditAddressPopup({
    super.key,
    required this.address,
  });

  @override
  State<EditAddressPopup> createState() => _EditAddressPopupState();
}

class _EditAddressPopupState extends State<EditAddressPopup> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _addressController = TextEditingController();
  final _additionalInfoController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController();

  bool _isLoading = false;
  bool _isDefault = false;
  String _selectedTitle = 'Home';

  @override
  void initState() {
    super.initState();
    _populateFields();
  }

  void _populateFields() {
    _selectedTitle = widget.address.title;
    _titleController.text = widget.address.title;
    _addressController.text = widget.address.address;
    _additionalInfoController.text = widget.address.additionalInfo;
    _zipCodeController.text = widget.address.zipCode;
    _cityController.text = widget.address.city;
    _stateController.text = widget.address.state;
    _countryController.text = widget.address.country;
    _isDefault = widget.address.isDefault;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _addressController.dispose();
    _additionalInfoController.dispose();
    _zipCodeController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    super.dispose();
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
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 20),

            // Header
            _buildHeader(),

            const SizedBox(height: 24),

            // Form fields
            Expanded(
              child: _buildFormFields(),
            ),

            const SizedBox(height: 20),

            // Buttons
            _buildButtons(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Title
        const Text(
          'Edit address',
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
          'Please enter your address details',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 20 / 14, // line-height: 20px
            color: Color(0x99121212), // rgba(18, 18, 18, 0.6)
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFormFields() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Title field
          _buildInputField(
            label: 'Title',
            placeholder: 'Home',
            controller: _titleController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Title is required';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Address field
          _buildInputField(
            label: 'Address',
            placeholder: 'Address',
            controller: _addressController,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Address is required';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Additional address field
          _buildInputField(
            label: 'Address (Additional information)',
            placeholder: 'Address (Additional information)',
            controller: _additionalInfoController,
          ),

          const SizedBox(height: 16),

          // Zip and City row
          Row(
            children: [
              // Zip field
              Expanded(
                child: _buildInputField(
                  label: 'Zip / Postal code',
                  placeholder: 'Postal code',
                  controller: _zipCodeController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Zip code is required';
                    }
                    return null;
                  },
                ),
              ),

              const SizedBox(width: 8),

              // City field
              Expanded(
                child: _buildInputField(
                  label: 'City',
                  placeholder: 'City',
                  controller: _cityController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'City is required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // State and Country row
          Row(
            children: [
              // State field
              Expanded(
                child: _buildInputField(
                  label: 'State / Province',
                  placeholder: 'State',
                  controller: _stateController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'State is required';
                    }
                    return null;
                  },
                ),
              ),

              const SizedBox(width: 8),

              // Country field
              Expanded(
                child: _buildInputField(
                  label: 'Country',
                  placeholder: 'Country',
                  controller: _countryController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Country is required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String placeholder,
    required TextEditingController controller,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 20 / 14, // line-height: 20px
            color: Color(0xCC121212), // rgba(18, 18, 18, 0.8)
          ),
        ),

        const SizedBox(height: 8),

        // Input field
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            border: Border.all(
              color: const Color(0xFFE7E7E7),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 24 / 16, // line-height: 24px
              color: Color(0xFF121212),
            ),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
                color: Color(0x99121212), // rgba(18, 18, 18, 0.6)
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildButtons() {
    return Column(
      children: [
        // Save button
        _buildSaveButton(),

        const SizedBox(height: 10),

        // Cancel button
        _buildCancelButton(),
      ],
    );
  }

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF7D54E3),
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
          onTap: _isLoading ? null : _onSaveAddress,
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
                    'Save',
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

  void _onSaveAddress() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Close keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      print('🚀 Starting address update...');

      // Call the update address API
      final updatedUser = await UserService.updateUserAddress(
        addressId: widget.address.id,
        title: _selectedTitle,
        address: _addressController.text.trim(),
        additionalInfo: _additionalInfoController.text.trim(),
        zipCode: _zipCodeController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        country: _countryController.text.trim(),
        isDefault: _isDefault,
      );

      if (updatedUser == null) {
        throw Exception('Failed to update address');
      }

      print('✅ Address updated successfully!');
      print('📍 User now has ${updatedUser.addresses.length} addresses');

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Address updated successfully.',
                    style: TextStyle(fontSize: 14),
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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Failed to update address. Please try again.',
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
        setState(() {
          _isLoading = false;
        });
        print('✅ Address update process completed!');
      }
    }
  }

  void _onCancel() {
    Navigator.of(context).pop();
  }
}

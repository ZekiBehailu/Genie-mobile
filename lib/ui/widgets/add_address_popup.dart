import 'package:flutter/material.dart';

import '../../core/errors.dart';
import '../../data/services/user_service.dart';
import 'custom_input_field.dart';
import 'custom_button.dart';

class AddAddressPopup extends StatefulWidget {
  const AddAddressPopup({super.key});

  @override
  State<AddAddressPopup> createState() => _AddAddressPopupState();
}

class _AddAddressPopupState extends State<AddAddressPopup>
    with SingleTickerProviderStateMixin {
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

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<String> _titleOptions = ['Home', 'Work', 'Other'];

  @override
  void initState() {
    super.initState();
    _titleController.text = _selectedTitle;

    // Setup animation
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _animationController.forward();

    // Auto-focus first editable field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(FocusNode());
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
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
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Drag handle
              _buildDragHandle(),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),

                        // Title
                        _buildTitle(),

                        const SizedBox(height: 24),

                        // Title dropdown
                        _buildTitleDropdown(),

                        const SizedBox(height: 16),

                        // Address field
                        CustomInputField(
                          label: 'Address',
                          placeholder: 'Enter your address',
                          controller: _addressController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Address is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Additional info field (optional)
                        CustomInputField(
                          label: 'Additional Info',
                          placeholder: 'Apt, Suite, Unit, etc. (Optional)',
                          controller: _additionalInfoController,
                        ),

                        const SizedBox(height: 16),

                        // Zip code field
                        CustomInputField(
                          label: 'Zip Code',
                          placeholder: 'Enter zip code',
                          controller: _zipCodeController,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Zip code is required';
                            }
                            if (value.length < 3) {
                              return 'Please enter a valid zip code';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // City field
                        CustomInputField(
                          label: 'City',
                          placeholder: 'Enter city',
                          controller: _cityController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'City is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // State field
                        CustomInputField(
                          label: 'State',
                          placeholder: 'Enter state',
                          controller: _stateController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'State is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        // Country field
                        CustomInputField(
                          label: 'Country',
                          placeholder: 'Enter country',
                          controller: _countryController,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Country is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 24),

                        // Set as default toggle
                        _buildDefaultToggle(),

                        const SizedBox(height: 100), // Space for button
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom section with save button
              _buildBottomSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 12),
      child: Center(
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Add New Address',
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 28 / 24,
        color: Color(0xFF121212),
      ),
    );
  }

  Widget _buildTitleDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Title',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF121212),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE0E0E0)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedTitle,
              isExpanded: true,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              icon: const Icon(Icons.keyboard_arrow_down),
              items: _titleOptions.map((String title) {
                return DropdownMenuItem<String>(
                  value: title,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF121212),
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedTitle = newValue;
                    _titleController.text = newValue;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultToggle() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set as default address',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF121212),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Use this address as your default delivery location',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: _isDefault,
          onChanged: _isLoading
              ? null
              : (value) {
                  setState(() {
                    _isDefault = value;
                  });
                },
          activeThumbColor: const Color(0xFF6C63FF),
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          CustomButton(
            text: _isLoading ? 'Saving...' : 'Save Address',
            onPressed: _isLoading ? null : _handleSave,
          ),
          const SizedBox(height: 20),
          _buildHomeIndicator(),
        ],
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

  Future<void> _handleSave() async {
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
      print('🚀 Starting address creation...');

      // Call the add address API
      final updatedUser = await UserService.addUserAddress(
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
        throw Exception('Failed to add address');
      }

      print('✅ Address added successfully!');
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
                    'Address added successfully.',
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
        await Future<void>.delayed(const Duration(milliseconds: 500));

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
                    'Failed to add address. Please try again.',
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
        print('✅ Address creation process completed!');
      }
    }
  }
}

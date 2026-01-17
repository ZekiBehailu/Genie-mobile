import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/product_service.dart';
import '../../../core/errors.dart';
import '../../../core/theme.dart';
import '../../../ui/widgets/custom_input_field.dart';
import '../../../ui/widgets/custom_button.dart';
import '../../../ui/widgets/keyboard_aware_scroll_view.dart';

/// Show the add affiliate UTMs modal bottom sheet
Future<void> showAddAffiliateUTMsModal(
  BuildContext context, {
  required String productId,
  required VoidCallback onSaved,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (_) => AddAffiliateUTMsModal(
      productId: productId,
      onSaved: onSaved,
    ),
  );
}

class AddAffiliateUTMsModal extends ConsumerStatefulWidget {
  final String productId;
  final VoidCallback onSaved;

  const AddAffiliateUTMsModal({
    super.key,
    required this.productId,
    required this.onSaved,
  });

  @override
  ConsumerState<AddAffiliateUTMsModal> createState() => _AddAffiliateUTMsModalState();
}

class _AddAffiliateUTMsModalState extends ConsumerState<AddAffiliateUTMsModal> {
  final _formKey = GlobalKey<FormState>();
  final _utmSourceController = TextEditingController();
  final _utmMediumController = TextEditingController();
  final _utmCampaignController = TextEditingController();
  final _utmTermController = TextEditingController();
  final _utmContentController = TextEditingController();

  bool _isLoading = false;
  String? _utmSourceError;

  @override
  void dispose() {
    _utmSourceController.dispose();
    _utmMediumController.dispose();
    _utmCampaignController.dispose();
    _utmTermController.dispose();
    _utmContentController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _utmSourceController.text.isNotEmpty && _utmSourceError == null;
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate() || !_isFormValid) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ProductService.addAffiliateUTMs(
        productId: widget.productId,
        utmSource: _utmSourceController.text.trim(),
        utmMedium: _utmMediumController.text.trim().isNotEmpty
            ? _utmMediumController.text.trim()
            : null,
        utmCampaign: _utmCampaignController.text.trim().isNotEmpty
            ? _utmCampaignController.text.trim()
            : null,
        utmTerm: _utmTermController.text.trim().isNotEmpty
            ? _utmTermController.text.trim()
            : null,
        utmContent: _utmContentController.text.trim().isNotEmpty
            ? _utmContentController.text.trim()
            : null,
      );

      if (mounted) {
        Navigator.of(context).pop();
        widget.onSaved();
      }
    } on HttpException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to add affiliate UTMs: ${e.toString()}'),
            backgroundColor: Colors.red,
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
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final sheetHeight = (screenHeight * 0.85).clamp(400.0, 751.0);

    return Container(
      height: sheetHeight,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: _formKey,
            child: KeyboardAwareScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),

                  // Drag handle
                  Center(
                    child: Container(
                      width: 32,
                      height: 6,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            width: 3,
                            color: const Color(0xFF121212).withOpacity(0.2),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Title
                  const Text(
                    'Add Affiliate UTMs',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: AppTheme.fontSizeHeadlineSmall,
                      fontWeight: AppTheme.fontWeightSemiBold,
                      color: AppTheme.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Add UTM parameters to track affiliate links',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: AppTheme.fontSizeBodyMedium,
                      color: AppTheme.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // UTM Source (Required)
                  CustomInputField(
                    controller: _utmSourceController,
                    label: 'UTM Source *',
                    placeholder: 'e.g., google, facebook',
                    errorText: _utmSourceError,
                    onChanged: (value) {
                      setState(() {
                        if (value.isEmpty) {
                          _utmSourceError = 'UTM Source is required';
                        } else {
                          _utmSourceError = null;
                        }
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'UTM Source is required';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // UTM Medium (Optional)
                  CustomInputField(
                    controller: _utmMediumController,
                    label: 'UTM Medium (Optional)',
                    placeholder: 'e.g., cpc, email',
                    onChanged: (value) {},
                  ),

                  const SizedBox(height: 16),

                  // UTM Campaign (Optional)
                  CustomInputField(
                    controller: _utmCampaignController,
                    label: 'UTM Campaign (Optional)',
                    placeholder: 'e.g., summer_sale',
                    onChanged: (value) {},
                  ),

                  const SizedBox(height: 16),

                  // UTM Term (Optional)
                  CustomInputField(
                    controller: _utmTermController,
                    label: 'UTM Term (Optional)',
                    placeholder: 'e.g., running shoes',
                    onChanged: (value) {},
                  ),

                  const SizedBox(height: 16),

                  // UTM Content (Optional)
                  CustomInputField(
                    controller: _utmContentController,
                    label: 'UTM Content (Optional)',
                    placeholder: 'e.g., logolink, textlink',
                    onChanged: (value) {},
                  ),

                  const SizedBox(height: 32),

                  // Save Button
                  CustomButton(
                    text: 'Save UTMs',
                    onPressed: _isLoading || !_isFormValid ? null : _handleSave,
                    isLoading: _isLoading,
                  ),

                  SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


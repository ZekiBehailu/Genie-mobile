/// Privacy Selector Widget
/// 
/// Implements the exact Figma design with:
/// - Privacy label row with settings icon and chevron
/// - Three toggle switches (radio group behavior)
/// - Only one toggle can be active at a time
/// - Selected privacy updates the subtitle in label row

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum PrivacyOption {
  public,
  private,
  meOnly;

  String get label => switch (this) {
    PrivacyOption.public => 'Public list',
    PrivacyOption.private => 'Private',
    PrivacyOption.meOnly => 'Me Only',
  };

  String get subtitle => switch (this) {
    PrivacyOption.public => 'Visible for everyone',
    PrivacyOption.private => 'Only visible to users with a direct link',
    PrivacyOption.meOnly => "I'm the only one who can see this collection",
  };

  String get value => switch (this) {
    PrivacyOption.public => 'Public',
    PrivacyOption.private => 'Private',
    PrivacyOption.meOnly => 'Me Only',
  };
}

class PrivacySelector extends StatefulWidget {
  final Function(String)? onChanged;
  final PrivacyOption initialOption;

  const PrivacySelector({
    super.key,
    this.onChanged,
    this.initialOption = PrivacyOption.private,
  });

  @override
  State<PrivacySelector> createState() => _PrivacySelectorState();
}

class _PrivacySelectorState extends State<PrivacySelector> {
  late PrivacyOption _selectedPrivacy;

  String get _privacySubtitle {
    // Show static hint text as per Figma CSS
    return 'Public, Private, Me Only';
  }

  @override
  void initState() {
    super.initState();
    _selectedPrivacy = widget.initialOption;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onChanged?.call(_selectedPrivacy.value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Privacy label row
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
          },
          child: Container(
            width: 343,
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Row(
              children: [
                // Settings icon
                const Icon(
                  Icons.settings_outlined,
                  size: 20,
                  color: Color(0xFF121212),
                ),
                
                const SizedBox(width: 8),
                
                // Privacy text section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Privacy',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 20 / 14, // line-height: 20px
                          color: Color(0xFF121212),
                        ),
                      ),
                      Text(
                        _privacySubtitle,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 16 / 12, // line-height: 16px
                          color: Color.fromRGBO(18, 18, 18, 0.8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                // Chevron up icon (rotated)
                Transform.rotate(
                  angle: -3.14159, // 180 degrees rotation
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    size: 20,
                    color: Color(0xFF121212),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Divider
        Container(
          width: 343,
          height: 1,
          color: const Color.fromRGBO(18, 18, 18, 0.1),
        ),
        
        const SizedBox(height: 12),
        
        // Toggle rows
        Column(
          children: [
            _buildToggleRow(
              option: PrivacyOption.public,
              title: 'Public list',
              subtitle: 'Visible for everyone',
            ),
            _buildToggleRow(
              option: PrivacyOption.private,
              title: 'Private',
              subtitle: 'Only visible to users with a direct link',
            ),
            _buildToggleRow(
              option: PrivacyOption.meOnly,
              title: 'Me Only',
              subtitle: "I'm the only one who can see this collection",
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToggleRow({
    required PrivacyOption option,
    required String title,
    required String subtitle,
  }) {
    final isSelected = _selectedPrivacy == option;
    
    return Column(
      children: [
        Container(
          width: 343,
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Text section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 20 / 14, // line-height: 20px
                        color: Color(0xFF121212),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        height: 16 / 12, // line-height: 16px
                        color: Color.fromRGBO(18, 18, 18, 0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 28),
              
              // Toggle switch
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedPrivacy = option;
                  });
                  widget.onChanged?.call(option.value);
                },
                child: Container(
                  width: 44,
                  height: 24,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF7D54E3)
                        : const Color(0xFFE7E7E7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        left: isSelected ? 22 : 2,
                        top: 2,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Divider (except for last row)
        if (option != PrivacyOption.meOnly)
          Container(
            width: 343,
            height: 1,
            margin: const EdgeInsets.only(top: 12),
            color: const Color(0xFFE7E7E7),
          ),
      ],
    );
  }

  String get selectedPrivacy => _selectedPrivacy.value;
}

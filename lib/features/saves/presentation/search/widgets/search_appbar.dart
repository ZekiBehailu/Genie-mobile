/// Search App Bar Widget
///
/// Implements the exact Figma design with:
/// - Purple glow ellipse background
/// - Frosted glass effect
/// - Search input field with magnifier icon
/// - Cancel button on the right

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SearchAppBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onCancel;

  const SearchAppBar({
    super.key,
    required this.controller,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0x1A121212), // rgba(18, 18, 18, 0.1)
            width: 0.5,
          ),
        ),
      ),
      child: Stack(
        children: [
          // Blurred purple ellipse background
          Positioned(
            top: -37,
            left: 0,
            right: 0,
            child: Container(
              height: 81,
              decoration: BoxDecoration(
                color: const Color(0xFF7D54E3),
                borderRadius: BorderRadius.circular(375 / 2),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF7D54E3).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(375 / 2),
                  ),
                ),
              ),
            ),
          ),

          // Frosted glass layer
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7FC).withOpacity(0.6),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 82.4, sigmaY: 82.4),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F7FC).withOpacity(0.6),
                  ),
                ),
              ),
            ),
          ),

          // Search bar content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                // Search input field
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
                      border: Border.all(
                        color: const Color(0xFFE7E7E7),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),

                        // Search icon
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color:
                                  const Color(0x99000000), // rgba(0, 0, 0, 0.6)
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.search,
                            size: 16,
                            color: Color(0x99000000),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Text field
                        Expanded(
                          child: TextField(
                            controller: controller,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              height: 24 / 16, // line-height: 24px
                              color: Color(0xFF121212),
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Find',
                              hintStyle: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                height: 24 / 16,
                                color: Color(0x99000000), // rgba(0, 0, 0, 0.6)
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.deny(RegExp(r'^\s+')),
                            ],
                            onSubmitted: (value) {
                              // Trigger search on submit
                              FocusScope.of(context).unfocus();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Cancel button
                GestureDetector(
                  onTap: onCancel,
                  child: Container(
                    height: 40,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: const Center(
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 20 / 14, // line-height: 20px
                          color: Color(0x99121212), // rgba(18, 18, 18, 0.6)
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

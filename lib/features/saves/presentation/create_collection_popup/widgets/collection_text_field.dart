/// Collection Text Field Widget
/// 
/// Implements the exact Figma design with:
/// - "Folder name" label (Body 3, rgba(18,18,18,0.8))
/// - Text input field with light gray background
/// - Placeholder text styling
/// - Proper border and focus states

import 'package:flutter/material.dart';

class CollectionTextField extends StatefulWidget {
  final Function(String)? onChanged;
  final String? initialValue;

  const CollectionTextField({
    super.key,
    this.onChanged,
    this.initialValue,
  });

  @override
  State<CollectionTextField> createState() => _CollectionTextFieldState();
}

class _CollectionTextFieldState extends State<CollectionTextField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialValue ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        const Text(
          'Folder name',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 20 / 14, // line-height: 20px
            color: Color.fromRGBO(18, 18, 18, 0.8),
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Text field
        Container(
          width: 343,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0xFFF8F8F8),
            border: Border.all(
              color: const Color(0xFFE7E7E7),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: _controller,
            onChanged: (value) => widget.onChanged?.call(value),
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w400,
              height: 24 / 16, // line-height: 24px
              color: Color(0xFF121212),
            ),
            decoration: InputDecoration(
              hintText: 'Wedding',
              hintStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
                color: Color.fromRGBO(18, 18, 18, 0.6),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  String get value => _controller.text;
}


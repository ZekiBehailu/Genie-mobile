import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CollectionDeleteConfirmation extends StatefulWidget {
  final VoidCallback onCancel;
  final Future<void> Function() onConfirmDelete;

  const CollectionDeleteConfirmation({
    super.key,
    required this.onCancel,
    required this.onConfirmDelete,
  });

  @override
  State<CollectionDeleteConfirmation> createState() =>
      _CollectionDeleteConfirmationState();
}

class _CollectionDeleteConfirmationState
    extends State<CollectionDeleteConfirmation> {
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) {
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ),
        );

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slideAnimation,
            child: child,
          ),
        );
      },
      child: _buildSheet(context),
    );
  }

  Widget _buildSheet(BuildContext context) {
    return Container(
      key: const ValueKey('collection-delete-confirmation'),
      height: 751,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHandle(),
                  const SizedBox(height: 20),
                  _buildMainContent(),
                ],
              ),
            ),
            _buildButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHandle() {
    return Container(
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
    );
  }

  Widget _buildMainContent() {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildIcon(),
            const SizedBox(height: 24),
            _buildTitle(),
            const SizedBox(height: 8),
            _buildSubtitle(),
            const SizedBox(height: 24),
            _buildIllustration(),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0x1AE30808),
        borderRadius: BorderRadius.circular(100),
      ),
      child: const Center(
        child: Icon(
          Icons.delete_outline,
          size: 24,
          color: Color(0xFFE30808),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Delete collection?',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 28 / 24,
        color: Color(0xFF121212),
      ),
    );
  }

  Widget _buildSubtitle() {
    return const SizedBox(
      width: 343,
      child: Text(
        'Deleting your collection will also permanently delete all lists and products from the collection',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 20 / 14,
          color: Color.fromRGBO(18, 18, 18, 0.8),
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    return SizedBox(
      width: 258,
      height: 96,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          _buildCard(angle: -15 * math.pi / 180, offset: const Offset(-52, 8)),
          _buildCard(angle: 0, offset: Offset.zero),
          _buildCard(angle: 15 * math.pi / 180, offset: const Offset(52, 8)),
        ],
      ),
    );
  }

  Widget _buildCard({required double angle, required Offset offset}) {
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          width: 100,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFEBE8F7),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white, width: 1),
          ),
          child: Center(
            child: Icon(
              Icons.list_outlined,
              size: 24,
              color: const Color(0xFFA285EB),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCancelButton(),
          const SizedBox(height: 10),
          _buildDeleteButton(),
          const SizedBox(height: 12),
          _buildHomeIndicator(),
        ],
      ),
    );
  }

  Widget _buildCancelButton() {
    return GestureDetector(
      onTap: _isDeleting
          ? null
          : () {
              HapticFeedback.lightImpact();
              widget.onCancel();
            },
      child: Container(
        width: 343,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F3F3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'Cancel',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 24 / 18,
              color: Color(0xFF121212),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return GestureDetector(
      onTap: _isDeleting
          ? null
          : () async {
              HapticFeedback.mediumImpact();
              setState(() {
                _isDeleting = true;
              });

              try {
                await widget.onConfirmDelete();
              } finally {
                if (mounted) {
                  setState(() {
                    _isDeleting = false;
                  });
                }
              }
            },
      child: Container(
        width: 343,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFE30808),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.05),
              offset: Offset(0, 5),
              blurRadius: 15,
            ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: _isDeleting
                ? const SizedBox(
                    key: ValueKey('loader'),
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Delete',
                    key: ValueKey('delete-text'),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      height: 24 / 18,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeIndicator() {
    return Container(
      width: 134,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(100),
      ),
    );
  }
}

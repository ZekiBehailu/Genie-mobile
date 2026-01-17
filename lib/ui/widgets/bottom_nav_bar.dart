import 'package:flutter/material.dart';
import '../../core/navigation_service.dart';

class BottomNavBar extends StatelessWidget {
  final int activeIndex;

  const BottomNavBar({
    super.key,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94, // 60px nav + 34px home indicator
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0x1A000000), // rgba(0, 0, 0, 0.1)
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000), // rgba(0, 0, 0, 0.1)
            offset: Offset(0, -5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          // Navigation tabs
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(
                  icon: Icons.bookmark_border,
                  label: 'My Saves',
                  index: 0,
                  onTap: () => _handleNavTap(context, 0),
                ),
                _buildNavItem(
                  icon: Icons.add,
                  label: 'Add new link',
                  index: 1,
                  onTap: () => _handleNavTap(context, 1),
                ),
                _buildNavItem(
                  icon: Icons.person_outline,
                  label: 'Profile',
                  index: 2,
                  onTap: () => _handleNavTap(context, 2),
                ),
              ],
            ),
          ),

          // Home indicator
          _buildHomeIndicator(),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required VoidCallback onTap,
  }) {
    final isActive = index == activeIndex;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color:
                      isActive ? const Color(0xFFF8F7FC) : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: isActive
                      ? const Color(0xFF7D54E3)
                      : const Color(0xCC121212),
                ),
              ),

              const SizedBox(height: 4),

              // Label
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                  height: 16 / 12, // line-height: 16px
                  color: isActive
                      ? const Color(0xFF121212)
                      : const Color(0xCC121212),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeIndicator() {
    return SizedBox(
      height: 34,
      width: double.infinity,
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

  void _handleNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        // Navigate to My Saves
        NavigationService.navigateTo(AppRoutes.saves);
        break;
      case 1:
        NavigationService.navigateTo(AppRoutes.addNewLink);
        break;
      case 2:
        // Navigate to Profile/Settings
        NavigationService.navigateTo(AppRoutes.settings);
        break;
    }
  }
}

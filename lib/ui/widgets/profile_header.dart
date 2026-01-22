import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:genie_mobile/data/models/user_model.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    this.user,
    this.onChangePhoto,
  });
  final UserModel? user;
  final VoidCallback? onChangePhoto;

  @override
  Widget build(BuildContext context) {
    // Show loading state if user is null
    if (user == null) {
      return _buildLoadingSkeleton();
    }

    return Row(
      children: [
        // Avatar
        Container(
          width: 73,
          height: 73,
          decoration: BoxDecoration(
            color: const Color(0xFFFABD16), // Fallback color
            borderRadius: BorderRadius.circular(100),
          ),
          child: user!.avatar.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: CachedNetworkImage(
                    imageUrl: 'https://api.heygenie.com/${user!.avatar}',
                    width: 73,
                    height: 73,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => ColoredBox(
                      color: const Color(0xFFFABD16).withValues(alpha:0.3),
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) {
                      return _buildAvatarFallback();
                    },
                  ),
                )
              : _buildAvatarFallback(),
        ),

        const SizedBox(width: 12),

        // User info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name and username
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user!.fullName,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 20 / 14, // line-height: 20px
                      color: Color(0xFF121212),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    user!.displayUsername,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      height: 16 / 12, // line-height: 16px
                      color: Color(0xCC121212), // rgba(18, 18, 18, 0.8)
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Change photo link
              GestureDetector(
                onTap: onChangePhoto ?? _handleChangePhoto,
                child: const Text(
                  'Change user photo',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    height: 24 / 16, // line-height: 24px
                    decoration: TextDecoration.underline,
                    color: Color(0xFF1675FA),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarFallback() {
    return Container(
      width: 73,
      height: 73,
      decoration: BoxDecoration(
        color: const Color(0xFFFABD16),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Center(
        child: Text(
          user?.initials ?? 'U',
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Row(
      children: [
        // Avatar skeleton
        Container(
          width: 73,
          height: 73,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F3),
            borderRadius: BorderRadius.circular(100),
          ),
        ),

        const SizedBox(width: 12),

        // User info skeleton
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name skeleton
              Container(
                width: 120,
                height: 14,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              const SizedBox(height: 8),

              // Username skeleton
              Container(
                width: 80,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              const SizedBox(height: 10),

              // Change photo skeleton
              Container(
                width: 140,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F3),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleChangePhoto() {
    // Default handler for changing user photo
    // Handle change user photo action
  }
}

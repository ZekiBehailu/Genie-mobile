import 'package:flutter/material.dart';
import '../../core/asset_helper.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 343,
      height: 565,
      child: Stack(
        children: [
          // Product images positioned exactly as per Figma
          _buildProductImage(
            left: 0,
            top: 0,
            width: 166,
            height: 134,
            borderRadius: 10,
            imagePath: 'assets/sample_bedroom.png',
          ),
          _buildProductImage(
            left: 178,
            top: 0,
            width: 165,
            height: 196,
            borderRadius: 16,
            imagePath: 'assets/sample_jacket.png',
          ),
          _buildProductImage(
            left: 0,
            top: 146,
            width: 166,
            height: 196,
            borderRadius: 16,
            imagePath: 'assets/sample_dress.png',
          ),
          _buildProductImage(
            left: 178,
            top: 208,
            width: 165,
            height: 134,
            borderRadius: 16,
            imagePath: 'assets/sample_food.png',
          ),
          _buildProductImage(
            left: 0,
            top: 354,
            width: 166,
            height: 134,
            borderRadius: 16,
            imagePath: 'assets/sample_jewelry.png',
          ),
          _buildProductImage(
            left: 178,
            top: 354,
            width: 165,
            height: 196,
            borderRadius: 16,
            imagePath: 'assets/sample_wedding_dress.png',
          ),
          _buildProductImage(
            left: 0,
            top: 434, // bottom: -131px from container
            width: 166,
            height: 196,
            borderRadius: 16,
            imagePath: 'assets/sample_necklace.png',
          ),
          _buildProductImage(
            left: 178,
            top: 562,
            width: 165,
            height: 134,
            borderRadius: 16,
            imagePath: 'assets/sample_fashion.png',
          ),

          // Gradient overlay at bottom
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              width: 343,
              height: 505,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00FBFAFD), // rgba(251, 250, 253, 0)
                    Color(0xFFFBFAFD), // #FBFAFD
                  ],
                  stops: [0.3083, 0.8751],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage({
    required double left,
    required double top,
    required double width,
    required double height,
    required double borderRadius,
    required String imagePath,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          color: Colors.grey[300], // Placeholder color
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: AssetHelper.safeAssetImage(
            imagePath,
            fit: BoxFit.cover,
            width: width,
            height: height,
          ),
        ),
      ),
    );
  }
}

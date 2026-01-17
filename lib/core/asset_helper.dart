import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'placeholder_image.dart';

/// Helper class for loading and verifying assets
class AssetHelper {
  AssetHelper._();

  /// Check if an asset exists in the bundle
  static Future<bool> assetExists(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (e) {
      print('⚠️ Asset not found: $assetPath - $e');
      return false;
    }
  }

  /// Load asset as bytes to verify it's not empty
  static Future<Uint8List?> loadAssetBytes(String assetPath) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      if (data.lengthInBytes == 0) {
        print('⚠️ Asset is empty: $assetPath');
        return null;
      }
      return data.buffer.asUint8List();
    } catch (e) {
      print('❌ Error loading asset bytes: $assetPath - $e');
      return null;
    }
  }

  /// Create a safe Image.asset widget with proper error handling
  /// Falls back to placeholder if asset is empty or missing
  static Widget safeAssetImage(
    String assetPath, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    Widget? placeholder,
    Widget? errorWidget,
    Color? placeholderColor,
    String? placeholderText,
  }) {
    return FutureBuilder<Uint8List?>(
      future: loadAssetBytes(assetPath),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return placeholder ??
              Container(
                color: Colors.grey[300],
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
        }

        final bytes = snapshot.data;
        
        // If asset is empty or missing, show placeholder
        if (bytes == null || bytes.isEmpty) {
          return _buildPlaceholder(
            width: width,
            height: height,
            color: placeholderColor ?? const Color(0xFF7D54E3),
            text: placeholderText,
            errorWidget: errorWidget,
          );
        }

        // Asset has data, try to load it
        return Image.asset(
          assetPath,
          fit: fit,
          width: width,
          height: height,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) {
              return child;
            }
            return frame != null
                ? child
                : placeholder ??
                    Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
          },
          errorBuilder: (context, error, stackTrace) {
            print('❌ Error loading asset $assetPath: $error');
            return _buildPlaceholder(
              width: width,
              height: height,
              color: placeholderColor ?? const Color(0xFF7D54E3),
              text: placeholderText,
              errorWidget: errorWidget,
            );
          },
        );
      },
    );
  }

  static Widget _buildPlaceholder({
    double? width,
    double? height,
    required Color color,
    String? text,
    Widget? errorWidget,
  }) {
    if (errorWidget != null) {
      return errorWidget;
    }

    return Container(
      width: width,
      height: height,
      color: color,
      child: text != null
          ? Center(
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: (width ?? 100) / 4,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            )
          : Icon(
              Icons.image,
              color: Colors.white.withOpacity(0.7),
              size: (width ?? 100) / 2,
            ),
    );
  }
}

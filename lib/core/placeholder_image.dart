import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Creates a colored placeholder image when assets are empty
class PlaceholderImage {
  PlaceholderImage._();

  /// Generate a simple colored placeholder image
  static Future<ui.Image> generatePlaceholder({
    int width = 100,
    int height = 100,
    Color color = const Color(0xFF7D54E3),
    String? text,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint()..color = color;

    // Draw background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      paint,
    );

    // Draw text if provided
    if (text != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: Colors.white,
            fontSize: width / 4,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (width - textPainter.width) / 2,
          (height - textPainter.height) / 2,
        ),
      );
    }

    final picture = recorder.endRecording();
    return await picture.toImage(width, height);
  }

  /// Convert ui.Image to ImageProvider
  static ImageProvider imageProviderFromUiImage(ui.Image image) {
    return _UiImageProvider(image);
  }
}

class _UiImageProvider extends ImageProvider<_UiImageProvider> {
  final ui.Image image;

  _UiImageProvider(this.image);

  @override
  Future<_UiImageProvider> obtainKey(ImageConfiguration configuration) async {
    return this;
  }

  @override
  ImageStreamCompleter loadBuffer(
    _UiImageProvider key,
    DecoderBufferCallback decode,
  ) {
    return MultiFrameImageStreamCompleter(
      codec: _loadImage(key, decode),
      scale: 1.0,
    );
  }

  Future<ui.Codec> _loadImage(
    _UiImageProvider key,
    DecoderBufferCallback decode,
  ) async {
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (byteData == null) {
      throw Exception('Failed to convert image to bytes');
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      byteData.buffer.asUint8List(),
    );
    return decode(buffer);
  }
}

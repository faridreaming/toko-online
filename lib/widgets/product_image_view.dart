import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../tw_colors.dart';

class ProductImageView extends StatelessWidget {
  final String imageUrl;
  final String imageBase64;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductImageView({
    super.key,
    required this.imageUrl,
    required this.imageBase64,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageBase64.isNotEmpty) {
      try {
        final Uint8List bytes = base64Decode(imageBase64);
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }

    if (imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: TWColors.gray200,
      child: const Icon(Icons.image, color: TWColors.gray400),
    );
  }
}

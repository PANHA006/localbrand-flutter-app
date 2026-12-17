import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';

class ProductImage extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  Uint8List? _decodeBase64(String value) {
    try {
      final commaIndex = value.indexOf(',');
      final raw = commaIndex >= 0 ? value.substring(commaIndex + 1) : value;
      return base64Decode(raw.replaceAll(RegExp(r'\s+'), ''));
    } catch (_) {
      return null;
    }
  }

  String _resolveUrl(String raw) {
    final trimmed = raw.trim();
    final String resolved;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      resolved = trimmed;
    } else {
      final host = AppConfig.apiBaseUrl.replaceFirst(RegExp(r'/api$'), '');
      final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
      resolved = '$host$path';
    }
    if (kIsWeb) {
      return 'https://wsrv.nl/?url=${Uri.encodeComponent(resolved)}';
    }
    return resolved;
  }

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surface,
      child: const Icon(Icons.shopping_bag_outlined, size: 32),
    );

    if (source.trim().isEmpty) return fallback;

    if (source.startsWith('data:image')) {
      final bytes = _decodeBase64(source);
      if (bytes == null) return fallback;
      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return Image.network(
      _resolveUrl(source),
      width: width,
      height: height,
      fit: fit,
      headers: const {'User-Agent': 'Mozilla/5.0'},
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

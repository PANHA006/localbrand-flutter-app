import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// បង្ហាញរូបភាពប្រវត្តិរូប (Base64 Data URI, URL ឬអក្សរកាត់) ដោយរួម។
class ProfileAvatar extends StatelessWidget {
  final String avatar;
  final String initials;
  final double size;
  final double borderRadius;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;
  final BoxBorder? border;

  const ProfileAvatar({
    super.key,
    required this.avatar,
    required this.initials,
    required this.size,
    this.borderRadius = 18,
    required this.backgroundColor,
    required this.textColor,
    this.fontSize = 24,
    this.border,
  });

  Uint8List? _decodeDataUri(String raw) {
    final commaIdx = raw.indexOf(',');
    if (commaIdx == -1 || commaIdx >= raw.length - 1) return null;
    try {
      return base64Decode(raw.substring(commaIdx + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = avatar.trim();
    Widget child = Text(
      initials,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: textColor,
      ),
    );

    if (trimmed.startsWith('data:image')) {
      final bytes = _decodeDataUri(trimmed);
      if (bytes != null) {
        child = ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Text(
              initials,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        );
      }
    } else if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://')) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.network(
          trimmed,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Text(
            initials,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

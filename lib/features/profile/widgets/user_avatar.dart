import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:l_f_app/features/report_ui.dart' show yellow;

/// Circular avatar: local preview > network photo > initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.previewBytes,
    this.size = 56,
  });

  final String name;
  final String? imageUrl;
  final Uint8List? previewBytes;
  final double size;

  String get _initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .take(2)
      .map((s) => s.characters.first)
      .join()
      .toUpperCase();

  Widget _fallback() {
    return Container(
      color: yellow,
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }

  Widget _content() {
    final preview = previewBytes;
    if (preview != null) {
      return Image.memory(preview, fit: BoxFit.cover, gaplessPlayback: true);
    }

    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) return _fallback();

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, _) => _fallback(),
      errorWidget: (_, _, _) => _fallback(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(width: size, height: size, child: _content()),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';

/// Shows a booking photo (base64 JPEG). Tap it to see it full screen (FR-06).
class PhotoView extends StatelessWidget {
  final String base64Photo;
  final double height;
  const PhotoView(this.base64Photo, {super.key, this.height = 180});

  @override
  Widget build(BuildContext context) {
    final bytes = base64Decode(base64Photo);
    return Semantics(
      image: true,
      button: true,
      label: 'Attached photo. Tap to open.',
      child: GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => Dialog(
            insetPadding: const EdgeInsets.all(16),
            clipBehavior: Clip.antiAlias,
            child: InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain)),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.memory(bytes, height: height, width: double.infinity, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

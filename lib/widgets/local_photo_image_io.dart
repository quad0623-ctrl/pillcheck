import 'dart:io';

import 'package:flutter/material.dart';

/// Phone and desktop photo preview. The web build uses the other file.
class LocalPhotoImage extends StatelessWidget {
  const LocalPhotoImage({
    super.key,
    required this.path,
    this.fit = BoxFit.contain,
  });

  final String path;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.file(File(path), fit: fit);
  }
}

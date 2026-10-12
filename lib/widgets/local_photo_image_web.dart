import 'package:flutter/material.dart';

/// Browser preview. Gallery and camera plugins hand back a blob URL.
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
    return Image.network(path, fit: fit);
  }
}

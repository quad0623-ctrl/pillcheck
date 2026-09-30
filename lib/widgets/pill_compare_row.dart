import 'package:flutter/material.dart';
import 'package:pillcheck/widgets/official_drug_photo.dart';
import 'package:pillcheck/widgets/pill_crop_preview.dart';

/// Side-by-side: user's pill crop and official MFDS photo.
class PillCompareRow extends StatelessWidget {
  const PillCompareRow({
    super.key,
    required this.imagePath,
    required this.box,
    required this.code,
    this.imageUrl,
    this.serverImageWidth = 0,
    this.serverImageHeight = 0,
  });

  final String imagePath;
  final List<int> box;
  final String code;
  final String? imageUrl;
  final int serverImageWidth;
  final int serverImageHeight;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: PillCropPreview(
            imagePath: imagePath,
            box: box,
            serverImageWidth: serverImageWidth,
            serverImageHeight: serverImageHeight,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OfficialDrugPhoto(
            code: code,
            imageUrl: imageUrl,
            imageHeight: 120,
          ),
        ),
      ],
    );
  }
}

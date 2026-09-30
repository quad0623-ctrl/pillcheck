import 'package:flutter/material.dart';
import 'package:pillcheck/config/api_config.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/theme/app_colors.dart';

/// 식약처 official photo from `GET /v1/drug/{code}/image` or `drug.image_url`.
class OfficialDrugPhoto extends StatelessWidget {
  const OfficialDrugPhoto({
    super.key,
    required this.code,
    this.imageUrl,
    this.imageHeight = 140,
  });

  final String code;
  final String? imageUrl;
  final double imageHeight;

  @override
  Widget build(BuildContext context) {
    if (code.isEmpty || ApiConfig.useMock) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final url = ApiConfig.drugImageUrl(imageUrl: imageUrl, code: code);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.predictedDrugLabel,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: 13,
                color: AppColors.muted,
              ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: AppColors.accentSoft,
            child: Image.network(
              url,
              height: imageHeight,
              width: double.infinity,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.officialPhotoMissing,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return SizedBox(
                  height: imageHeight,
                  child: const Center(child: CircularProgressIndicator()),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

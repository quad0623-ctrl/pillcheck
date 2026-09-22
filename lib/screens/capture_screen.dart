import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pillcheck/config/api_config.dart';
import 'package:pillcheck/l10n/app_localizations.dart';
import 'package:pillcheck/state/scan_controller.dart';
import 'package:pillcheck/widgets/mock_badge.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({
    super.key,
    required this.scan,
    this.onAnalyzeSuccess,
  });

  final ScanController scan;
  final VoidCallback? onAnalyzeSuccess;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  final _picker = ImagePicker();

  Future<void> _takePhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 92,
    );
    if (!mounted || file == null) return;
    widget.scan.setPhoto(file);
  }

  Future<void> _analyze() async {
    final ok = await widget.scan.analyze();
    if (!mounted) return;
    if (ok) {
      widget.onAnalyzeSuccess?.call();
    } else {
      final msg = widget.scan.errorMessage;
      if (msg != null && msg.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scan = widget.scan;
    final photo = scan.photo;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.captureTitle),
        actions: [
          if (ApiConfig.useMock) const Center(child: MockBadge()),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(l10n.captureHint, style: theme.textTheme.bodyLarge),
          if (!ApiConfig.useMock) ...[
            const SizedBox(height: 8),
            Text(l10n.cropHintApi, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 3 / 4,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.colorScheme.outline),
                color: theme.colorScheme.surfaceContainerHighest,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: photo == null
                    ? Icon(
                        Icons.medication_outlined,
                        size: 64,
                        color: theme.colorScheme.outline,
                      )
                    : Image.file(File(photo.path), fit: BoxFit.contain),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (scan.analyzing)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            )
          else if (photo == null)
            FilledButton.icon(
              onPressed: _takePhoto,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(l10n.takePhoto),
            )
          else ...[
            FilledButton.icon(
              onPressed: _analyze,
              icon: const Icon(Icons.search),
              label: Text(l10n.analyzePhoto),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                scan.clearPhoto();
                _takePhoto();
              },
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retakePhoto),
            ),
          ],
        ],
      ),
    );
  }
}

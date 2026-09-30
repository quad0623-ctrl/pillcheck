import 'dart:io';



import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

import 'package:pillcheck/config/api_config.dart';

import 'package:pillcheck/l10n/app_localizations.dart';

import 'package:pillcheck/screens/in_app_camera_screen.dart';

import 'package:pillcheck/services/pillcheck_api.dart';

import 'package:pillcheck/services/ui_prefs.dart';

import 'package:pillcheck/state/scan_controller.dart';

import 'package:pillcheck/theme/app_colors.dart';

import 'package:pillcheck/widgets/app_buttons.dart';

import 'package:pillcheck/widgets/analyze_progress_banner.dart';
import 'package:pillcheck/widgets/capture_guide_overlay.dart';

import 'package:pillcheck/widgets/mock_badge.dart';



class CaptureScreen extends StatefulWidget {

  const CaptureScreen({

    super.key,

    required this.scan,

    this.onAnalyzeSuccess,

    this.onOpenSettings,

  });



  final ScanController scan;

  final VoidCallback? onAnalyzeSuccess;

  final VoidCallback? onOpenSettings;



  @override

  State<CaptureScreen> createState() => _CaptureScreenState();

}



class _CaptureScreenState extends State<CaptureScreen> {

  final _picker = ImagePicker();

  PillCheckApi? _healthApi;

  bool? _serviceOnline;

  bool _galleryGuideVisible = false;



  @override

  void initState() {

    super.initState();

    _recoverInterruptedPick();

    _refreshServiceHealth();

  }



  @override

  void dispose() {

    _healthApi?.dispose();

    super.dispose();

  }



  Future<void> _refreshServiceHealth() async {

    if (ApiConfig.useMock) {

      if (mounted) setState(() => _serviceOnline = true);

      return;

    }

    _healthApi ??= PillCheckApi();

    final online = await _healthApi!.checkHealth();

    if (mounted) setState(() => _serviceOnline = online);

  }



  Future<void> _recoverInterruptedPick() async {

    final lost = await _picker.retrieveLostData();

    if (lost.isEmpty || !mounted) return;

    final files = lost.files;

    if (files != null && files.isNotEmpty) {

      widget.scan.setPhoto(files.first);

    }

  }



  Future<void> _pick(ImageSource source) async {

    if (source == ImageSource.camera) {

      final path = await Navigator.of(context).push<String>(

        MaterialPageRoute(builder: (_) => const InAppCameraScreen()),

      );

      if (!mounted || path == null) return;

      setState(() => _galleryGuideVisible = false);

      widget.scan.setPhoto(XFile(path));

      return;

    }

    final file = await _picker.pickImage(

      source: source,

      preferredCameraDevice: CameraDevice.rear,

      maxWidth: 3072,

      maxHeight: 3072,

      imageQuality: 92,

    );

    if (!mounted || file == null) return;

    widget.scan.setPhoto(file);

    final showHint = await UiPrefs.shouldShowGalleryFrameHint();

    if (!mounted) return;

    setState(() => _galleryGuideVisible = showHint);

  }



  Future<void> _dismissGalleryGuide() async {

    await UiPrefs.markGalleryFrameHintSeen();

    if (mounted) setState(() => _galleryGuideVisible = false);

  }



  Future<void> _analyze() async {

    final ok = await widget.scan.analyze();

    if (!mounted) return;

    final l10n = AppLocalizations.of(context)!;

    if (ok) {

      widget.onAnalyzeSuccess?.call();

    } else {

      final msg = widget.scan.errorMessage;

      if (msg != null && msg.isNotEmpty) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(content: Text(_errorText(l10n, msg))),

        );

      }

    }

  }



  bool get _canAnalyze {

    if (widget.scan.photo == null || widget.scan.analyzing) return false;

    if (ApiConfig.useMock) return true;

    return _serviceOnline ?? true;

  }



  @override

  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context)!;

    final theme = Theme.of(context);



    return ListenableBuilder(

      listenable: widget.scan,

      builder: (context, _) {

        final scan = widget.scan;

        final photo = scan.photo;



        return Scaffold(

          appBar: AppBar(

            title: Text(l10n.captureTitle),

            actions: [

              if (ApiConfig.useMock) const Center(child: MockBadge()),

              if (widget.onOpenSettings != null)

                IconButton(

                  onPressed: widget.onOpenSettings,

                  tooltip: l10n.settingsTitle,

                  icon: const Icon(Icons.settings_outlined),

                ),

            ],

          ),

          body: LayoutBuilder(

            builder: (context, constraints) {

              final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

              final compact =

                  constraints.maxHeight < 560 || textScale > 1.28;



              final preview = _PreviewPane(

                photo: photo,

                showGalleryGuide: _galleryGuideVisible,

                onDismissGalleryGuide: _dismissGalleryGuide,

              );



              final children = <Widget>[

                Text(

                  l10n.captureHint,

                  style: theme.textTheme.bodyLarge,

                  maxLines: 2,

                  overflow: TextOverflow.ellipsis,

                ),

                const SizedBox(height: 6),

                Text(

                  l10n.captureCoachLine,

                  style: theme.textTheme.bodySmall?.copyWith(

                    color: AppColors.accent,

                    fontWeight: FontWeight.w600,

                    height: 1.35,

                  ),

                  maxLines: 6,

                  overflow: TextOverflow.ellipsis,

                ),

                if (!ApiConfig.useMock) ...[

                  const SizedBox(height: 4),

                  Text(

                    l10n.fullFrameHintApi,

                    style: theme.textTheme.bodySmall?.copyWith(

                      color: AppColors.muted,

                    ),

                    maxLines: 2,

                    overflow: TextOverflow.ellipsis,

                  ),

                ],

                const SizedBox(height: 8),

                if (compact)

                  SizedBox(

                    height: (constraints.maxHeight * 0.42).clamp(200.0, 340.0),

                    child: preview,

                  )

                else

                  Expanded(child: preview),

                if (scan.errorMessage != null) ...[

                  const SizedBox(height: 8),

                  Container(

                    padding: const EdgeInsets.all(10),

                    decoration: BoxDecoration(

                      color: AppColors.warningBg,

                      borderRadius: BorderRadius.circular(12),

                    ),

                    child: Text(

                      _errorText(l10n, scan.errorMessage!),

                      style: theme.textTheme.bodySmall?.copyWith(

                        color: AppColors.warningInk,

                      ),

                      maxLines: 3,

                      overflow: TextOverflow.ellipsis,

                    ),

                  ),

                ],

                const SizedBox(height: 8),

                if (scan.analyzing)
                  AnalyzeProgressBanner(active: scan.analyzing)

                else if (photo == null)

                  Row(

                    children: [

                      Expanded(

                        child: AppFilledButton(

                          onPressed: () => _pick(ImageSource.camera),

                          icon: const Icon(Icons.photo_camera_outlined),

                          child: Text(

                            l10n.takePhoto,

                            maxLines: 1,

                            overflow: TextOverflow.ellipsis,

                          ),

                        ),

                      ),

                      const SizedBox(width: 8),

                      Expanded(

                        child: AppOutlinedButton(

                          onPressed: () => _pick(ImageSource.gallery),

                          icon: const Icon(Icons.photo_library_outlined),

                          child: Text(

                            l10n.pickFromGallery,

                            maxLines: 1,

                            overflow: TextOverflow.ellipsis,

                          ),

                        ),

                      ),

                    ],

                  )

                else ...[

                  AppFilledButton(

                    onPressed: _canAnalyze ? _analyze : null,

                    icon: const Icon(Icons.search),

                    child: Text(l10n.analyzePhoto),

                  ),

                  if (_serviceOnline == false && !ApiConfig.useMock) ...[

                    const SizedBox(height: 6),

                    Text(

                      l10n.analyzeOfflineHint,

                      style: theme.textTheme.bodySmall?.copyWith(

                        color: AppColors.warningInk,

                      ),

                      textAlign: TextAlign.center,

                    ),

                  ],

                  const SizedBox(height: 8),

                  Row(

                    children: [

                      Expanded(

                        child: AppOutlinedButton(

                          onPressed: scan.analyzing

                              ? null

                              : () => _pick(ImageSource.camera),

                          icon: const Icon(Icons.photo_camera_outlined),

                          child: Text(

                            l10n.retakePhoto,

                            maxLines: 1,

                            overflow: TextOverflow.ellipsis,

                          ),

                        ),

                      ),

                      const SizedBox(width: 8),

                      Expanded(

                        child: AppOutlinedButton(

                          onPressed: scan.analyzing

                              ? null

                              : () => _pick(ImageSource.gallery),

                          icon: const Icon(Icons.photo_library_outlined),

                          child: Text(

                            l10n.chooseAnotherPhoto,

                            maxLines: 1,

                            overflow: TextOverflow.ellipsis,

                          ),

                        ),

                      ),

                    ],

                  ),

                  Align(

                    alignment: Alignment.center,

                    child: TextButton.icon(

                      onPressed: scan.analyzing ? null : scan.clearPhoto,

                      icon: const Icon(Icons.close),

                      label: Text(l10n.removePhoto),

                    ),

                  ),

                ],

              ];



              final padded = Padding(

                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),

                child: compact

                    ? SingleChildScrollView(

                        child: Column(

                          crossAxisAlignment: CrossAxisAlignment.stretch,

                          children: children,

                        ),

                      )

                    : Column(

                        crossAxisAlignment: CrossAxisAlignment.stretch,

                        children: children,

                      ),

              );

              return padded;

            },

          ),

        );

      },

    );

  }



  String _errorText(AppLocalizations l10n, String code) {

    return switch (code) {

      'timeout' => l10n.errorTimeout,

      'network' => l10n.errorNetwork,

      'no_pills' => l10n.errorNoPills,

      _ => l10n.errorServer,

    };

  }

}



class _PreviewPane extends StatelessWidget {

  const _PreviewPane({

    required this.photo,

    required this.showGalleryGuide,

    required this.onDismissGalleryGuide,

  });



  final XFile? photo;

  final bool showGalleryGuide;

  final VoidCallback onDismissGalleryGuide;



  @override

  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context)!;



    return DecoratedBox(

      decoration: BoxDecoration(

        borderRadius: BorderRadius.circular(20),

        color: AppColors.accentSoft,

        border: Border.all(color: AppColors.line),

      ),

      child: ClipRRect(

        borderRadius: BorderRadius.circular(19),

        child: Stack(

          fit: StackFit.expand,

          children: [

            if (photo == null)

              Center(

                child: AspectRatio(

                  aspectRatio: 3 / 4,

                  child: const CaptureGuideOverlay(dimOutside: true),

                ),

              )

            else

              Image.file(File(photo!.path), fit: BoxFit.contain),

            if (photo != null && showGalleryGuide)

              Container(

                color: Colors.black38,

                child: Center(

                  child: AspectRatio(

                    aspectRatio: 3 / 4,

                    child: Stack(

                      fit: StackFit.expand,

                      children: [

                        const CaptureGuideOverlay(

                          showHint: true,

                          borderOnly: false,

                        ),

                        Align(

                          alignment: Alignment.bottomCenter,

                          child: Padding(

                            padding: const EdgeInsets.all(12),

                            child: Material(

                              color: AppColors.surface,

                              borderRadius: BorderRadius.circular(12),

                              child: Padding(

                                padding: const EdgeInsets.all(12),

                                child: Column(

                                  mainAxisSize: MainAxisSize.min,

                                  crossAxisAlignment:

                                      CrossAxisAlignment.stretch,

                                  children: [

                                    Text(

                                      l10n.galleryFrameHintTitle,

                                      style: Theme.of(context)

                                          .textTheme

                                          .titleSmall,

                                    ),

                                    const SizedBox(height: 6),

                                    Text(

                                      l10n.galleryFrameHintBody,

                                      style:

                                          Theme.of(context).textTheme.bodySmall,

                                    ),

                                    const SizedBox(height: 10),

                                    AppFilledButton(

                                      onPressed: onDismissGalleryGuide,

                                      child: Text(l10n.galleryFrameHintDismiss),

                                    ),

                                  ],

                                ),

                              ),

                            ),

                          ),

                        ),

                      ],

                    ),

                  ),

                ),

              ),

          ],

        ),

      ),

    );

  }

}



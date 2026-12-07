import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_state.dart';
import '../image_quality.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'camera_screen.dart';

class ScreeningScreen extends StatefulWidget {
  final AppState app;
  final VoidCallback onAnalyzed;

  const ScreeningScreen({super.key, required this.app, required this.onAnalyzed});

  @override
  State<ScreeningScreen> createState() => _ScreeningScreenState();
}

class _ScreeningScreenState extends State<ScreeningScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _image;
  ImageQuality? _quality;
  bool _checkingQuality = false;

  Future<void> _setImage(File file) async {
    setState(() {
      _image = file;
      _quality = null;
      _checkingQuality = true;
    });

    ImageQuality? quality;
    try {
      quality = await checkImageQuality(file);
    } catch (_) {
      quality = null;
    }

    if (!mounted || _image?.path != file.path) return;
    setState(() {
      _quality = quality;
      _checkingQuality = false;
    });
  }

  void _clearImage() {
    setState(() {
      _image = null;
      _quality = null;
      _checkingQuality = false;
    });
  }

  Future<void> _pickGallery() async {
    try {
      final x = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 92, maxWidth: 1800);
      if (x == null) return;
      await _setImage(File(x.path));
    } catch (_) {
      _showError('Imeshindikana kuchagua picha.');
    }
  }

  Future<void> _openCamera() async {
    final path = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
    if (path != null && mounted) {
      await _setImage(File(path));
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _analyze() async {
    if (_image == null) {
      _showError('Tafadhali chagua picha ya fundus kwanza.');
      return;
    }
    final result = await widget.app.analyze(_image!, _image!.uri.pathSegments.last);
    if (!mounted) return;
    if (result != null) {
      widget.onAnalyzed();
    } else {
      _showError(widget.app.error ?? 'Hitilafu ya uchambuzi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            const OptsamLogo(size: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      text: 'Optsam ',
                      children: const [
                        TextSpan(text: 'Fundus', style: TextStyle(color: AppColors.teal)),
                      ],
                    ),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  Text('Uchunguzi wa Retina',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkSoft)),
                ],
              ),
            ),
            StatusPill(ready: app.apiReady),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Picha ya Retina', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          'Piga picha au chagua picha ya fundus kwa uchunguzi.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  const _LangPill(),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.cloud_upload_outlined, size: 34, color: AppColors.teal),
                    const SizedBox(height: 8),
                    Text('Ongeza picha ya fundus', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text('Tumia kamera au chagua kutoka galeria. Muundo: JPG/PNG.',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _openCamera,
                            icon: const Icon(Icons.photo_camera_outlined, size: 18),
                            label: const Text('Piga picha'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickGallery,
                            icon: const Icon(Icons.image_outlined, size: 18),
                            label: const Text('Galeria'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_image != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(_image!, width: 64, height: 64, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _image!.uri.pathSegments.last,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_formatBytes(_image!.lengthSync())} • Tayari kwa uchunguzi',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _clearImage,
                        tooltip: 'Ondoa picha',
                        icon: const Icon(Icons.close, size: 18, color: AppColors.inkFaint),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const SectionLabel('Ukaguzi wa ubora'),
                const SizedBox(height: 8),
                if (_checkingQuality)
                  const QualityRow(
                    title: 'Inakagua picha...',
                    detail: 'Inakokotoa mwanga na uwazi wa picha.',
                  )
                else if (_quality != null) ...[
                  QualityRow(
                    title: _quality!.brightnessLabel,
                    detail: _quality!.brightnessDetail,
                    pass: _quality!.brightnessOk,
                  ),
                  const SizedBox(height: 8),
                  QualityRow(
                    title: _quality!.retinaLabel,
                    detail: _quality!.retinaDetail,
                    pass: _quality!.retinaOk,
                  ),
                ] else ...[
                  const QualityRow(
                    title: 'Picha imechaguliwa',
                    detail: 'Picha iko tayari kutumwa kwa uchambuzi.',
                  ),
                  const SizedBox(height: 8),
                  const QualityRow(
                    title: 'Muundo unaungwa mkono',
                    detail: 'JPG/PNG kutoka kamera au galeria.',
                  ),
                ],
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: app.isAnalyzing ? null : _analyze,
                  child: app.isAnalyzing
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            ),
                            SizedBox(width: 10),
                            Text('Inachanganua...'),
                          ],
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.biotech_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Changanua picha'),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 12),
              const DisclaimerNote(),
            ],
          ),
        ),
      ],
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.tealSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        'SW / EN',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.tealDark,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

String _formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '$bytes B';
}

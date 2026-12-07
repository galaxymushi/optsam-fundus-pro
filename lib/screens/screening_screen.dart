import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app_state.dart';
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

  Future<void> _pickGallery() async {
    try {
      final x = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 92, maxWidth: 1800);
      if (x == null) return;
      setState(() => _image = File(x.path));
    } catch (_) {
      _showError('Imeshindikana kuchagua picha.');
    }
  }

  Future<void> _openCamera() async {
    final path = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CameraScreen()),
    );
    if (path != null && mounted) {
      setState(() => _image = File(path));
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
              Text('Picha ya Retina', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Piga picha au chagua picha ya fundus kwa uchunguzi.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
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
                    Text('JPG/PNG kutoka kamera au galeria',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _openCamera,
                            icon: const Icon(Icons.photo_camera_outlined, size: 18),
                            label: const Text('Kamera'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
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
                            Text('Tayari kwa uchunguzi',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint)),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _image = null),
                        child: const Text('Ondoa'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const SectionLabel('Ukaguzi wa ubora'),
                const SizedBox(height: 8),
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
                      : const Text('Changanua picha'),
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

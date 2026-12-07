import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Full-screen retinal capture with an alignment guide.
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  bool _ready = false;
  bool _capturing = false;
  String? _error;
  bool _flashOn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'Kamera haipatikani kwenye kifaa hiki.');
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _ready = true;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Imeshindikana kufungua kamera. Ruhusu ruhusa ya kamera kwenye mipangilio.');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _capturing) return;
    setState(() => _capturing = true);
    try {
      final shot = await controller.takePicture();
      if (!mounted) return;
      Navigator.of(context).pop(shot.path);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _capturing = false;
        _error = 'Imeshindikana kupiga picha. Jaribu tena.';
      });
    }
  }

  Future<void> _pickGallery() async {
    try {
      final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 92, maxWidth: 1800);
      if (x != null && mounted) {
        Navigator.of(context).pop(x.path);
      }
    } catch (_) {
      // ignore, user can retry
    }
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null) return;
    final next = !_flashOn;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      setState(() => _flashOn = next);
    } catch (_) {
      // flash not supported
    }
  }

  Future<void> _showGuide() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0F172A),
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Mwongozo wa upigaji picha',
                style: TextStyle(color: Color(0xFFF1F5F9), fontSize: 18, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 16),
              _GuideStep(icon: Icons.center_focus_strong, text: 'Weka retina katikati ya duara la mwongozo.'),
              _GuideStep(icon: Icons.light_mode_outlined, text: 'Hakikisha mwanga unatosha na hakuna glare.'),
              _GuideStep(icon: Icons.phone_android, text: 'Shika simu kwa utulivu; usiangaike wakati wa kupiga.'),
              _GuideStep(icon: Icons.visibility_outlined, text: 'Hakikisha retina inaonekana wazi, bila kivuli cha kope.'),
              _GuideStep(icon: Icons.image_outlined, text: 'Unaweza pia kuchagua picha kutoka galeria.'),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1218),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  _RoundButton(
                    icon: Icons.close,
                    label: 'Funga kamera',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Piga picha ya retina',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFF1F5F9), fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                  _RoundButton(
                    icon: _flashOn ? Icons.bolt : Icons.bolt_outlined,
                    label: 'Washa au zima mwangaza',
                    onTap: _toggleFlash,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    color: const Color(0xFF120A0A),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_ready && _controller != null)
                          FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: _controller!.value.previewSize?.height ?? 1,
                              height: _controller!.value.previewSize?.width ?? 1,
                              child: CameraPreview(_controller!),
                            ),
                          )
                        else
                          Center(
                            child: _error != null
                                ? Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.no_photography_outlined, color: Color(0xFF94A3B8), size: 40),
                                        const SizedBox(height: 12),
                                        Text(
                                          _error!,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, height: 1.5),
                                        ),
                                      ],
                                    ),
                                  )
                                : const CircularProgressIndicator(color: Color(0xFF2DD4BF)),
                          ),
                        // Retinal alignment guide
                        Semantics(
                          label: 'Mwongozo wa retina: weka retina katikati ya duara',
                          child: const IgnorePointer(
                            child: CustomPaint(painter: _RetinaGuidePainter()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 10),
              child: const Text(
                'Weka picha ya fundus katikati ya duara. Hakikisha mwanga unatosha.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12, height: 1.5),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _RoundButton(
                    icon: Icons.image_outlined,
                    label: 'Chagua kutoka galeria',
                    onTap: _pickGallery,
                  ),
                  Semantics(
                    button: true,
                    label: 'Piga picha',
                    child: GestureDetector(
                      onTap: _capture,
                      child: Container(
                        width: 72,
                        height: 72,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFF1F5F9), width: 3),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _capturing ? const Color(0xFF94A3B8) : const Color(0xFFF1F5F9),
                          ),
                          child: _capturing
                              ? const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0A1218)),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  _RoundButton(
                    icon: Icons.grid_view_outlined,
                    label: 'Mwongozo wa upigaji picha',
                    onTap: _showGuide,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _RoundButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0x14FFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x1FFFFFFF)),
          ),
          child: Icon(icon, color: const Color(0xFFF1F5F9), size: 21),
        ),
      ),
    );
  }
}

/// Draws the retinal target ring, crosshair and inner guide circle.
class _RetinaGuidePainter extends CustomPainter {
  const _RetinaGuidePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide * 0.36).clamp(80.0, 170.0);

    // Dim outside the ring
    final dim = Paint()..color = const Color(0x61000000);
    final outside = Path()
      ..addRect(Offset.zero & size)
      ..addOval(Rect.fromCircle(center: center, radius: radius))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(outside, dim);

    // Ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xE62DD4BF),
    );

    // Crosshair
    final cross = Paint()
      ..strokeWidth = 1
      ..color = const Color(0x592DD4BF);
    canvas.drawLine(Offset(center.dx - radius, center.dy), Offset(center.dx + radius, center.dy), cross);
    canvas.drawLine(Offset(center.dx, center.dy - radius), Offset(center.dx, center.dy + radius), cross);

    // Inner dashed-ish guide circle
    canvas.drawCircle(
      center,
      26,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xE6F59E0B),
    );

    // Label
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'WEKA RETINA KATIKATI',
        style: TextStyle(
          color: Color(0xFF2DD4BF),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final labelOffset = Offset(center.dx - textPainter.width / 2, center.dy + radius + 12);
    final labelBg = RRect.fromRectAndRadius(
      Rect.fromLTWH(labelOffset.dx - 10, labelOffset.dy - 5, textPainter.width + 20, textPainter.height + 10),
      const Radius.circular(20),
    );
    canvas.drawRRect(labelBg, Paint()..color = const Color(0xE60F172A));
    canvas.drawRRect(
      labelBg,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x592DD4BF),
    );
    textPainter.paint(canvas, labelOffset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GuideStep extends StatelessWidget {
  final IconData icon;
  final String text;
  const _GuideStep({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF2DD4BF)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

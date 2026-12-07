import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

/// Lightweight, on-device pre-check of a fundus image before upload.
///
/// This is a heuristic (brightness + contrast), not a diagnosis and not a
/// substitute for the server-side quality checks.
class ImageQuality {
  final double meanLuminance; // 0..255
  final double contrast; // standard deviation, 0..~128
  final bool brightnessOk;
  final bool retinaOk;

  const ImageQuality({
    required this.meanLuminance,
    required this.contrast,
    required this.brightnessOk,
    required this.retinaOk,
  });

  String get brightnessLabel => brightnessOk ? 'Mwanga unafaa' : 'Mwanga hautoshi';

  String get brightnessDetail => brightnessOk
      ? 'Picha ina mwanga wa kutosha kwa uchambuzi.'
      : 'Picha ni nyeusi mno au imeangaza mno. Jaribu tena.';

  String get retinaLabel => retinaOk ? 'Retina inaonekana' : 'Retina haionekani wazi';

  String get retinaDetail => retinaOk
      ? 'Eneo la fundus linaonekana vizuri.'
      : 'Picha haina maelezo ya kutosha. Weka retina katikati na epuka kivuli.';
}

/// Decodes the image at a small size and measures mean brightness and contrast.
Future<ImageQuality> checkImageQuality(File file) async {
  final bytes = await file.readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes, targetWidth: 256);

  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;

    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) throw const FormatException('Imeshindikana kusoma picha.');

      final rgba = data.buffer.asUint8List();
      final count = image.width * image.height;
      final gray = List<double>.filled(count, 0);
      double sum = 0;

      for (var i = 0; i < count; i++) {
        final offset = i * 4;
        final value = 0.299 * rgba[offset] + 0.587 * rgba[offset + 1] + 0.114 * rgba[offset + 2];
        gray[i] = value;
        sum += value;
      }

      final mean = sum / count;
      double variance = 0;
      for (final value in gray) {
        final diff = value - mean;
        variance += diff * diff;
      }
      final contrast = math.sqrt(variance / count);

      return ImageQuality(
        meanLuminance: mean,
        contrast: contrast,
        brightnessOk: mean >= 40 && mean <= 220,
        retinaOk: mean >= 20 && mean <= 235 && contrast >= 18,
      );
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

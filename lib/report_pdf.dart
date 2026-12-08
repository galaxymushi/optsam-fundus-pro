import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'models.dart';

final _teal = PdfColor.fromHex('#146A72');
final _tealSoft = PdfColor.fromHex('#E3EEED');
final _inkSoft = PdfColor.fromHex('#52656B');
final _line = PdfColor.fromHex('#D5E7E8');
final _surfaceMuted = PdfColor.fromHex('#F0ECE2');

/// Builds a one-page (or more) clinical summary PDF for a result.
Future<List<int>> buildReportPdfBytes(AnalyzeResult result) async {
  final doc = pw.Document();
  final grade = result.grade;
  final date = DateTime.tryParse(result.processedAt ?? '')?.toLocal() ?? DateTime.now();
  final confidence = (result.confidence * 100).clamp(0, 100).toStringAsFixed(1);
  final logo = await _loadRoundLogo();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              if (logo != null) ...[
                pw.Image(logo, width: 42, height: 42),
                pw.SizedBox(width: 10),
              ],
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Optsam Fundus',
                    style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: _teal),
                  ),
                  pw.Text(
                    'Ripoti ya Uchunguzi wa Retina',
                    style: pw.TextStyle(fontSize: 11, color: _inkSoft),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Divider(color: _line),
        ],
      ),
      footer: (context) => pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            '© 2026 Optsam Fundus',
            style: pw.TextStyle(fontSize: 9, color: _inkSoft),
          ),
          pw.Text(
            'Ukurasa ${context.pageNumber} / ${context.pagesCount}',
            style: pw.TextStyle(fontSize: 9, color: _inkSoft),
          ),
        ],
      ),
      build: (context) => [
        pw.Text(DateFormat('dd MMM yyyy, HH:mm').format(date)),
        pw.SizedBox(height: 12),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: _tealSoft,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Kiwango: ${result.labelId ?? '-'} - ${_clean(grade?.shortLabel ?? result.label ?? '-')}',
                style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 4),
              pw.Text('Uhakika: $confidence%'),
              if (result.eyeLaterality != null) pw.Text('Jicho: ${_clean(result.eyeLaterality)}'),
              if (result.urgency != null) pw.Text('Dharura: ${_clean(result.urgency)}'),
            ],
          ),
        ),
        if (result.probabilities.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          _heading('Uwezekano wa matokeo'),
          ..._probabilityRows(result),
        ],
        if (result.clinicalFindings.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          _heading('Dalili zilizoonekana'),
          ...result.clinicalFindings.map((finding) => pw.Bullet(text: _clean(finding))),
        ],
        if (result.qualityChecks.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          _heading('Ubora wa picha'),
          ...result.qualityChecks.map(
            (check) => pw.Text(
              '${check.isPass ? '[PASS]' : '[WARN]'} ${_clean(check.name)}: ${_clean(check.detail)}',
              style: pw.TextStyle(fontSize: 9, color: _inkSoft),
            ),
          ),
        ],
        pw.SizedBox(height: 16),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: _surfaceMuted,
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Text(
            _clean(
              result.disclaimer ??
                  'Matokeo haya ni msaada wa uchunguzi tu, si utambuzi wa mwisho wa kitabibu. Thibitisha na mtaalamu wa macho.',
            ),
            style: pw.TextStyle(fontSize: 9, color: _inkSoft),
          ),
        ),
      ],
    ),
  );

  return doc.save();
}

Future<File> buildReportPdf(AnalyzeResult result) async {
  final bytes = await buildReportPdfBytes(result);
  final dir = await getTemporaryDirectory();
  final file = File(
    '${dir.path}${Platform.pathSeparator}optsam_ripoti_${DateTime.now().millisecondsSinceEpoch}.pdf',
  );
  await file.writeAsBytes(bytes);
  return file;
}

/// Builds the PDF and opens the platform share sheet.
Future<ShareResult> shareReportPdf(AnalyzeResult result) async {
  final file = await buildReportPdf(result);
  return SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'application/pdf')],
      subject: 'Optsam Fundus - Ripoti ya Uchunguzi',
      text: 'Ripoti ya uchunguzi wa retina kutoka Optsam Fundus.',
    ),
  );
}

pw.Widget _heading(String text) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Text(
        text.toUpperCase(),
        style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _inkSoft),
      ),
    );

List<pw.Widget> _probabilityRows(AnalyzeResult result) {
  final entries = result.probabilities.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return entries.map((entry) {
    final info = GradeInfo.fromLabelId(int.tryParse(entry.key));
    final pct = (entry.value * 100).clamp(0, 100).toDouble();

    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              _clean(info?.shortLabel ?? entry.key),
              style: const pw.TextStyle(fontSize: 9),
            ),
          ),
          pw.Expanded(
            child: pw.LinearProgressIndicator(
              value: pct / 100,
              minHeight: 6,
              backgroundColor: _line,
              valueColor: _teal,
            ),
          ),
          pw.SizedBox(width: 40),
          pw.Text(
            '${pct.toStringAsFixed(0)}%',
            textAlign: pw.TextAlign.right,
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );
  }).toList();
}

String _clean(Object? value) {
  final text = value?.toString() ?? '';
  final buffer = StringBuffer();

  for (final rune in text.runes) {
    if (rune == 0x0A || rune == 0x09 || rune <= 0xFF) {
      buffer.writeCharCode(rune);
    } else {
      buffer.write('?');
    }
  }

  return buffer.toString();
}

/// Loads the brand icon and masks it into a circle, returning PNG bytes.
Future<pw.MemoryImage?> _loadRoundLogo() async {
  try {
    final data = await rootBundle.load('assets/images/app_icon.webp');
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: 256);
    final frame = await codec.getNextFrame();
    final source = frame.image;

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final size = source.width.toDouble();
    final rect = ui.Rect.fromLTWH(0, 0, size, size);
    canvas.clipPath(ui.Path()..addOval(rect));
    canvas.drawImage(source, ui.Offset.zero, ui.Paint()..filterQuality = ui.FilterQuality.high);

    final picture = recorder.endRecording();
    final rounded = await picture.toImage(source.width, source.height);
    final png = await rounded.toByteData(format: ui.ImageByteFormat.png);

    rounded.dispose();
    picture.dispose();
    source.dispose();
    codec.dispose();

    if (png == null) return null;
    return pw.MemoryImage(png.buffer.asUint8List());
  } catch (_) {
    return null;
  }
}

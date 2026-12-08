import 'package:flutter_test/flutter_test.dart';
import 'package:optsam_fundus_pro/models.dart';
import 'package:optsam_fundus_pro/report_pdf.dart';

void main() {
  testWidgets('builds a PDF with the brand header', (tester) async {
    final result = AnalyzeResult.fromJson({
      'status': 'ok',
      'prediction': {
        'label_id': 2,
        'label': 'Moderate NPDR',
        'confidence': 0.86,
        'probabilities': {'0': 0.06, '1': 0.08, '2': 0.86},
        'clinical': {
          'anatomy': {'eye_laterality': 'Left Eye'},
          'biomarkers': {'referable_probability': 0.91},
          'urgency': 'Moderate',
          'clinical_findings': ['Microaneurysms detected.'],
        },
      },
      'quality': {
        'checks': [
          {'name': 'Focus', 'status': 'warn', 'detail': 'Soft image.'},
        ],
      },
      'disclaimer': 'Research prototype.',
      'processed_at': '2026-12-07T09:42:00Z',
    });

    final bytes = await tester.runAsync(() => buildReportPdfBytes(result));

    expect(bytes, isNotNull);
    expect(bytes!.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}

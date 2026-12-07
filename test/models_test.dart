import 'package:flutter_test/flutter_test.dart';
import 'package:optsam_fundus_pro/models.dart';

void main() {
  group('GradeInfo', () {
    test('maps label ids 0-4 to ICDR grades', () {
      expect(GradeInfo.fromLabelId(0)?.shortLabel, 'No DR');
      expect(GradeInfo.fromLabelId(1)?.shortLabel, 'Mild NPDR');
      expect(GradeInfo.fromLabelId(2)?.shortLabel, 'Moderate NPDR');
      expect(GradeInfo.fromLabelId(3)?.shortLabel, 'Severe NPDR');
      expect(GradeInfo.fromLabelId(4)?.shortLabel, 'Proliferative DR');
    });

    test('handles out-of-range and null ids', () {
      expect(GradeInfo.fromLabelId(null), isNull);
      expect(GradeInfo.fromLabelId(-1), isNull);
      expect(GradeInfo.fromLabelId(9), isNull);
    });

    test('parses label strings', () {
      expect(GradeInfo.fromLabel('Moderate NPDR')?.id, 2);
      expect(GradeInfo.fromLabel('Proliferative DR')?.id, 4);
      expect(GradeInfo.fromLabel('hakuna dr')?.id, 0);
    });
  });

  group('AnalyzeResult', () {
    test('parses a successful prediction response', () {
      final json = {
        'status': 'ok',
        'prediction': {
          'label_id': 2,
          'label': 'Moderate NPDR',
          'confidence': 0.86,
          'uncertain': false,
          'probabilities': {'0': 0.06, '1': 0.08, '2': 0.86},
          'clinical': {
            'anatomy': {'eye_laterality': 'Left Eye'},
            'biomarkers': {'referable_probability': 0.91},
            'urgency': 'Moderate',
            'clinical_findings': ['Microaneurysms detected.', 'No PDR signs.'],
          },
        },
        'quality': {
          'checks': [
            {'name': 'Resolution', 'status': 'pass', 'detail': 'Good'},
            {'name': 'Blur', 'status': 'warn', 'detail': 'Slightly soft'},
          ],
        },
        'disclaimer': 'Research prototype.',
        'processed_at': '2026-12-07T16:27:09.933154+00:00',
      };

      final r = AnalyzeResult.fromJson(json);
      expect(r.rejected, isFalse);
      expect(r.labelId, 2);
      expect(r.confidence, closeTo(0.86, 1e-9));
      expect(r.probabilities['2'], closeTo(0.86, 1e-9));
      expect(r.eyeLaterality, 'Left Eye');
      expect(r.referableProbability, closeTo(0.91, 1e-9));
      expect(r.urgency, 'Moderate');
      expect(r.qualityChecks, hasLength(2));
      expect(r.qualityChecks.first.isPass, isTrue);
      expect(r.qualityChecks.last.isPass, isFalse);
      expect(r.clinicalFindings, hasLength(2));
      expect(r.clinicalFindings.first, 'Microaneurysms detected.');
      expect(r.grade?.shortLabel, 'Moderate NPDR');
    });

    test('parses a rejection response with no prediction', () {
      final json = {
        'status': 'rejected',
        'prediction': null,
        'rejection_reasons': ['The image does not appear to be a retinal fundus photograph.'],
        'disclaimer': 'Research prototype.',
      };

      final r = AnalyzeResult.fromJson(json);
      expect(r.rejected, isTrue);
      expect(r.rejectionReasons, hasLength(1));
      expect(r.labelId, isNull);
      expect(r.grade, isNull);
      expect(r.probabilities, isEmpty);
    });

    test('normalizes confidence expressed as a percentage', () {
      final r = AnalyzeResult.fromJson({
        'prediction': {'label_id': 1, 'confidence': 82.5},
      });
      expect(r.confidence, closeTo(0.825, 1e-9));
    });

    test('tolerates an empty body', () {
      final r = AnalyzeResult.fromJson({});
      expect(r.rejected, isFalse);
      expect(r.confidence, 0);
      expect(r.labelId, isNull);
    });
  });

  group('HistoryEntry', () {
    test('encode/decode roundtrip', () {
      final entry = HistoryEntry(
        id: '123',
        fileName: 'retina.jpg',
        imagePath: '/data/retina.jpg',
        date: DateTime(2026, 12, 7, 9, 42),
        labelId: 2,
        label: 'Moderate NPDR',
        confidence: 0.86,
      );

      final decoded = HistoryEntry.decode(entry.encode());
      expect(decoded, isNotNull);
      expect(decoded!.id, '123');
      expect(decoded.fileName, 'retina.jpg');
      expect(decoded.labelId, 2);
      expect(decoded.confidence, closeTo(0.86, 1e-9));
      expect(decoded.date, DateTime(2026, 12, 7, 9, 42));
    });

    test('decode returns null for corrupt data', () {
      expect(HistoryEntry.decode('not json'), isNull);
      expect(HistoryEntry.decode('{}'), isNull);
    });
  });
}

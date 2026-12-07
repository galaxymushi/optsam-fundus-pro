import 'dart:convert';

/// ICDR grade metadata, mirroring the Optsam Fundus web app protocol.
class GradeInfo {
  final int id;
  final String shortLabel;
  final String labelSw;
  final String timeline;
  final String action;
  final String targets;
  final int severityColor;

  const GradeInfo({
    required this.id,
    required this.shortLabel,
    required this.labelSw,
    required this.timeline,
    required this.action,
    required this.targets,
    required this.severityColor,
  });

  static const List<GradeInfo> grades = [
    GradeInfo(
      id: 0,
      shortLabel: 'No DR',
      labelSw: 'Hakuna Dalili za Retinopathi',
      timeline: 'Uchunguzi wa kurudia baada ya miezi 12',
      action: 'Endelea na huduma za kawaida za afya ya msingi. Hakuna rufaa ya dharura ya daktari wa macho.',
      targets: 'Dhibiti sukari ya damu (HbA1c < 7.0%) na shinikizo la damu (< 130/80 mmHg).',
      severityColor: 0xFF047857,
    ),
    GradeInfo(
      id: 1,
      shortLabel: 'Mild NPDR',
      labelSw: 'Retinopathi ya Awali Kabisa',
      timeline: 'Uchunguzi wa kurudia baada ya miezi 6 hadi 12',
      action: 'Ufuatiliaji wa karibu katika kituo cha afya ya msingi.',
      targets: 'Ukaguzi mkali wa glycemic control na lipid profile kuzuia ugonjwa usisonge mbele.',
      severityColor: 0xFFB45309,
    ),
    GradeInfo(
      id: 2,
      shortLabel: 'Moderate NPDR',
      labelSw: 'Retinopathi ya Wastani',
      timeline: 'Rufaa ya kawaida ndani ya miezi 3 hadi 6 kwa mtaalamu wa macho',
      action: 'Rufaa kwa daktari wa macho kwa uchunguzi kamili wa macho yaliyotanuliwa na kipimo cha OCT.',
      targets: 'Daktari wa kisukari ahusishe marekebisho ya dozi ya dawa za kisukari.',
      severityColor: 0xFFC2410C,
    ),
    GradeInfo(
      id: 3,
      shortLabel: 'Severe NPDR',
      labelSw: 'Retinopathi Kali Isiyo ya Mishipa Mipya',
      timeline: 'Rufaa ya haraka ndani ya siku 14 hadi 30',
      action: 'Hatari kubwa ya kugeuka upofu ndani ya miezi 12 bila ufuatiliaji wa daktari bingwa wa vitreoretina.',
      targets: 'Maandalizi ya matibabu kabla ya mishipa mipya kuanza kuota.',
      severityColor: 0xFFB91C1C,
    ),
    GradeInfo(
      id: 4,
      shortLabel: 'Proliferative DR',
      labelSw: 'Retinopathi Hatari ya Mishipa Mipya',
      timeline: 'Rufaa ya dharura ndani ya masaa 48 hadi 72',
      action: 'Dharura ya kitabibu! Ukuaji wa mishipa haramu unahatarisha retina kubomoka. Inahitaji Laser (PRP) au sindano za Anti-VEGF mara moja.',
      targets: 'Kusitisha uharibifu wa uoni kabla haujawa wa kudumu.',
      severityColor: 0xFF991B1B,
    ),
  ];

  static GradeInfo? fromLabelId(int? id) {
    if (id == null || id < 0 || id >= grades.length) return null;
    return grades[id];
  }

  static GradeInfo? fromLabel(String raw) {
    final v = raw.toLowerCase();
    for (final g in grades) {
      if (v.contains(g.shortLabel.toLowerCase())) return g;
    }
    if (v.contains('hakuna')) return grades[0];
    if (v.contains('no') && v.contains('dr')) return grades[0];
    if (v.contains('awali') || v.contains('mild')) return grades[1];
    if (v.contains('wastani') || v.contains('moderate')) return grades[2];
    if (v.contains('kali') || v.contains('severe')) return grades[3];
    if (v.contains('proliferative') || v.contains('mishipa')) return grades[4];
    return null;
  }
}

class QualityCheck {
  final String name;
  final String status;
  final String detail;

  QualityCheck({required this.name, required this.status, required this.detail});

  factory QualityCheck.fromJson(Map<String, dynamic> json) {
    return QualityCheck(
      name: (json['name'] ?? json['check'] ?? 'Ukaguzi').toString(),
      status: (json['status'] ?? (json['passed'] == true ? 'pass' : 'warn')).toString(),
      detail: (json['detail'] ?? json['message'] ?? '').toString(),
    );
  }

  bool get isPass => status.toLowerCase() == 'pass' || status.toLowerCase() == 'ok';
}

class AnalyzeResult {
  final String status;
  final int? labelId;
  final String? label;
  final double confidence;
  final bool uncertain;
  final Map<String, double> probabilities;
  final List<String> rejectionReasons;
  final List<QualityCheck> qualityChecks;
  final List<String> clinicalFindings;
  final String? eyeLaterality;
  final double? referableProbability;
  final String? urgency;
  final String? disclaimer;
  final String? processedAt;

  AnalyzeResult({
    required this.status,
    this.labelId,
    this.label,
    required this.confidence,
    required this.uncertain,
    required this.probabilities,
    required this.rejectionReasons,
    required this.qualityChecks,
    this.clinicalFindings = const [],
    this.eyeLaterality,
    this.referableProbability,
    this.urgency,
    this.disclaimer,
    this.processedAt,
  });

  factory AnalyzeResult.fromJson(Map<String, dynamic> json) {
    final prediction = json['prediction'];
    final p = prediction is Map ? prediction : const <String, dynamic>{};

    final probs = <String, double>{};
    final rawProbs = p['probabilities'];
    if (rawProbs is Map) {
      rawProbs.forEach((key, value) {
        probs[key.toString()] = value is num ? value.toDouble() : 0.0;
      });
    }

    final reasons = <String>[];
    final rawReasons = json['rejection_reasons'];
    if (rawReasons is List) {
      for (final r in rawReasons) {
        reasons.add(r.toString());
      }
    }

    final checks = <QualityCheck>[];
    final quality = json['quality'];
    if (quality is Map && quality['checks'] is List) {
      for (final c in quality['checks'] as List) {
        if (c is Map) checks.add(QualityCheck.fromJson(Map<String, dynamic>.from(c)));
      }
    }

    final clinical = p['clinical'];
    final c = clinical is Map ? clinical : const <String, dynamic>{};
    final anatomy = c['anatomy'];
    final a = anatomy is Map ? anatomy : const <String, dynamic>{};
    final biomarkers = c['biomarkers'];
    final b = biomarkers is Map ? biomarkers : const <String, dynamic>{};

    final findings = <String>[];
    final rawFindings = c['clinical_findings'];
    if (rawFindings is List) {
      for (final f in rawFindings) {
        final text = f?.toString().trim() ?? '';
        if (text.isNotEmpty) findings.add(text);
      }
    }

    final confRaw = p['confidence'];
    double conf = confRaw is num ? confRaw.toDouble() : 0.0;
    if (conf > 1) conf = conf / 100.0;

    final labelIdRaw = p['label_id'];
    final int? labelId = labelIdRaw is num ? labelIdRaw.toInt() : int.tryParse(labelIdRaw?.toString() ?? '');

    final refRaw = b['referable_probability'];
    final double? refProb = refRaw is num ? refRaw.toDouble() : null;

    return AnalyzeResult(
      status: (json['status'] ?? (reasons.isNotEmpty ? 'rejected' : 'ok')).toString(),
      labelId: labelId,
      label: p['label']?.toString(),
      confidence: conf,
      uncertain: p['uncertain'] == true,
      probabilities: probs,
      rejectionReasons: reasons,
      qualityChecks: checks,
      clinicalFindings: findings,
      eyeLaterality: a['eye_laterality']?.toString(),
      referableProbability: refProb,
      urgency: c['urgency']?.toString(),
      disclaimer: json['disclaimer']?.toString(),
      processedAt: json['processed_at']?.toString(),
    );
  }

  GradeInfo? get grade => GradeInfo.fromLabelId(labelId) ?? GradeInfo.fromLabel(label ?? '');
  bool get rejected => rejectionReasons.isNotEmpty || status == 'rejected';
}

class HistoryEntry {
  final String id;
  final String fileName;
  final String imagePath;
  final DateTime date;
  final int? labelId;
  final String? label;
  final double confidence;

  HistoryEntry({
    required this.id,
    required this.fileName,
    required this.imagePath,
    required this.date,
    this.labelId,
    this.label,
    required this.confidence,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'imagePath': imagePath,
        'date': date.toIso8601String(),
        'labelId': labelId,
        'label': label,
        'confidence': confidence,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      id: json['id'].toString(),
      fileName: json['fileName'].toString(),
      imagePath: json['imagePath'].toString(),
      date: DateTime.tryParse(json['date'].toString()) ?? DateTime.now(),
      labelId: json['labelId'] is num ? (json['labelId'] as num).toInt() : null,
      label: json['label']?.toString(),
      confidence: json['confidence'] is num ? (json['confidence'] as num).toDouble() : 0,
    );
  }

  String encode() => jsonEncode(toJson());

  static HistoryEntry? decode(String raw) {
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      if (json['fileName'] == null || json['imagePath'] == null || json['date'] == null) {
        return null;
      }
      return HistoryEntry.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}

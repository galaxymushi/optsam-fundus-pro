import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ResultsScreen extends StatelessWidget {
  final AppState app;
  final VoidCallback onNewScreening;
  const ResultsScreen({super.key, required this.app, required this.onNewScreening});

  @override
  Widget build(BuildContext context) {
    if (app.isAnalyzing) {
      return _ProgressView();
    }

    final result = app.latestResult;
    if (result == null) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Matokeo', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          AppCard(
            child: Text(
              'Hakuna matokeo bado. Chagua picha kwenye kichupo cha Chunguza kisha uchanganue.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Matokeo', style: Theme.of(context).textTheme.headlineMedium),
            if (result.processedAt != null)
              Text(
                _timeLabel(result.processedAt!),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (app.latestImage != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Image.file(app.latestImage!, height: 170, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 14),
        ],
        if (result.rejected) _RejectionCard(result: result) else _SeverityCard(result: result),
        const SizedBox(height: 12),
        if (!result.rejected) ...[
          if (result.probabilities.isNotEmpty) ...[
            _ProbabilityCard(result: result),
            const SizedBox(height: 12),
          ],
          _ClinicalCard(result: result),
          const SizedBox(height: 12),
        ],
        if (result.qualityChecks.isNotEmpty) ...[
          _QualityCard(checks: result.qualityChecks),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _copySummary(context, result),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                icon: const Icon(Icons.copy_all_outlined, size: 16),
                label: const Text('Nakili'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: onNewScreening,
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                icon: const Icon(Icons.add_circle_outline, size: 16),
                label: const Text('Uchunguzi mpya', maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DisclaimerNote(text: result.disclaimer),
      ],
    );
  }

  void _copySummary(BuildContext context, AnalyzeResult result) {
    final grade = result.grade;
    final conf = (result.confidence * 100).toStringAsFixed(1);
    final summary = 'Optsam Fundus AI Screening\n'
        'Grade: ${result.labelId ?? '-'} (${grade?.shortLabel ?? result.label ?? '-'})\n'
        'Uhakika: $conf%\n'
        'Ushauri: ${grade?.timeline ?? '-'}\n'
        'Hii ni msaada wa uchunguzi, si utambuzi wa mwisho.';
    Clipboard.setData(ClipboardData(text: summary));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Muhtasari umenakiliwa. Unaweza kuushare.')),
    );
  }

  String _timeLabel(String iso) {
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return '';
    return DateFormat('dd MMM yyyy, HH:mm').format(parsed);
  }
}

class _ProgressView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Inachanganua picha...', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Mfumo wa Optsam Fundus unachambua picha yako.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeverityCard extends StatelessWidget {
  final AnalyzeResult result;
  const _SeverityCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final grade = result.grade;
    final color = Color(grade?.severityColor ?? 0xFF92400E);
    final conf = (result.confidence * 100).clamp(0, 100).toStringAsFixed(1);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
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
                    Text(
                      'GRADE ${result.labelId ?? '-'} · ICDR / ETDRS',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      grade?.shortLabel ?? result.label ?? 'Matokeo',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      grade?.labelSw ?? '',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$conf%',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w800),
                  ),
                  Text('Uhakika',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint)),
                ],
              ),
            ],
          ),
          if (result.uncertain) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warningSoft,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Text(
                'Uhakika ni mdogo kwa picha hii. Mtaalamu anashauriwa kuangalia picha halisi.',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: const Color(0xFF92400E), height: 1.5),
              ),
            ),
          ],
          if (grade != null) ...[
            const SizedBox(height: 12),
            _ProtocolRow(icon: Icons.schedule, text: grade.timeline),
            const SizedBox(height: 8),
            _ProtocolRow(icon: Icons.medical_services_outlined, text: grade.action),
            const SizedBox(height: 8),
            _ProtocolRow(icon: Icons.monitor_heart_outlined, text: grade.targets),
          ],
        ],
      ),
    );
  }
}

class _ProtocolRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ProtocolRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.teal),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkSoft, height: 1.55),
          ),
        ),
      ],
    );
  }
}

class _RejectionCard extends StatelessWidget {
  final AnalyzeResult result;
  const _RejectionCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.danger, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Picha haikuchambuliwa',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.danger),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...result.rejectionReasons.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '• $r',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: const Color(0xFF7F1D1D), height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Hakuna utabiri wa ugonjwa uliotolewa. Tafadhali tumia picha wazi ya fundus kutoka kwa kamera ya retina.',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: const Color(0xFF9A3412), height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _ProbabilityCard extends StatelessWidget {
  final AnalyzeResult result;
  const _ProbabilityCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final entries = result.probabilities.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final grade = result.grade;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Uwezekano kwa kila kiwango', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Matokeo ya modeli (sio uhakika wa kitabibu)',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint),
          ),
          const SizedBox(height: 12),
          ...entries.map((e) {
            final info = GradeInfo.fromLabelId(int.tryParse(e.key));
            final isTop = info?.id != null && info?.id == grade?.id;
            return ProbabilityBar(
              label: info?.shortLabel ?? e.key,
              value: e.value,
              highlight: isTop,
              highlightColor: isTop ? Color(grade!.severityColor) : null,
            );
          }),
        ],
      ),
    );
  }
}

class _ClinicalCard extends StatelessWidget {
  final AnalyzeResult result;
  const _ClinicalCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final ref = result.referableProbability;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Muhtasari wa kliniki', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  label: 'Rufaa',
                  value: ref != null ? '${(ref * 100).toStringAsFixed(0)}%' : '—',
                  sub: 'Referable DR',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricTile(
                  label: 'Jicho',
                  value: result.eyeLaterality ?? '—',
                  sub: 'Laterality',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: MetricTile(
                  label: 'Dharura',
                  value: result.urgency ?? 'Kawaida',
                  sub: 'Triage',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QualityCard extends StatelessWidget {
  final List<QualityCheck> checks;
  const _QualityCard({required this.checks});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ubora wa picha', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          ...checks.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: QualityRow(
                title: c.name,
                detail: c.detail,
                pass: c.isPass,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

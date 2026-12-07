import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class HistoryScreen extends StatelessWidget {
  final AppState app;
  const HistoryScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final history = app.history;
    final safe = history.where((h) => (h.labelId ?? 0) == 0).length;
    final followUp = history.length - safe;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Historia', style: Theme.of(context).textTheme.headlineMedium),
                Text('Uchunguzi uliohifadhiwa kwenye kifaa',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkSoft)),
              ],
            ),
            if (history.isNotEmpty)
              TextButton(
                onPressed: () => _confirmClear(context),
                child: const Text('Futa yote'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _SummaryPill(value: '${history.length}', label: 'Jumla')),
            const SizedBox(width: 8),
            Expanded(child: _SummaryPill(value: '$safe', label: 'Salama', color: AppColors.success)),
            const SizedBox(width: 8),
            Expanded(child: _SummaryPill(value: '$followUp', label: 'Ufuatiliaji', color: const Color(0xFF92400E))),
          ],
        ),
        const SizedBox(height: 14),
        if (history.isEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hakuna historia bado', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Baada ya kuchanganua picha, matokeo yataonekana hapa.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft),
                ),
              ],
            ),
          )
        else
          ...history.map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _HistoryTile(entry: entry),
              )),
      ],
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Futa historia yote?'),
        content: const Text(
          'Uchunguzi wote uliohifadhiwa kwenye kifaa utaondolewa. Hatua hii haiwezi kutenduliwa.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Ghairi')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.of(ctx).pop();
              app.clearHistory();
            },
            child: const Text('Futa historia'),
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String value;
  final String label;
  final Color? color;
  const _SummaryPill({required this.value, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color ?? AppColors.ink,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                  color: AppColors.inkFaint,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final HistoryEntry entry;
  const _HistoryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final grade = GradeInfo.fromLabelId(entry.labelId) ?? GradeInfo.fromLabel(entry.label ?? '');
    final conf = (entry.confidence * 100).clamp(0, 100).toInt();
    final color = Color(grade?.severityColor ?? 0xFF52656B);
    final file = File(entry.imagePath);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: file.existsSync()
                ? Image.file(file, width: 52, height: 52, fit: BoxFit.cover)
                : Container(
                    width: 52,
                    height: 52,
                    color: AppColors.tealSoft,
                    child: const Icon(Icons.remove_red_eye_outlined, color: AppColors.teal),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('dd MMM yyyy, HH:mm').format(entry.date),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '${grade?.shortLabel ?? entry.label ?? 'Matokeo'} · $conf%',
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: color),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.inkFaint, size: 18),
        ],
      ),
    );
  }
}

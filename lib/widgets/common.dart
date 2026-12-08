import 'package:flutter/material.dart';

import '../theme.dart';

/// Circular Optsam brand mark.
class OptsamLogo extends StatelessWidget {
  final double size;
  const OptsamLogo({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.15)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset('assets/images/app_icon.webp', fit: BoxFit.cover),
    );
  }
}

/// Small pill showing API/model availability.
class StatusPill extends StatelessWidget {
  final bool? ready; // null = checking
  const StatusPill({super.key, required this.ready});

  @override
  Widget build(BuildContext context) {
    final (label, color) = ready == null
        ? ('Inakagua...', AppColors.warning)
        : ready!
            ? ('API Tayari', AppColors.success)
            : ('Offline', AppColors.danger);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Uppercase section label.
class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.inkFaint,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
    );
  }
}

/// Rounded card with the standard Optsam surface style.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Border? border;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: border ?? Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x0D0A1D26), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

/// Quality check row with icon + text (never colour alone).
class QualityRow extends StatelessWidget {
  final String title;
  final String detail;
  final bool pass;
  const QualityRow({super.key, required this.title, required this.detail, this.pass = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          pass ? Icons.check_circle_outline : Icons.error_outline,
          size: 18,
          color: pass ? AppColors.success : AppColors.warning,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
              if (detail.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(detail, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkSoft, height: 1.5)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Label + value metric block.
class MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  const MetricTile({super.key, required this.label, required this.value, this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                  color: AppColors.inkFaint,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
          ),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(sub!, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9.5, color: AppColors.inkSoft)),
          ],
        ],
      ),
    );
  }
}

/// Probability bar row.
class ProbabilityBar extends StatelessWidget {
  final String label;
  final double value; // 0..1
  final bool highlight;
  final Color? highlightColor;
  const ProbabilityBar({
    super.key,
    required this.label,
    required this.value,
    this.highlight = false,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (value * 100).clamp(0, 100);
    final color = highlight ? (highlightColor ?? AppColors.teal) : const Color(0xFFC9D6DD);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9.5, color: AppColors.inkSoft),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: pct / 100,
                minHeight: 8,
                backgroundColor: const Color(0xFFECE7DB),
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text(
              '${pct.toInt()}%',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Disclosure note (medical safety).
class DisclaimerNote extends StatelessWidget {
  final String? text;
  const DisclaimerNote({super.key, this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        text ??
            'Onyo: Matokeo haya ni msaada wa uchunguzi tu. Siyo utambuzi wa mwisho wa kitabibu. Thibitisha na mtaalamu wa macho.',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkSoft, height: 1.6),
      ),
    );
  }
}

/// Short, factual privacy note shared by the welcome and settings screens.
Future<void> showPrivacyDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Sera ya faragha'),
      content: const SingleChildScrollView(
        child: Text(
          'Picha unazochagua hutumwa kwa API ya Optsam kwa ajili ya uchambuzi tu. '
          'Historia ya uchunguzi huhifadhiwa kwenye kifaa chako, na unaweza kuifuta wakati wowote. '
          'App haihifadhi key ya API ndani yake.',
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Sawa')),
      ],
    ),
  );
}

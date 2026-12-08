import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            const Align(
                              alignment: Alignment.centerRight,
                              child: _LangPill(),
                            ),
                            const SizedBox(height: 24),
                            const OptsamLogo(size: 176),
                            const SizedBox(height: 24),
                            Text(
                              'KARIBU',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: AppColors.teal,
                                    letterSpacing: 1.6,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Text.rich(
                              TextSpan(
                                text: 'Optsam ',
                                style: const TextStyle(color: AppColors.ink),
                                children: const [
                                  TextSpan(text: 'Fundus', style: TextStyle(color: AppColors.teal)),
                                ],
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 38, height: 1.08),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Uchunguzi wa retina kwa msaada wa AI. Piga picha, pata matokeo, na hifadhi historia kwa usalama.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.inkSoft, height: 1.7),
                            ),
                            const SizedBox(height: 24),
                            const _FeatureRow(text: 'Piga au pakia picha ya fundus.'),
                            const SizedBox(height: 10),
                            const _FeatureRow(text: 'Pata uchambuzi wa AI wa Optsam Fundus.'),
                            const SizedBox(height: 10),
                            const _FeatureRow(text: 'Hifadhi historia ya uchunguzi kwenye kifaa.'),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: FilledButton(
                                  onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                                  child: const Text(
                                    'Anza uchunguzi',
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Matokeo ni msaada wa uchunguzi, si utambuzi wa mwisho.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.inkFaint),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '© 2026 Optsam Fundus · Haki zote zimehifadhiwa.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: AppColors.inkFaint, fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.tealSoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        'SW / EN',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.tealDark,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String text;
  const _FeatureRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 7),
          width: 8,
          height: 8,
          decoration: const BoxDecoration(color: AppColors.teal, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkSoft, height: 1.5),
          ),
        ),
      ],
    );
  }
}

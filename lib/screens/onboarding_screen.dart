import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_logo.dart';

/// Professional 3-slide onboarding experience introducing Cairn's core workflow.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _pageIndex = 0;

  static const _totalSlides = 3;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacementNamed(CairnRoutes.welcome);
  }

  void _nextSlide() {
    if (_pageIndex < _totalSlides - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _totalSlides - 1;

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with Cairn brand + Skip button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CairnSpacing.screenHorizontal,
                vertical: 12,
              ),
              child: Row(
                children: [
                  const CairnLogo(size: 28),
                  const SizedBox(width: 10),
                  Text('Cairn', style: CairnTypography.brandTitle(size: 22)),
                  const Spacer(),
                  if (!isLast)
                    TextButton(
                      onPressed: _finishOnboarding,
                      style: TextButton.styleFrom(
                        foregroundColor: CairnColors.textSecondary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                      ),
                      child: Text(
                        'Skip',
                        style: CairnTypography.subtitle(
                          color: CairnColors.textSecondary,
                        ).copyWith(fontSize: 14.5),
                      ),
                    ),
                ],
              ),
            ),

            // Interactive slides
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                children: const [
                  _OnboardingSlide(
                    eyebrow: 'SKILL-FIRST MATCHING',
                    title: 'Join teams that actually need your skills',
                    description:
                        'Rate what you know and Cairn matches you with real teams missing your exact stack—no random group chats.',
                    illustration: _MatchPreviewGraphic(),
                  ),
                  _OnboardingSlide(
                    eyebrow: 'LOCKED AI BRIEFS',
                    title: 'One clear brief.\nA fixed deadline.',
                    description:
                        'Cairn AI writes a tailored project brief with concrete requirements and milestones so your team ships on time.',
                    illustration: _BriefPreviewGraphic(),
                  ),
                  _OnboardingSlide(
                    eyebrow: 'VERIFIED GROWTH',
                    title: 'Ship real projects.\nGrow what matters.',
                    description:
                        'Get AI code & delivery reviews out of 10, unlock personalized learning insights, and qualify for paid company projects.',
                    illustration: _GrowthPreviewGraphic(),
                  ),
                ],
              ),
            ),

            // Page indicator + CTA footer
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CairnSpacing.screenHorizontal,
                8,
                CairnSpacing.screenHorizontal,
                20,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_totalSlides, (i) {
                      final active = i == _pageIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? CairnColors.primary
                              : CairnColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(CairnRadius.pill),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),
                  CairnPrimaryButton(
                    label: isLast ? 'Get started' : 'Continue',
                    onPressed: _nextSlide,
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => Navigator.of(context)
                        .pushReplacementNamed(CairnRoutes.signin),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: RichText(
                        text: TextSpan(
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                          children: [
                            const TextSpan(text: 'Already have an account? '),
                            TextSpan(
                              text: 'Sign in',
                              style: CairnTypography.subtitle(
                                color: CairnColors.primary,
                              ).copyWith(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.illustration,
  });

  final String eyebrow;
  final String title;
  final String description;
  final Widget illustration;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: CairnSpacing.screenHorizontal,
        vertical: 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.2),
                radius: 1.0,
                colors: [
                  CairnColors.primary.withValues(alpha: 0.14),
                  CairnColors.surface,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: CairnColors.border),
            ),
            child: illustration,
          ),
          const SizedBox(height: 28),
          CairnBadge(
            label: eyebrow,
            tone: CairnBadgeTone.emerald,
            leading: const CairnSparkleIcon(size: 13),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: CairnTypography.displayLarge(),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: CairnTypography.bodyLarge(color: CairnColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MatchPreviewGraphic extends StatelessWidget {
  const _MatchPreviewGraphic();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CairnCard(
          variant: CairnCardVariant.emeraldTint,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Store analytics', style: CairnTypography.title()),
                  ),
                  const CairnBadge(
                    label: '92% match',
                    tone: CairnBadgeTone.emerald,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Data · Intermediate · 3 of 4 members',
                style: CairnTypography.body(color: CairnColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: const [
                        CairnBadge(label: 'Needs Backend', tone: CairnBadgeTone.amber),
                        CairnBadge(label: 'Needs Python', tone: CairnBadgeTone.amber),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CairnAvatarStack(
                    members: [
                      (letter: 'S', color: CairnColors.avatarPlum),
                      (letter: 'K', color: CairnColors.avatarPurple),
                      (letter: 'N', color: CairnColors.avatarOlive),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CairnCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const CairnSparkleIcon(size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your Python & SQL skills fill their exact gap.',
                  style: CairnTypography.body(color: CairnColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BriefPreviewGraphic extends StatelessWidget {
  const _BriefPreviewGraphic();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CairnCard(
          variant: CairnCardVariant.emeraldTint,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Flexible(
                    child: CairnBadge(
                      label: 'Written by Cairn AI',
                      tone: CairnBadgeTone.emerald,
                      leading: CairnSparkleIcon(size: 13),
                    ),
                  ),
                  SizedBox(width: 8),
                  CairnBadge(
                    label: 'Locked',
                    tone: CairnBadgeTone.red,
                    leading: Icon(
                      Icons.lock_outline_rounded,
                      size: 13,
                      color: CairnColors.redBadgeText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('Inventory Pulse', style: CairnTypography.headline()),
              const SizedBox(height: 8),
              const CairnProgressBar(value: 0.55),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Milestone 2 of 4',
                      style: CairnTypography.body(color: CairnColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '19 days left',
                    style: CairnTypography.badge(color: CairnColors.primary),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CairnCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const CairnNumberBadge(number: 1, emerald: true),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Sales import from CSV & REST API with tests',
                  style: CairnTypography.body(color: CairnColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GrowthPreviewGraphic extends StatelessWidget {
  const _GrowthPreviewGraphic();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CairnCard(
          variant: CairnCardVariant.emeraldTint,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CairnCircularScoreGauge(score: 8.4, size: 78),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Verified delivery', style: CairnTypography.title()),
                    const SizedBox(height: 4),
                    Text(
                      'Every shipped project builds proof companies can trust.',
                      style: CairnTypography.body(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CairnCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Nile Labs · Retail dashboard',
                  style: CairnTypography.subtitle(),
                ),
              ),
              const CairnBadge(
                label: '88% match',
                tone: CairnBadgeTone.emerald,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

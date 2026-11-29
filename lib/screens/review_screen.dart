import 'package:material_ui/material_ui.dart';

import '../data/cairn_demo_data.dart';
import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';

/// Screen 13: Project review preview breakdown synced with submitted requirements.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final review = state.latestReview;

    if (review == null) {
      return Scaffold(
        backgroundColor: CairnColors.background,
        body: SafeArea(top: false,
          bottom: false,
          child: Column(
            children: [
              CairnTopBar.title(
                title: 'Project review preview',
                showBack: true,
                hasUnreadNotifications: state.hasUnreadNotifications,
                onBellTap: () =>
                    Navigator.of(context).pushNamed(CairnRoutes.notifications),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.verified_outlined,
                          size: 64,
                          color: CairnColors.textMuted,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No project review yet',
                          style: CairnTypography.headline(),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Project review previews are currently based on demo checklist data. Evidence-based AI assessment will be available after the evaluation service is connected.',
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final breakdown = <({String label, int score})>[
      (label: 'Matches the brief', score: review.briefMatch),
      (label: 'Code quality', score: review.codeQuality),
      (label: 'Tests', score: review.testsScore),
      (label: 'Delivered on time', score: review.onTimeScore),
    ];

    final contributions = <({TeamMember member, String name, int pct})>[
      (
        member: TeamMember(
          name: state.firstName,
          letter: state.firstName[0],
          color: CairnColors.avatarBlue,
          role: 'You',
        ),
        name: 'You',
        pct: 34,
      ),
      (member: CairnDemoData.sara, name: 'Sara', pct: 27),
      (member: CairnDemoData.karim, name: 'Karim', pct: 22),
      (member: CairnDemoData.nour, name: 'Nour', pct: 17),
    ];

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Project review preview',
              showBack: true,
              hasUnreadNotifications: state.hasUnreadNotifications,
              onBellTap: () =>
                  Navigator.of(context).pushNamed(CairnRoutes.notifications),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  CairnSpacing.screenHorizontal,
                  8,
                  CairnSpacing.screenHorizontal,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CairnCard(
                      variant: CairnCardVariant.emeraldTint,
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          CairnCircularScoreGauge(score: review.score),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sample evaluation',
                                  style: CairnTypography.title(),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${review.projectTitle} · ${review.metCount} of ${review.totalCount} checklist items were self-checked. This is a demo score, not a verified AI assessment.',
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
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'DEMO SCORE BREAKDOWN'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < breakdown.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 126,
                                    child: Text(
                                      breakdown[i].label,
                                      style: CairnTypography.bodyLarge(),
                                    ),
                                  ),
                                  Expanded(
                                    child: CairnProgressBar(
                                      value: breakdown[i].score / 100.0,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  SizedBox(
                                    width: 30,
                                    child: Text(
                                      '${breakdown[i].score}',
                                      textAlign: TextAlign.right,
                                      style: CairnTypography.body(
                                        color: CairnColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'SAMPLE CONTRIBUTION SPLIT'),
                    const SizedBox(height: 8),
                    Text(
                      'Illustrative demo values only. Individual contribution is not verified until GitHub activity, task history, and role-appropriate artifacts are connected.',
                      style: CairnTypography.body(color: CairnColors.textSecondary),
                    ),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Column(
                        children: [
                          for (final c in contributions)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  CairnAvatar(
                                    letter: c.member.letter,
                                    color: c.member.color,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 10),
                                  SizedBox(
                                    width: 64,
                                    child: Text(
                                      c.name,
                                      style: CairnTypography.bodyLarge(),
                                    ),
                                  ),
                                  Expanded(
                                    child: CairnProgressBar(
                                      value: (c.pct / 52.0).clamp(0.0, 1.0),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  SizedBox(
                                    width: 36,
                                    child: Text(
                                      '${c.pct}%',
                                      textAlign: TextAlign.right,
                                      style: CairnTypography.body(
                                        color: CairnColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'NEXT'),
                    const SizedBox(height: 12),
                    CairnPrimaryButton(
                      label: 'View my profile',
                      onPressed: () =>
                          Navigator.of(context).pushNamedAndRemoveUntil(
                        CairnRoutes.shell,
                        (r) => false,
                        arguments: CairnTab.profile,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.project,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

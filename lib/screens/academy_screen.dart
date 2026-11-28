import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_cards.dart';

/// Screen 24: Academy dashboard — Delta Academy · Cohort 7.
class AcademyScreen extends StatelessWidget {
  const AcademyScreen({super.key});

  static const _coverage = <({String label, int pct, Color color})>[
    (label: 'Backend', pct: 78, color: CairnColors.primary),
    (label: 'Frontend', pct: 64, color: CairnColors.primary),
    (label: 'Testing', pct: 31, color: CairnColors.amberBadgeText),
    (label: 'DevOps', pct: 24, color: CairnColors.amberBadgeText),
  ];

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Academy dashboard',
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
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          const CairnBadge(
                            label: 'For academies',
                            tone: CairnBadgeTone.blue,
                          ),
                          Text(
                            'Spring 2026 cohort',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Delta Academy · Cohort 7',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        Expanded(
                          child: _AcademyStatBox(
                            value: '42',
                            label: 'learners',
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _AcademyStatBox(
                            value: '11',
                            label: 'teams',
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _AcademyStatBox(
                            value: '86%',
                            label: 'on track',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'SKILL COVERAGE'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Column(
                        children: [
                          for (final c in _coverage)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 104,
                                    child: Text(
                                      c.label,
                                      style: CairnTypography.bodyLarge(),
                                    ),
                                  ),
                                  Expanded(
                                    child: CairnProgressBar(
                                      value: c.pct / 100.0,
                                      color: c.color,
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
                    const CairnSectionHeader(title: 'TEAMS NEEDING ATTENTION'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          _AttentionRow(
                            title: 'Clinic booking',
                            subtitle: 'Behind milestone 2',
                            onWatchTap: () => Navigator.of(context)
                                .pushNamed(CairnRoutes.teamDetail),
                          ),
                          const Divider(
                            height: 1,
                            color: CairnColors.borderSubtle,
                          ),
                          _AttentionRow(
                            title: 'Study planner AI',
                            subtitle: 'Missing one skill',
                            onWatchTap: () => Navigator.of(context)
                                .pushNamed(CairnRoutes.teamDetail),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    CairnCard(
                      variant: CairnCardVariant.emeraldTint,
                      onTap: () => Navigator.of(context)
                          .pushNamed(CairnRoutes.competitions),
                      child: Row(
                        children: [
                          const CairnIconBox(
                            backgroundColor: CairnColors.emeraldIconBg,
                            child: Icon(
                              Icons.emoji_events_outlined,
                              size: 20,
                              color: CairnColors.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Competition under your name',
                                  style: CairnTypography.subtitle(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Run a Delta Academy build week for your cohort.',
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.profile,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

class _AcademyStatBox extends StatelessWidget {
  const _AcademyStatBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return CairnCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: CairnTypography.displayMedium(),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: CairnTypography.body(color: CairnColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.title,
    required this.subtitle,
    required this.onWatchTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onWatchTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: CairnTypography.subtitle()),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: CairnTypography.body(
                    color: CairnColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          CairnBadge(
            label: 'Watch',
            tone: CairnBadgeTone.amber,
            onTap: onWatchTap,
          ),
        ],
      ),
    );
  }
}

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

/// Screen 20: Company projects matched by verified strengths.
class CompaniesScreen extends StatelessWidget {
  const CompaniesScreen({super.key});

  int _computedMatch(CairnAppState state, CompanyProjectItem project) {
    var bonus = 0;
    for (final req in project.skills) {
      final hasSkill = state.skills.any(
        (s) =>
            s.level >= 55 &&
            (s.name.toLowerCase().contains(req.toLowerCase()) ||
                req.toLowerCase().contains(s.name.toLowerCase())),
      );
      if (hasSkill) bonus += 3;
    }
    return (project.matchPercent - 3 + bonus).clamp(60, 99);
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final teamName = state.activeTeam?.name ?? 'Your Team';

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Company projects',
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
                    Text(
                      'Companies post real projects. Cairn matches them to builders by verified strengths.',
                      style: CairnTypography.bodyLarge(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    for (final project in CairnDemoData.companyProjects) ...[
                      Builder(
                        builder: (context) {
                          final applied =
                              state.appliedCompanies.contains(project.title);
                          final matchPct = _computedMatch(state, project);
                          return CairnCard(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        project.title,
                                        style: CairnTypography.title(),
                                      ),
                                    ),
                                    CairnBadge(
                                      label: '$matchPct% match',
                                      tone: CairnBadgeTone.emerald,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${project.company} · budget EGP ${_formatMoney(project.budgetEgp)}',
                                  style: CairnTypography.body(
                                    color: CairnColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: project.skills
                                      .map(
                                        (s) => CairnBadge(
                                          label: s,
                                          tone: CairnBadgeTone.neutral,
                                        ),
                                      )
                                      .toList(),
                                ),
                                const SizedBox(height: 16),
                                CairnSoftButton(
                                  label: applied
                                      ? 'Applied with $teamName'
                                      : 'Apply with $teamName',
                                  onPressed: applied
                                      ? null
                                      : () {
                                          state.applyToCompanyProject(
                                            project.title,
                                          );
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Applied to ${project.title} with $teamName.',
                                              ),
                                            ),
                                          );
                                        },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.home,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }

  String _formatMoney(int value) {
    final s = value.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }
}

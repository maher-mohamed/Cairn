import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';

/// Screen 19: Build Week 02 competitions & leaderboard.
class CompetitionsScreen extends StatelessWidget {
  const CompetitionsScreen({super.key});

  static const _competitionName = 'Build Week 02';

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final registered = state.registeredCompetitions.contains(_competitionName);
    final teamName = state.activeTeam?.name ?? 'Your Team';
    final teamScore = state.latestReview?.score.toStringAsFixed(1) ?? 'N/A';

    final leaderboard = <({int rank, String team, String score, bool highlight})>[
      (rank: 1, team: 'Byte Bakers', score: '9.1', highlight: false),
      (rank: 2, team: 'Delta Squad', score: '8.8', highlight: false),
      (rank: 3, team: teamName, score: teamScore, highlight: true),
    ];

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Competitions',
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
                      variant: CairnCardVariant.amberTint,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: CairnColors.amberBadgeBg,
                              borderRadius:
                                  BorderRadius.circular(CairnRadius.pill),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.emoji_events_outlined,
                                  size: 15,
                                  color: CairnColors.amberBadgeText,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Sponsored by Nile Labs',
                                    style: CairnTypography.badge(
                                      color: CairnColors.amberBadgeText,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _competitionName,
                            style: CairnTypography.displayMedium(),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Same brief for every team. Best AI-reviewed delivery wins.',
                            style: CairnTypography.bodyLarge(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Prize EGP 20,000',
                                  style: CairnTypography.body(
                                    color: CairnColors.textSecondary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Ends in 12 days',
                                  textAlign: TextAlign.right,
                                  style: CairnTypography.body(
                                    color: CairnColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            registered
                                ? '39 teams registered (including $teamName)'
                                : '38 teams registered',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          CairnPrimaryButton(
                            label: registered
                                ? 'Team registered'
                                : 'Register my team',
                            onPressed: registered
                                ? null
                                : () {
                                    state.registerCompetition(_competitionName);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '$teamName registered for $_competitionName!',
                                        ),
                                      ),
                                    );
                                  },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'LEADERBOARD'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < leaderboard.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              child: Row(
                                children: [
                                  CairnNumberBadge(
                                    number: leaderboard[i].rank,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      leaderboard[i].team,
                                      style: CairnTypography.subtitle(),
                                    ),
                                  ),
                                  CairnBadge(
                                    label: leaderboard[i].score,
                                    tone: leaderboard[i].highlight
                                        ? CairnBadgeTone.emerald
                                        : CairnBadgeTone.neutral,
                                  ),
                                ],
                              ),
                            ),
                            if (i < leaderboard.length - 1)
                              const Divider(
                                height: 1,
                                color: CairnColors.borderSubtle,
                              ),
                          ],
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
        currentTab: CairnTab.home,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

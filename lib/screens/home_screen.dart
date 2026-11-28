import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_logo.dart';

/// Screen 05: Home dashboard synced with user's active project, tasks, skills & matches.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onSwitchTab,
  });

  final ValueChanged<CairnTab> onSwitchTab;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final topMatches = state.teams.take(2).toList();
    final totalTasks = state.tasks.length;
    final doneTasks = state.completedTasksCount;
    final topRec = state.insightsRecommendations.isNotEmpty
        ? state.insightsRecommendations.first
        : null;

    return Column(
      children: [
        CairnTopBar.brand(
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
                  '${_greeting()}, ${state.firstName}',
                  style: CairnTypography.displayMedium(),
                ),
                const SizedBox(height: 16),

                // Active project card
                state.activeTeam == null
                    ? CairnCard(
                        variant: CairnCardVariant.emeraldTint,
                        padding: const EdgeInsets.all(18),
                        onTap: () => onSwitchTab(CairnTab.teams),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const CairnBadge(
                              label: 'No active project',
                              tone: CairnBadgeTone.amber,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Ready to build something real?',
                              style: CairnTypography.headline(),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Explore teams needing your skills or start your own project team to get started.',
                              style: CairnTypography.body(
                                color: CairnColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => onSwitchTab(CairnTab.teams),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: CairnColors.primary,
                                      foregroundColor: CairnColors.background,
                                    ),
                                    child: const Text('Explore teams'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                OutlinedButton(
                                  onPressed: () => Navigator.of(context)
                                      .pushNamed(CairnRoutes.createTeam),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: CairnColors.textPrimary,
                                    side: const BorderSide(
                                      color: CairnColors.border,
                                    ),
                                  ),
                                  child: const Text('Start team'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : CairnCard(
                        variant: CairnCardVariant.emeraldTint,
                        padding: const EdgeInsets.all(18),
                        onTap: () => onSwitchTab(CairnTab.project),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const CairnBadge(
                                  label: 'Active project',
                                  tone: CairnBadgeTone.emerald,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      const Icon(
                                        Icons.access_time_rounded,
                                        size: 16,
                                        color: CairnColors.textSecondary,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '${state.daysLeft} days left',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                            const SizedBox(height: 14),
                            Text(
                              state.activeTeam?.name ?? '',
                              style: CairnTypography.headline(),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${state.activeProjectTitle} · Milestone ${state.completedMilestonesCount + 1} of ${state.milestones.length} · fixed deadline',
                              style: CairnTypography.body(
                                color: CairnColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            CairnProgressBar(
                              value: totalTasks == 0 ? 0 : doneTasks / totalTasks,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '$doneTasks of $totalTasks tasks done',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CairnTypography.body(
                                      color: CairnColors.textSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Open workspace',
                                  style: CairnTypography.subtitle(
                                    color: CairnColors.primary,
                                  ).copyWith(fontSize: 14.5),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                const SizedBox(height: 24),
                CairnSectionHeader(
                  title: 'TEAMS MISSING YOUR SKILL',
                  actionLabel: 'See all',
                  onActionTap: () => onSwitchTab(CairnTab.teams),
                ),
                const SizedBox(height: 12),

                for (final team in topMatches) ...[
                  CairnCard(
                    onTap: () => Navigator.of(context).pushNamed(
                      CairnRoutes.teamDetail,
                      arguments: team,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                team.name,
                                style: CairnTypography.title(),
                              ),
                            ),
                            CairnBadge(
                              label: '${state.matchPercentForTeam(team)}% match',
                              tone: CairnBadgeTone.emerald,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: team.needs
                              .map(
                                (need) => CairnBadge(
                                  label: need,
                                  tone: CairnBadgeTone.amber,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Dynamic weekly focus card driven by user's skills/insights
                if (topRec != null)
                  CairnCard(
                    variant: CairnCardVariant.emeraldTint,
                    onTap: () => Navigator.of(context).pushNamed(
                      CairnRoutes.study,
                      arguments: topRec.title,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CairnIconBox(
                          backgroundColor: CairnColors.emeraldIconBg,
                          child: CairnSparkleIcon(size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'This week for you: ${topRec.title}',
                                style: CairnTypography.subtitle(),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                topRec.description,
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
                CairnSectionHeader(
                  title: 'EXPLORE',
                  actionLabel: 'My skills',
                  onActionTap: () =>
                      Navigator.of(context).pushNamed(CairnRoutes.skills),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _ExploreTile(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Mentors',
                        onTap: () => Navigator.of(context)
                            .pushNamed(CairnRoutes.mentors),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ExploreTile(
                        icon: Icons.emoji_events_outlined,
                        label: 'Competitions',
                        onTap: () => Navigator.of(context)
                            .pushNamed(CairnRoutes.competitions),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ExploreTile(
                        icon: Icons.business_center_outlined,
                        label: 'Company projects',
                        onTap: () => Navigator.of(context)
                            .pushNamed(CairnRoutes.companies),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ExploreTile(
                        icon: Icons.school_outlined,
                        label: 'Academy',
                        onTap: () => Navigator.of(context)
                            .pushNamed(CairnRoutes.academy),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ExploreTile extends StatelessWidget {
  const _ExploreTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CairnCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: CairnColors.primary),
          const SizedBox(height: 12),
          Text(
            label,
            style: CairnTypography.subtitle(),
          ),
        ],
      ),
    );
  }
}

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

/// Screen 07: Team detail with live AI fit breakdown, members & real join action.
class TeamDetailScreen extends StatelessWidget {
  const TeamDetailScreen({super.key, this.team});

  final TeamItem? team;

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final requestedTeam = team ?? state.teams.first;
    final t = state.teams.firstWhere(
      (item) => item.id == requestedTeam.id,
      orElse: () => requestedTeam,
    );
    final isCurrentTeam = state.activeTeam?.id == t.id;
    final isCreator = state.isTeamCreator(t.id);
    final hasRequested = state.hasRequestedToJoin(t.id);
    final matchPct = state.matchPercentForTeam(t);

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Team detail',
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
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.name,
                                  style: CairnTypography.displayMedium(),
                                ),
                              ),
                              CairnBadge(
                                label: '$matchPct% profile fit',
                                tone: CairnBadgeTone.emerald,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${t.track} · ${t.level} · ${t.currentMembers} of ${t.maxMembers} members',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Open to every tech track. The team creator reviews join requests and decides when the team is ready to start.',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const CairnSectionHeader(title: 'PROFILE FIT · ADVISORY ONLY'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FitRow(
                            label: 'Track relevance',
                            percent: t.skillGapCovered,
                          ),
                          const SizedBox(height: 16),
                          _FitRow(
                            label: 'Experience context',
                            percent: t.levelFit,
                          ),
                          const SizedBox(height: 16),
                          _FitRow(
                            label: 'Availability context',
                            percent: t.availableHours,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Profile fit is a discovery hint only. It is not a requirement or an admission filter. Every tech track can request to join.',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    CairnSectionHeader(
                      title: 'MEMBERS',
                      actionLabel: isCreator ? 'Join requests' : null,
                      onActionTap: isCreator
                          ? () => Navigator.of(context)
                              .pushNamed(CairnRoutes.joinRequests)
                          : null,
                    ),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < t.members.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                children: [
                                  CairnAvatar(
                                    letter: t.members[i].letter,
                                    color: t.members[i].color,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          t.members[i].name,
                                          style: CairnTypography.subtitle(),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          t.members[i].role,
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
                            if (i < t.members.length - 1)
                              const Divider(
                                height: 1,
                                color: CairnColors.borderSubtle,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (isCurrentTeam &&
                        !state.hasActiveProject &&
                        t.currentMembers < 2) ...[
                      Text(
                        'Accept at least one teammate before starting the project.',
                        style: CairnTypography.body(
                          color: CairnColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    CairnPrimaryButton(
                      label: isCurrentTeam
                          ? (state.hasActiveProject
                              ? 'Open workspace'
                              : 'Start project')
                          : (hasRequested ? 'Request pending' : 'Request to join'),
                      onPressed: isCurrentTeam
                          ? (state.hasActiveProject
                              ? () => Navigator.of(context).pushNamedAndRemoveUntil(
                                    CairnRoutes.shell,
                                    (r) => false,
                                    arguments: CairnTab.project,
                                  )
                              : (t.currentMembers < 2
                                  ? null
                                  : () {
                                      final started =
                                          state.startProjectForActiveTeam();
                                      if (started) {
                                        Navigator.of(context).pushNamed(
                                          CairnRoutes.brief,
                                        );
                                      }
                                    }))
                          : (hasRequested
                              ? null
                              : () {
                                  final sent = state.requestToJoin(t);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        sent
                                            ? 'Join request sent to ${t.name}. The creator must approve it.'
                                            : 'This team is full or you already requested to join.',
                                      ),
                                    ),
                                  );
                                }),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.teams,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

class _FitRow extends StatelessWidget {
  const _FitRow({required this.label, required this.percent});

  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 124,
          child: Text(
            label,
            style: CairnTypography.bodyLarge(),
          ),
        ),
        Expanded(
          child: CairnProgressBar(value: percent / 100.0),
        ),
        const SizedBox(width: 14),
        SizedBox(
          width: 38,
          child: Text(
            '$percent%',
            textAlign: TextAlign.right,
            style: CairnTypography.body(color: CairnColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

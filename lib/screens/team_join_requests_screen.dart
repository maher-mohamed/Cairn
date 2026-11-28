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
import '../widgets/cairn_logo.dart';
import 'empty_state_screen.dart';

/// Team join requests screen backed by [CairnAppState].
class TeamJoinRequestsScreen extends StatelessWidget {
  const TeamJoinRequestsScreen({super.key});

  void _updateStatus(
    BuildContext context,
    CairnAppState state,
    JoinRequestItem item,
    String status,
  ) {
    final index = state.joinRequests.indexWhere(
      (request) => request.id == item.id,
    );
    if (index < 0) return;
    state.updateJoinRequestStatus(index, status);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$status ${item.applicantName}\'s request for ${item.teamName}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final activeTeam = state.activeTeam;
    final allRequests = state.joinRequests;
    final requests = activeTeam != null && state.isTeamCreator(activeTeam.id)
        ? allRequests
            .where(
              (request) =>
                  request.teamName.trim().toLowerCase() ==
                  activeTeam.name.trim().toLowerCase(),
            )
            .toList()
        : allRequests;
    final pendingCount =
        requests.where((request) => request.status == 'Pending').length;

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Join requests',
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
                      'Team join requests',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Review people who requested to join your team. Applicants can come from any tech track.',
                      style: CairnTypography.bodyLarge(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    CairnSectionHeader(
                      title: '$pendingCount PENDING REQUESTS',
                    ),
                    const SizedBox(height: 12),
                    if (requests.isEmpty)
                      CairnEmptyState(
                        icon: Icons.people_outline_rounded,
                        title: 'No join requests',
                        description:
                            'When someone requests to join your team, their profile will appear here for your approval.',
                        actionLabel: 'Browse teams',
                        onAction: () =>
                            Navigator.of(context).pushNamedAndRemoveUntil(
                          CairnRoutes.shell,
                          (r) => false,
                          arguments: CairnTab.teams,
                        ),
                      )
                    else
                      for (var i = 0; i < requests.length; i++) ...[
                        _JoinRequestCard(
                          item: requests[i],
                          onAccept: () =>
                              _updateStatus(context, state, requests[i], 'Accepted'),
                          onDecline: () =>
                              _updateStatus(context, state, requests[i], 'Declined'),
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

class _JoinRequestCard extends StatelessWidget {
  const _JoinRequestCard({
    required this.item,
    required this.onAccept,
    required this.onDecline,
  });

  final JoinRequestItem item;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final isPending = item.status == 'Pending';

    return CairnCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CairnAvatar(
                letter: item.letter,
                color: item.color,
                size: 44,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.applicantName,
                            style: CairnTypography.title(),
                          ),
                        ),
                        CairnBadge(
                          label: '${item.matchPercent}% match',
                          tone: CairnBadgeTone.emerald,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.trackAndSkill} · ${item.timeAgo}',
                      style: CairnTypography.body(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          CairnCard(
            variant: CairnCardVariant.emeraldTint,
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CairnSparkleIcon(size: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'For ${item.teamName}: ${item.aiNote}',
                    style: CairnTypography.body(
                      color: CairnColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (isPending)
            Row(
              children: [
                Expanded(
                  child: CairnSecondaryButton(
                    label: 'Decline',
                    height: 46,
                    onPressed: onDecline,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CairnPrimaryButton(
                    label: 'Accept',
                    height: 46,
                    onPressed: onAccept,
                  ),
                ),
              ],
            )
          else
            CairnBadge(
              label: item.status,
              tone: item.status == 'Accepted'
                  ? CairnBadgeTone.emerald
                  : CairnBadgeTone.red,
            ),
        ],
      ),
    );
  }
}

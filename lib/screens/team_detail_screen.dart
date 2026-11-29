import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/team_record.dart';
import '../navigation/cairn_routes.dart';
import '../repositories/team_repository.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';

/// Team detail backed by live team, membership, and request documents.
class TeamDetailScreen extends StatefulWidget {
  const TeamDetailScreen({super.key, this.team});

  final TeamRecord? team;

  @override
  State<TeamDetailScreen> createState() => _TeamDetailScreenState();
}

class _TeamDetailScreenState extends State<TeamDetailScreen> {
  TeamRepository? _repository;
  TeamRepository get _teamRepository => _repository ??= TeamRepository();
  bool _isRequesting = false;

  Future<void> _requestToJoin(String teamId) async {
    setState(() => _isRequesting = true);
    try {
      await _teamRepository.requestToJoin(teamId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your request was sent to the team creator.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyError(error))),
      );
    } finally {
      if (mounted) setState(() => _isRequesting = false);
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();
    if (message.contains('already have a pending request')) {
      return 'You already have a pending request for this team.';
    }
    if (message.contains('already a member')) {
      return 'You are already a member of this team.';
    }
    if (message.contains('team is full')) {
      return 'This team is full.';
    }
    if (message.contains('not accepting requests')) {
      return 'This team is no longer recruiting.';
    }
    return 'Your request could not be sent. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final appState = CairnStateScope.of(context);
    final initialTeam = widget.team;

    if (initialTeam == null) {
      return _buildMissingTeam(context, appState);
    }

    return StreamBuilder<TeamRecord?>(
      stream: _teamRepository.watchTeam(initialTeam.id),
      builder: (context, teamSnapshot) {
        if (teamSnapshot.hasError) {
          return _buildMessage(
            context,
            appState,
            'Team details could not be loaded',
            'Check your connection and try again.',
          );
        }
        if (!teamSnapshot.hasData) {
          return _buildLoading(context, appState);
        }
        final team = teamSnapshot.data;
        if (team == null) {
          return _buildMessage(
            context,
            appState,
            'This team is no longer available',
            'It may have been removed or archived.',
          );
        }

        return StreamBuilder<List<TeamMemberRecord>>(
          stream: _teamRepository.watchMembers(team.id),
          builder: (context, memberSnapshot) {
            final members = memberSnapshot.data ?? const <TeamMemberRecord>[];
            final uid = FirebaseAuth.instance.currentUser?.uid;
            final isCreator = uid == team.creatorId;
            final isMember = members.any((member) => member.uid == uid);

            return StreamBuilder<TeamJoinRequestRecord?>(
              stream: isMember || isCreator
                  ? const Stream<TeamJoinRequestRecord?>.empty()
                  : _teamRepository.watchMyRequest(team.id),
              builder: (context, requestSnapshot) {
                final request = requestSnapshot.data;
                final hasPendingRequest = request?.status == 'pending';
                final isFull = team.memberCount >= team.maxMembers;

                return Scaffold(
                  backgroundColor: CairnColors.background,
                  body: SafeArea(top: false,
                    bottom: false,
                    child: Column(
                      children: [
                        CairnTopBar.title(
                          title: 'Team detail',
                          showBack: true,
                          hasUnreadNotifications:
                              appState.hasUnreadNotifications,
                          onBellTap: () => Navigator.of(context)
                              .pushNamed(CairnRoutes.notifications),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              team.name,
                                              style: CairnTypography
                                                  .displayMedium(),
                                            ),
                                          ),
                                          CairnBadge(
                                            label: team.isRecruiting
                                                ? 'Recruiting'
                                                : team.status,
                                            tone: team.isRecruiting
                                                ? CairnBadgeTone.emerald
                                                : CairnBadgeTone.neutral,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '${team.memberCount} of ${team.maxMembers} members',
                                        style: CairnTypography.body(
                                          color: CairnColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'This team is open to developers from every tech track. The creator reviews each join request.',
                                        style: CairnTypography.body(
                                          color: CairnColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 22),
                                CairnSectionHeader(
                                  title: 'TEAM MEMBERS',
                                  actionLabel: isCreator ? 'Join requests' : null,
                                  onActionTap: isCreator
                                      ? () => Navigator.of(context).pushNamed(
                                            CairnRoutes.joinRequests,
                                            arguments: team.id,
                                          )
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                CairnCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  child: memberSnapshot.hasError
                                      ? Text(
                                          'Members could not be loaded.',
                                          style: CairnTypography.body(
                                            color: CairnColors.textSecondary,
                                          ),
                                        )
                                      : members.isEmpty
                                          ? Text(
                                              'No member details are available yet.',
                                              style: CairnTypography.body(
                                                color:
                                                    CairnColors.textSecondary,
                                              ),
                                            )
                                          : Column(
                                              children: [
                                                for (var i = 0;
                                                    i < members.length;
                                                    i++) ...[
                                                  Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(vertical: 9),
                                                    child: Row(
                                                      children: [
                                                        CairnAvatar(
                                                          letter: members[i]
                                                                  .displayName
                                                                  .isEmpty
                                                              ? 'C'
                                                              : members[i]
                                                                  .displayName[0]
                                                                  .toUpperCase(),
                                                          color: CairnColors
                                                              .avatarBlue,
                                                        ),
                                                        const SizedBox(
                                                            width: 12),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                members[i]
                                                                    .displayName,
                                                                style:
                                                                    CairnTypography
                                                                        .subtitle(),
                                                              ),
                                                              const SizedBox(
                                                                  height: 2),
                                                              Text(
                                                                members[i].role ==
                                                                        'creator'
                                                                    ? 'Team creator'
                                                                    : 'Member',
                                                                style:
                                                                    CairnTypography
                                                                        .body(
                                                                  color: CairnColors
                                                                      .textSecondary,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  if (i < members.length - 1)
                                                    const Divider(
                                                      height: 1,
                                                      color: CairnColors
                                                          .borderSubtle,
                                                    ),
                                                ],
                                              ],
                                            ),
                                ),
                                const SizedBox(height: 20),
                                if (isCreator)
                                  CairnPrimaryButton(
                                    label: 'Review join requests',
                                    onPressed: () =>
                                        Navigator.of(context).pushNamed(
                                      CairnRoutes.joinRequests,
                                      arguments: team.id,
                                    ),
                                  )
                                else if (isMember)
                                  CairnPrimaryButton(
                                    label: 'You are a team member',
                                    onPressed: null,
                                  )
                                else if (hasPendingRequest)
                                  CairnPrimaryButton(
                                    label: 'Request pending approval',
                                    onPressed: null,
                                  )
                                else
                                  CairnPrimaryButton(
                                    label: _isRequesting
                                        ? 'Sending request...'
                                        : isFull
                                            ? 'Team is full'
                                            : 'Request to join',
                                    onPressed: _isRequesting ||
                                            isFull ||
                                            !team.isRecruiting
                                        ? null
                                        : () => _requestToJoin(team.id),
                                  ),
                                const SizedBox(height: 14),
                                Text(
                                  'Project creation becomes available after the team is ready. Team membership and project participation are tracked separately.',
                                  style: CairnTypography.body(
                                    color: CairnColors.textSecondary,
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
                    currentTab: CairnTab.teams,
                    onSelectTab: (tab) =>
                        Navigator.of(context).pushNamedAndRemoveUntil(
                      CairnRoutes.shell,
                      (route) => false,
                      arguments: tab,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildMissingTeam(BuildContext context, CairnAppState state) {
    return _buildMessage(
      context,
      state,
      'Team not found',
      'Return to the team directory and choose a team.',
    );
  }

  Widget _buildLoading(BuildContext context, CairnAppState state) {
    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        child: Column(
          children: [
            CairnTopBar.title(title: 'Team detail', showBack: true),
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.teams,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (route) => false,
          arguments: tab,
        ),
      ),
    );
  }

  Widget _buildMessage(
    BuildContext context,
    CairnAppState state,
    String title,
    String description,
  ) {
    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        child: Column(
          children: [
            CairnTopBar.title(title: 'Team detail', showBack: true),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: CairnTypography.title()),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        textAlign: TextAlign.center,
                        style: CairnTypography.body(
                          color: CairnColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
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
          (route) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

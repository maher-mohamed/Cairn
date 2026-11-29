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

/// Creator-only join request review, backed by Firestore transactions.
class TeamJoinRequestsScreen extends StatefulWidget {
  const TeamJoinRequestsScreen({super.key, this.teamId = ''});

  final String teamId;

  @override
  State<TeamJoinRequestsScreen> createState() =>
      _TeamJoinRequestsScreenState();
}

class _TeamJoinRequestsScreenState extends State<TeamJoinRequestsScreen> {
  TeamRepository? _repository;
  TeamRepository get _teamRepository => _repository ??= TeamRepository();
  final Set<String> _busyRequestIds = {};

  Future<void> _review(
    TeamJoinRequestRecord request, {
    required bool approve,
  }) async {
    setState(() => _busyRequestIds.add(request.applicantId));
    try {
      await _teamRepository.reviewJoinRequest(
        teamId: widget.teamId,
        applicantId: request.applicantId,
        approve: approve,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? '${request.displayName} was added to the team.'
                : 'Request from ${request.displayName} was declined.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().contains('Only the team creator')
                ? 'Only the team creator can review these requests.'
                : 'The request could not be updated. Refresh and try again.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busyRequestIds.remove(request.applicantId));
      }
    }
  }

  String _dateLabel(DateTime? date) {
    if (date == null) return 'Received recently';
    return 'Received ${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);

    if (widget.teamId.isEmpty) {
      return Scaffold(
        backgroundColor: CairnColors.background,
        body: SafeArea(top: false,
          child: Column(
            children: [
              CairnTopBar.title(
                title: 'Join requests',
                showBack: true,
                hasUnreadNotifications: state.hasUnreadNotifications,
                onBellTap: () => Navigator.of(context)
                    .pushNamed(CairnRoutes.notifications),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(CairnSpacing.screenHorizontal),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Team join requests',
                        style: CairnTypography.displayMedium(),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Open join requests from a team detail page to review applicants.',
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
    }

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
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
                child: StreamBuilder<List<TeamJoinRequestRecord>>(
                  stream: _teamRepository.watchPendingRequests(widget.teamId),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return _buildInfo(
                        'Requests could not be loaded',
                        'Only the team creator can review requests. Check your connection or permissions.',
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 56),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final requests = snapshot.data!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Review applicants',
                          style: CairnTypography.displayMedium(),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Accepting a request adds that person as a member and updates the team capacity in one transaction.',
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        CairnSectionHeader(
                          title: '${requests.length} PENDING REQUESTS',
                        ),
                        const SizedBox(height: 12),
                        if (requests.isEmpty)
                          _buildInfo(
                            'No pending requests',
                            'New requests from developers will appear here.',
                          )
                        else
                          for (final request in requests) ...[
                            _buildRequestCard(request),
                            const SizedBox(height: 14),
                          ],
                      ],
                    );
                  },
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

  Widget _buildInfo(String title, String description) {
    return CairnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: CairnTypography.title()),
          const SizedBox(height: 6),
          Text(
            description,
            style: CairnTypography.body(color: CairnColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(TeamJoinRequestRecord request) {
    final isBusy = _busyRequestIds.contains(request.applicantId);

    return CairnCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CairnAvatar(
                letter: request.displayName.isEmpty
                    ? 'C'
                    : request.displayName[0].toUpperCase(),
                color: CairnColors.avatarPurple,
                size: 44,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.displayName,
                      style: CairnTypography.title(),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _dateLabel(request.createdAt),
                      style: CairnTypography.body(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const CairnBadge(
                label: 'Pending',
                tone: CairnBadgeTone.emerald,
              ),
            ],
          ),
          if (request.message != null && request.message!.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              request.message!,
              style: CairnTypography.body(
                color: CairnColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CairnSecondaryButton(
                  label: isBusy ? 'Please wait' : 'Decline',
                  height: 46,
                  onPressed: isBusy
                      ? null
                      : () => _review(request, approve: false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CairnPrimaryButton(
                  label: isBusy ? 'Please wait' : 'Accept',
                  height: 46,
                  onPressed: isBusy
                      ? null
                      : () => _review(request, approve: true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

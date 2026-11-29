import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/team_record.dart';
import '../navigation/cairn_routes.dart';
import '../repositories/team_repository.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_inputs.dart';
import 'empty_state_screen.dart';

/// Live recruiting-team directory. Only Firestore records are displayed.
class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final _searchCtrl = TextEditingController();
  TeamRepository? _repository;
  bool _showMyTeams = false;
  TeamRepository get _teamRepository => _repository ??= TeamRepository();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<TeamRecord> _filterTeams(List<TeamRecord> teams) {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) return teams;
    return teams
        .where((team) => team.name.toLowerCase().contains(query))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);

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
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Discover'),
                      selected: !_showMyTeams,
                      onSelected: (_) => setState(() => _showMyTeams = false),
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('My Teams'),
                      selected: _showMyTeams,
                      onSelected: (_) => setState(() => _showMyTeams = true),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                CairnSearchField(
                  controller: _searchCtrl,
                  hintText: _showMyTeams ? 'Search my teams' : 'Search open teams',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                if (Firebase.apps.isEmpty)
                  CairnEmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: 'Team directory unavailable',
                    description:
                        'The Firebase connection is not ready. Please try again in a moment.',
                    actionLabel: 'Retry',
                    onAction: () => setState(() {}),
                  )
                else
                  StreamBuilder<List<TeamRecord>>(
                  stream: _showMyTeams
                      ? _teamRepository.watchMyTeams()
                      : _teamRepository.watchOpenTeams(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return CairnEmptyState(
                        icon: Icons.cloud_off_outlined,
                        title: 'Teams could not be loaded',
                        description:
                            'Check your connection and try opening this page again.',
                        actionLabel: 'Retry',
                        onAction: () => setState(() {}),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 56),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final teams = _filterTeams(snapshot.data!);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CairnSectionHeader(
                          title: _showMyTeams
                              ? '${teams.length} MY TEAMS'
                              : '${teams.length} OPEN TEAMS',
                          actionLabel: '+ Start team',
                          onActionTap: () => Navigator.of(context)
                              .pushNamed(CairnRoutes.createTeam),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _showMyTeams
                              ? 'All teams where you are an active member. You can belong to more than one team.'
                              : 'Browse real teams and request to join. Every request is reviewed by the team creator.',
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (teams.isEmpty)
                          CairnEmptyState(
                            icon: Icons.groups_outlined,
                            title: _searchCtrl.text.trim().isEmpty
                                ? (_showMyTeams ? 'You have not joined a team yet' : 'No open teams yet')
                                : 'No teams match your search',
                            description: _searchCtrl.text.trim().isEmpty
                                ? (_showMyTeams
                                    ? 'Explore teams and request to join, or create your own team.'
                                    : 'Create the first team or check back when new teams are recruiting.')
                                : 'Try another team name or clear your search.',
                            actionLabel: _searchCtrl.text.trim().isEmpty
                                ? (_showMyTeams ? 'Discover teams' : 'Create a team')
                                : 'Clear search',
                            onAction: () {
                              if (_searchCtrl.text.trim().isEmpty) {
                                if (_showMyTeams) {
                                  setState(() => _showMyTeams = false);
                                } else {
                                  Navigator.of(context)
                                      .pushNamed(CairnRoutes.createTeam);
                                }
                              } else {
                                _searchCtrl.clear();
                                setState(() {});
                              }
                            },
                          )
                        else
                          for (final team in teams) ...[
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
                                      const CairnBadge(
                                        label: team.isRecruiting ? 'Recruiting' : team.status,
                                        tone: team.isRecruiting
                                            ? CairnBadgeTone.emerald
                                            : CairnBadgeTone.neutral,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${team.memberCount} of ${team.maxMembers} members',
                                    style: CairnTypography.body(
                                      color: CairnColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.groups_2_outlined,
                                        size: 17,
                                        color: CairnColors.textSecondary,
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Text(
                                          'Open to every tech track',
                                          style: CairnTypography.body(
                                            color: CairnColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        size: 14,
                                        color: CairnColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/cairn_demo_data.dart';
import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_inputs.dart';
import 'empty_state_screen.dart';

/// Screen 06: Open team directory. Profile fit is advisory, never an admission gate.
class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedTrack = 'All';


  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<TeamItem> _filteredTeams(CairnAppState state) {
    final query = _searchCtrl.text.trim().toLowerCase();
    return state.teams.where((team) {
      final trackOk = _selectedTrack == 'All' ||
          team.track.toLowerCase().contains(_selectedTrack.toLowerCase());
      if (!trackOk) return false;
      if (query.isEmpty) return true;
      return team.name.toLowerCase().contains(query) ||
          team.track.toLowerCase().contains(query) ||
          team.needs.any((n) => n.toLowerCase().contains(query));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final teams = _filteredTeams(state);
    final filters = [
      'All',
      ...state.teams.expand((team) => team.track.split(' · ')).toSet().where((track) => track != 'All'),
    ];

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
                CairnSearchField(
                  controller: _searchCtrl,
                  hintText: 'Search teams or skills',
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: filters.map((f) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CairnSelectChip(
                          label: f,
                          selected: _selectedTrack == f,
                          onTap: () => setState(() => _selectedTrack = f),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                CairnSectionHeader(
                  title: '${teams.length} OPEN TEAMS',
                  actionLabel: '+ Start team',
                  onActionTap: () =>
                      Navigator.of(context).pushNamed(CairnRoutes.createTeam),
                ),
                const SizedBox(height: 6),
                Text(
                  'Request to join any open team, regardless of your track. The team creator approves every request.',
                  style: CairnTypography.body(
                    color: CairnColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                if (teams.isEmpty)
                  CairnEmptyState(
                    icon: Icons.search_off_rounded,
                    title: _searchCtrl.text.trim().isNotEmpty
                        ? 'No teams match "${_searchCtrl.text.trim()}"'
                        : 'No $_selectedTrack teams right now',
                    description:
                        'Try clearing the filter or create a new team.',
                    actionLabel: 'Reset filters',
                    onAction: () => setState(() {
                      _searchCtrl.clear();
                      _selectedTrack = 'All';
                    }),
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
                              if (state.activeTeam?.id == team.id) ...[
                                const CairnBadge(
                                  label: 'Active',
                                  tone: CairnBadgeTone.blue,
                                ),
                                const SizedBox(width: 6),
                              ],
                              CairnBadge(
                                label: 'Fit ${state.matchPercentForTeam(team)}%',
                                tone: CairnBadgeTone.emerald,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${team.track} · ${team.level} · ${team.currentMembers} of ${team.maxMembers} members',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: const [
                                    CairnBadge(
                                      label: 'Open to all tech tracks',
                                      tone: CairnBadgeTone.neutral,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              CairnAvatarStack(
                                members: team.members
                                    .map(
                                      (m) => (
                                        letter: m.letter,
                                        color: m.color,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

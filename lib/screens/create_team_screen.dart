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
import '../widgets/cairn_inputs.dart';
import '../widgets/cairn_logo.dart';

/// Screen 08: Create a recruiting team.
class CreateTeamScreen extends StatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _nameCtrl = TextEditingController();
  TeamRepository? _repository;
  TeamRepository get _teamRepository => _repository ??= TeamRepository();
  int _teamSize = 4;
  bool _isCreating = false;

  Future<void> _createTeam() async {
    if (_isCreating) return;
    setState(() => _isCreating = true);
    try {
      final TeamRecord team = await _teamRepository.createTeam(
        name: _nameCtrl.text,
        maxMembers: _teamSize,
      );
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        CairnRoutes.teamDetail,
        arguments: team,
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().contains('3 to 48 characters')
          ? 'Team name must be between 3 and 48 characters.'
          : 'The team could not be created. Check your connection and try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }


  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final userTracks = state.selectedTracks.toList()..sort();

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Create a team',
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
                      'Create a team',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 16),
                    CairnTextField(
                      label: 'Team name',
                      controller: _nameCtrl,
                    ),
                    const SizedBox(height: 22),
                    CairnSectionHeader(
                      title: 'YOUR TRACKS · PROFILE CONTEXT',
                      actionLabel: 'Edit skills',
                      onActionTap: () =>
                          Navigator.of(context).pushNamed(CairnRoutes.skills),
                    ),
                    const SizedBox(height: 10),
                    if (userTracks.isEmpty)
                      Text(
                        'No tracks added yet. You can still create a team and update your profile later.',
                        style: CairnTypography.body(
                          color: CairnColors.textSecondary,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: userTracks
                            .map(
                              (track) => CairnBadge(
                                label: track,
                                tone: CairnBadgeTone.emerald,
                              ),
                            )
                            .toList(),
                      ),
                    const SizedBox(height: 22),
                    CairnCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CairnIconBox(
                            child: Icon(
                              Icons.groups_2_outlined,
                              size: 18,
                              color: CairnColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Your team is open to people from every tech track. You do not choose required skills. After you approve members and mark the team ready, Cairn analyzes all accepted profiles before preparing the project brief.',
                              style: CairnTypography.body(
                                color: CairnColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'TEAM SIZE'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CairnStepperButton(
                          icon: Icons.remove_rounded,
                          onTap: _teamSize > 2
                              ? () => setState(() => _teamSize--)
                              : null,
                        ),
                        SizedBox(
                          width: 44,
                          child: Text(
                            '$_teamSize',
                            textAlign: TextAlign.center,
                            style: CairnTypography.headline(),
                          ),
                        ),
                        CairnStepperButton(
                          icon: Icons.add_rounded,
                          onTap: _teamSize < 6
                              ? () => setState(() => _teamSize++)
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'members, including you',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    CairnCard(
                      variant: CairnCardVariant.emeraldTint,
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
                                  'The brief comes after the team is ready',
                                  style: CairnTypography.subtitle(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'After you approve members and mark the team ready, Cairn will analyze their profiles and generate the project brief. Live AI generation is not connected in this prototype yet.',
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
                    CairnPrimaryButton(
                      label: _isCreating
                          ? 'Creating team...'
                          : 'Create recruiting team',
                      leading: const Icon(
                        Icons.group_add_outlined,
                        size: 18,
                        color: CairnColors.onPrimary,
                      ),
                      onPressed: _isCreating ? null : _createTeam,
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

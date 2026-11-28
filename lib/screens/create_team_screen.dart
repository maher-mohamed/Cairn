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
import '../widgets/cairn_inputs.dart';
import '../widgets/cairn_logo.dart';

/// Screen 08: Start a team & generate a live Cairn AI brief.
class CreateTeamScreen extends StatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  State<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends State<CreateTeamScreen> {
  final _nameCtrl = TextEditingController(text: 'Inventory pulse');
  final Set<String> _missingSkills = {'Frontend', 'UI design'};
  int _teamSize = 4;

  static const _missingOptions = [
    'Frontend',
    'UI design',
    'Mobile',
    'DevOps',
    'Machine learning',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final userTracks = state.selectedTracks.isEmpty
        ? const ['Backend', 'Data & AI']
        : state.selectedTracks.toList();

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Start a team',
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
                      'Start a team',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 16),
                    CairnTextField(
                      label: 'Team name',
                      controller: _nameCtrl,
                    ),
                    const SizedBox(height: 22),
                    CairnSectionHeader(
                      title: 'SKILLS YOU BRING',
                      actionLabel: 'Edit skills',
                      onActionTap: () =>
                          Navigator.of(context).pushNamed(CairnRoutes.skills),
                    ),
                    const SizedBox(height: 10),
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
                    const CairnSectionHeader(title: 'SKILLS YOU ARE MISSING'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _missingOptions.map((skill) {
                        final selected = _missingSkills.contains(skill);
                        return CairnSelectChip(
                          label: skill,
                          selected: selected,
                          showCheckWhenSelected: true,
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _missingSkills.remove(skill);
                              } else {
                                _missingSkills.add(skill);
                              }
                            });
                          },
                        );
                      }).toList(),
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
                                  'Next, Cairn AI writes the brief',
                                  style: CairnTypography.subtitle(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'It picks a real project that fits $_teamSize people and the skills in this team. You do not choose the idea.',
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
                      label: 'Create team and get brief',
                      leading: const CairnSparkleIcon(
                        size: 18,
                        color: CairnColors.onPrimary,
                      ),
                      onPressed: () {
                        state.createTeamAndBrief(
                          name: _nameCtrl.text,
                          missingSkills: _missingSkills.toList(),
                          size: _teamSize,
                        );
                        Navigator.of(context).pushNamed(CairnRoutes.brief);
                      },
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

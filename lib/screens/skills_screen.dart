import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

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
import '../widgets/cairn_inputs.dart';
import '../widgets/cairn_logo.dart';

/// Interactive "My Skills & Tracks" screen.
/// Skills and ratings saved here directly drive Insights, Profile Strengths/Gaps,
/// and Team matching percentages across the entire app.
class SkillsScreen extends StatefulWidget {
  const SkillsScreen({
    super.key,
    this.isOnboarding = false,
  });

  final bool isOnboarding;

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  final _customSkillCtrl = TextEditingController();
  final _customTrackCtrl = TextEditingController();
  String? _selectedTrackForSkill;
  bool _isSaving = false;

  static const _suggestedSkills = <String>[
    'Docker',
    'Testing',
    'FastAPI',
    'Flutter',
    'React',
    'TypeScript',
    'PostgreSQL',
    'CI/CD',
    'Machine learning',
    'Figma',
  ];

  @override
  void dispose() {
    _customSkillCtrl.dispose();
    _customTrackCtrl.dispose();
    super.dispose();
  }

  void _addCustomSkill(CairnAppState state) {
    final text = _customSkillCtrl.text.trim();
    if (text.isEmpty) return;
    final tracks = state.selectedTracks.toList()..sort();
    final track = tracks.contains(_selectedTrackForSkill)
        ? _selectedTrackForSkill
        : (tracks.isEmpty ? null : tracks.first);
    if (track == null) return;
    state.addSkill(text, initialLevel: 35, track: track);
    _customSkillCtrl.clear();
  }

  void _addCustomTrack(CairnAppState state) {
    final text = _customTrackCtrl.text.trim();
    if (text.isEmpty) return;
    final existing = state.selectedTracks.firstWhere(
      (track) => track.toLowerCase() == text.toLowerCase(),
      orElse: () => '',
    );
    if (existing.isEmpty) state.toggleTrack(text);
    setState(() => _selectedTrackForSkill = existing.isEmpty ? text : existing);
    _customTrackCtrl.clear();
  }

  Future<bool> _persistProfile(CairnAppState state) async {
    if (Firebase.apps.isEmpty) return true;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;
    if (_isSaving) return false;

    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
        {
          'interests': state.selectedTracks.toList()..sort(),
          'skills': state.skills
              .map(
                (skill) => {
                  'name': skill.name,
                  'level': skill.level,
                  'track': skill.track,
                  'source': 'self_reported',
                },
              )
              .toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      return true;
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not save your skills: ${e.message ?? e.code}',
            ),
          ),
        );
      }
      return false;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save your profile. Please try again.'),
          ),
        );
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  CairnBadgeTone _toneForLevel(int level) {
    if (level >= 72) return CairnBadgeTone.emerald;
    if (level >= 45) return CairnBadgeTone.blue;
    return CairnBadgeTone.amber;
  }

  Color _sliderColorForLevel(int level) {
    if (level >= 60) return CairnColors.primary;
    return CairnColors.amberBadgeText;
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final userSkills = state.skills;
    final selectedTracks = state.selectedTracks.toList()..sort();
    final selectedTrack = selectedTracks.contains(_selectedTrackForSkill)
        ? _selectedTrackForSkill
        : (selectedTracks.isEmpty ? null : selectedTracks.first);
    final availableTracks = <String>{
      ...CairnDemoData.tracks,
      ...state.selectedTracks,
    }.toList()
      ..sort();
    final availableSuggestions = _suggestedSkills
        .where(
          (suggestion) => !userSkills.any(
            (skill) =>
                skill.name.toLowerCase() == suggestion.toLowerCase() &&
                skill.track == selectedTrack,
          ),
        )
        .toList();
    final topGaps = state.insightsRecommendations.take(2).map((r) => r.title);

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(
        bottom: !widget.isOnboarding,
        child: Column(
          children: [
            if (widget.isOnboarding)
              CairnTopBar.brand(
                onBellTap: () =>
                    Navigator.of(context).pushNamed(CairnRoutes.notifications),
              )
            else
              CairnTopBar.title(
                title: 'My skills & tracks',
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
                      widget.isOnboarding
                          ? 'What do you build?'
                          : 'Shape your skill profile',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Choose your tech tracks and add self-reported skills. These describe your starting point; only project evidence can support a verified skill level.',
                      style: CairnTypography.bodyLarge(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tracks
                    const CairnSectionHeader(title: 'YOUR TRACKS'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: availableTracks.map((track) {
                        final selected = state.selectedTracks.contains(track);
                        return CairnSelectChip(
                          label: track,
                          selected: selected,
                          showCheckWhenSelected: true,
                          onTap: () => state.toggleTrack(track),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customTrackCtrl,
                            onSubmitted: (_) => _addCustomTrack(state),
                            style: CairnTypography.bodyLarge(),
                            cursorColor: CairnColors.primary,
                            decoration: const InputDecoration(
                              hintText: 'Add any tech track, e.g. Cybersecurity',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: () => _addCustomTrack(state),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: CairnColors.surfaceElevated,
                              foregroundColor: CairnColors.textPrimary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(CairnRadius.button),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(
                              'Track',
                              style: CairnTypography.button(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'ADD A SKILL'),
                    const SizedBox(height: 12),
                    if (selectedTracks.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        initialValue: selectedTrack,
                        decoration: const InputDecoration(
                          labelText: 'Add this skill to',
                        ),
                        items: selectedTracks
                            .map(
                              (track) => DropdownMenuItem<String>(
                                value: track,
                                child: Text(track),
                              ),
                            )
                            .toList(),
                        onChanged: (track) => setState(
                          () => _selectedTrackForSkill = track,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      Text(
                        'Select or add a track before adding skills.',
                        style: CairnTypography.body(
                          color: CairnColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customSkillCtrl,
                            onSubmitted: (_) => _addCustomSkill(state),
                            style: CairnTypography.bodyLarge(),
                            cursorColor: CairnColors.primary,
                            decoration: const InputDecoration(
                              hintText: 'e.g. FastAPI, Kubernetes, Figma',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 54,
                          child: ElevatedButton.icon(
                            onPressed: selectedTrack == null ? null : () => _addCustomSkill(state),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: CairnColors.primary,
                              foregroundColor: CairnColors.onPrimary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(CairnRadius.button),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(
                              'Add',
                              style: CairnTypography.button(
                                color: CairnColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (selectedTrack != null && availableSuggestions.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: availableSuggestions.map((s) {
                          return ActionChip(
                            onPressed: () =>
                                state.addSkill(s, initialLevel: 35, track: selectedTrack),
                            backgroundColor: CairnColors.surface,
                            side: const BorderSide(color: CairnColors.border),
                            shape: const StadiumBorder(),
                            label: Text(
                              '+ $s',
                              style: CairnTypography.body(
                                color: CairnColors.textPrimary,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 24),
                    CairnSectionHeader(
                      title: 'SELF-REPORTED SKILLS (${userSkills.length})',
                    ),
                    const SizedBox(height: 12),
                    if (userSkills.isEmpty)
                      CairnCard(
                        child: Text(
                          'Add a track and at least one skill to generate personalized Insights.',
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      for (final skill in userSkills) ...[
                        CairnCard(
                          padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      skill.name,
                                      style: CairnTypography.title(),
                                    ),
                                  ),
                                  CairnBadge(
                                    label: '${skill.label} · ${skill.level}%',
                                    tone: _toneForLevel(skill.level),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    tooltip: 'Remove ${skill.name}',
                                    onPressed: () => state.removeSkill(skill.name, track: skill.track),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: CairnColors.textMuted,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor:
                                      _sliderColorForLevel(skill.level),
                                  inactiveTrackColor:
                                      CairnColors.surfaceElevated,
                                  thumbColor:
                                      _sliderColorForLevel(skill.level),
                                  overlayColor: CairnColors.primary
                                      .withValues(alpha: 0.14),
                                  trackHeight: 5,
                                ),
                                child: Slider(
                                  value: skill.level.toDouble(),
                                  min: 5,
                                  max: 100,
                                  divisions: 19,
                                  onChanged: (v) => state.setSkillLevel(
                                    skill.name,
                                    v.round(),
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        skill.level < 60
                                            ? 'Appears in Insights & Gaps'
                                            : 'Counts as Strength',
                                        style: CairnTypography.label(
                                          color: skill.level < 60
                                              ? CairnColors.amberBadgeText
                                              : CairnColors.primary,
                                        ).copyWith(fontSize: 12),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Self-assessment only',
                                      style: CairnTypography.label(
                                        color: CairnColors.textMuted,
                                      ).copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                    const SizedBox(height: 8),
                    CairnCard(
                      variant: CairnCardVariant.emeraldTint,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CairnIconBox(
                            backgroundColor: CairnColors.emeraldIconBg,
                            child: CairnSparkleIcon(size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Live Insights Preview',
                                  style: CairnTypography.subtitle(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  topGaps.isEmpty
                                      ? 'All your skills are strong! Insights will suggest advanced mastery topics.'
                                      : 'Next up in Insights: ${topGaps.join(", ")}',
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
                    const SizedBox(height: 22),

                    if (widget.isOnboarding) ...[
                      CairnPrimaryButton(
                        label: 'Continue',
                        onPressed: _isSaving
                            ? null
                            : () async {
                                if (!await _persistProfile(state) || !mounted) {
                                  return;
                                }
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  CairnRoutes.shell,
                                  (route) => false,
                                );
                              },
                      ),
                      const SizedBox(height: 12),
                      CairnSecondaryButton(
                        label: 'Skip for now',
                        onPressed: _isSaving
                            ? null
                            : () async {
                                if (!await _persistProfile(state) || !mounted) {
                                  return;
                                }
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  CairnRoutes.shell,
                                  (route) => false,
                                );
                              },
                      ),
                    ] else
                      CairnPrimaryButton(
                        label: 'Save & view Insights',
                        onPressed: _isSaving
                            ? null
                            : () async {
                                if (!await _persistProfile(state) || !mounted) {
                                  return;
                                }
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Skills updated! Insights & team matches refreshed.',
                                    ),
                                  ),
                                );
                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  CairnRoutes.shell,
                                  (r) => false,
                                  arguments: CairnTab.learn,
                                );
                              },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.isOnboarding
          ? null
          : CairnBottomNav(
              currentTab: CairnTab.learn,
              onSelectTab: (tab) =>
                  Navigator.of(context).pushNamedAndRemoveUntil(
                CairnRoutes.shell,
                (r) => false,
                arguments: tab,
              ),
            ),
    );
  }
}

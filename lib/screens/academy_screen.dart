import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_glass.dart';

/// Personal learning dashboard. Metrics come from the signed-in user's
/// profile and current work; no sample cohort figures are presented.
class AcademyScreen extends StatelessWidget {
  const AcademyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final skills = [...state.skills]
      ..sort((a, b) => b.level.compareTo(a.level));
    final recommendations = state.insightsRecommendations;
    final tracks = state.selectedTracks.toList()..sort();
    final skillAverage = skills.isEmpty
        ? 0
        : (skills.fold<int>(0, (sum, skill) => sum + skill.level) /
                skills.length)
            .round();

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: CairnAmbientBackground(
        child: SafeArea(top: false,
          bottom: false,
          child: Column(
            children: [
              CairnTopBar.title(
                title: 'Academy dashboard',
                showBack: true,
                hasUnreadNotifications: state.hasUnreadNotifications,
                onBellTap: () =>
                    Navigator.of(context).pushNamed(CairnRoutes.notifications),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    CairnSpacing.screenHorizontal,
                    10,
                    CairnSpacing.screenHorizontal,
                    30,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CairnReveal(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final compact = constraints.maxWidth < 360;
                            return CairnGlassPanel(
                              padding: EdgeInsets.all(compact ? 18 : 22),
                              tint: CairnColors.emeraldTintBg,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: compact ? 38 : 42,
                                        height: compact ? 38 : 42,
                                        decoration: BoxDecoration(
                                          color: CairnColors.primary
                                              .withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(13),
                                          border: Border.all(
                                            color: CairnColors.primary
                                                .withValues(alpha: 0.24),
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.auto_awesome_rounded,
                                          color: CairnColors.primary,
                                          size: 21,
                                        ),
                                      ),
                                      const Spacer(),
                                      const CairnBadge(
                                        label: 'YOUR LEARNING SPACE',
                                        tone: CairnBadgeTone.emerald,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: compact ? 18 : 22),
                                  Text(
                                    'Build skills that\nship real work.',
                                    style: CairnTypography.displayLarge().copyWith(
                                      height: 1.08,
                                      fontSize: compact ? 29 : 33,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    'A clear view of your strengths, focus areas, and what to learn next.',
                                    style: CairnTypography.bodyLarge(
                                      color: CairnColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: compact ? 18 : 22),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _HeroMetric(
                                          value: '${skills.length}',
                                          label: 'Skills tracked',
                                        ),
                                      ),
                                      _metricDivider(),
                                      Expanded(
                                        child: _HeroMetric(
                                          value: '${state.strengths.length}',
                                          label: 'Strengths',
                                        ),
                                      ),
                                      _metricDivider(),
                                      Expanded(
                                        child: _HeroMetric(
                                          value: '${state.gaps.length}',
                                          label: 'Focus areas',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                      CairnReveal(
                        delay: const Duration(milliseconds: 90),
                        child: CairnSectionHeader(
                          title: 'Your learning pulse',
                          actionLabel: 'Edit skills',
                          onActionTap: () => Navigator.of(context)
                              .pushNamed(CairnRoutes.skills),
                        ),
                      ),
                      const SizedBox(height: 12),
                      CairnReveal(
                        delay: const Duration(milliseconds: 130),
                        child: CairnGlassPanel(
                          padding: const EdgeInsets.all(18),
                          radius: 22,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          skills.isEmpty
                                              ? 'Your baseline starts here'
                                              : 'Profile skill average',
                                          style: CairnTypography.subtitle(),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          skills.isEmpty
                                              ? 'Add skills to unlock a meaningful progress view.'
                                              : 'Based on ${skills.length} ${skills.length == 1 ? 'skill' : 'skills'}',
                                          style: CairnTypography.body(
                                            color: CairnColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    skills.isEmpty ? '—' : '$skillAverage%',
                                    style: CairnTypography.headline(
                                      color: CairnColors.primary,
                                    ).copyWith(fontSize: 25),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              CairnProgressBar(
                                value: skillAverage / 100,
                                height: 9,
                              ),
                              if (skills.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                for (final skill in skills.take(4))
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 13),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            skill.name,
                                            style: CairnTypography.bodyLarge(),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 94,
                                          child: CairnProgressBar(
                                            value: skill.level / 100,
                                            height: 5,
                                            color: skill.level < 40
                                                ? CairnColors.amberBadgeText
                                                : CairnColors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        SizedBox(
                                          width: 34,
                                          child: Text(
                                            '${skill.level}%',
                                            textAlign: TextAlign.end,
                                            style: CairnTypography.label(
                                              color: CairnColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      CairnReveal(
                        delay: const Duration(milliseconds: 180),
                        child: CairnSectionHeader(title: 'Your tracks'),
                      ),
                      const SizedBox(height: 12),
                      if (tracks.isEmpty)
                        CairnReveal(
                          delay: const Duration(milliseconds: 210),
                          child: _EmptyLearningCard(
                            icon: Icons.route_rounded,
                            title: 'Choose your direction',
                            description:
                                'Pick the tracks you want to grow in. Cairn will use them to shape your learning recommendations.',
                            actionLabel: 'Choose tracks',
                            onTap: () => Navigator.of(context)
                                .pushNamed(CairnRoutes.interests),
                          ),
                        )
                      else
                        for (var i = 0; i < tracks.length; i++)
                          CairnReveal(
                            delay: Duration(milliseconds: 210 + (i * 55)),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _TrackCard(
                                track: tracks[i],
                                skills: skills
                                    .where((skill) => skill.track == tracks[i])
                                    .toList(),
                                onTap: () => Navigator.of(context)
                                    .pushNamed(CairnRoutes.skills),
                              ),
                            ),
                          ),
                      const SizedBox(height: 18),
                      CairnReveal(
                        delay: const Duration(milliseconds: 260),
                        child: CairnSectionHeader(
                          title: 'Recommended next',
                          actionLabel: 'View insights',
                          onActionTap: () => Navigator.of(context).pushNamed(
                            CairnRoutes.shell,
                            arguments: CairnTab.learn,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (recommendations.isEmpty)
                        _EmptyLearningCard(
                          icon: Icons.lightbulb_outline_rounded,
                          title: skills.isEmpty
                              ? 'Your plan is waiting'
                              : 'You are in a good place',
                          description: skills.isEmpty
                              ? 'Add a few skills and learning tracks to get recommendations that actually fit you.'
                              : 'No urgent gaps found from your current profile. Keep building and collecting project evidence.',
                          actionLabel:
                              skills.isEmpty ? 'Add skills' : 'Review skills',
                          onTap: () => Navigator.of(context)
                              .pushNamed(CairnRoutes.skills),
                        )
                      else
                        for (var i = 0; i < recommendations.length; i++)
                          CairnReveal(
                            delay: Duration(milliseconds: 300 + (i * 55)),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: CairnCard(
                                padding: const EdgeInsets.all(16),
                                onTap: () => Navigator.of(context).pushNamed(
                                  CairnRoutes.study,
                                  arguments: recommendations[i].title,
                                ),
                                child: Row(
                                  children: [
                                    CairnNumberBadge(
                                      number: recommendations[i].rank,
                                      emerald:
                                          !recommendations[i].isHighPriority,
                                    ),
                                    const SizedBox(width: 13),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            recommendations[i].title,
                                            style: CairnTypography.subtitle(),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            recommendations[i].description,
                                            style: CairnTypography.body(
                                              color:
                                                  CairnColors.textSecondary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.arrow_outward_rounded,
                                      size: 18,
                                      color: CairnColors.primary
                                          .withValues(alpha: 0.9),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      const SizedBox(height: 16),
                      CairnReveal(
                        delay: const Duration(milliseconds: 360),
                        child: CairnGlassPanel(
                          padding: const EdgeInsets.all(18),
                          radius: 22,
                          tint: CairnColors.surfaceElevated,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.rocket_launch_outlined,
                                size: 25,
                                color: CairnColors.primary,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Learning becomes proof in projects',
                                      style: CairnTypography.subtitle(),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      state.activeTeam == null
                                          ? 'Join a team and turn your skills into visible, reviewable work.'
                                          : 'You are learning by building with ${state.activeTeam!.name}. Keep your tasks and contributions visible.',
                                      style: CairnTypography.body(
                                        color: CairnColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: state.activeTeam == null
                                    ? 'Explore teams'
                                    : 'Open project',
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(
                                  CairnRoutes.shell,
                                  arguments: state.activeTeam == null
                                      ? CairnTab.teams
                                      : CairnTab.project,
                                ),
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: CairnColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.learn,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (route) => false,
          arguments: tab,
        ),
      ),
    );
  }

  Widget _metricDivider() => Container(
        width: 1,
        height: 34,
        color: CairnColors.textPrimary.withValues(alpha: 0.12),
      );
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: CairnTypography.headline(color: CairnColors.textPrimary)
                .copyWith(fontSize: 23),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: CairnTypography.label(color: CairnColors.textSecondary),
          ),
        ],
      );
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.track,
    required this.skills,
    required this.onTap,
  });

  final String track;
  final List<UserSkill> skills;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = skills.isEmpty
        ? 0
        : (skills.fold<int>(0, (sum, skill) => sum + skill.level) /
                skills.length)
            .round();
    return CairnCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(track, style: CairnTypography.subtitle()),
              ),
              CairnBadge(
                label: skills.isEmpty ? 'Add skills' : '$progress% profile',
                tone: skills.isEmpty
                    ? CairnBadgeTone.neutral
                    : CairnBadgeTone.emerald,
              ),
            ],
          ),
          const SizedBox(height: 13),
          CairnProgressBar(value: progress / 100, height: 6),
          const SizedBox(height: 9),
          Text(
            skills.isEmpty
                ? 'No skills mapped to this track yet'
                : '${skills.length} ${skills.length == 1 ? 'skill' : 'skills'} in your profile',
            style: CairnTypography.body(color: CairnColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _EmptyLearningCard extends StatelessWidget {
  const _EmptyLearningCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => CairnCard(
        onTap: onTap,
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CairnIconBox(
              backgroundColor: CairnColors.surfaceElevated,
              child: Icon(icon, color: CairnColors.primary, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: CairnTypography.subtitle()),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: CairnTypography.body(
                      color: CairnColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    actionLabel,
                    style: CairnTypography.badge(color: CairnColors.primary),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 18,
              color: CairnColors.primary,
            ),
          ],
        ),
      );
}

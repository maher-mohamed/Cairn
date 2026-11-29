import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';

/// Screen 15: Personalized Learning Insights dynamically generated from
/// the user's skills, tracks, active project & market pulse.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final recommendations = state.insightsRecommendations;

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'What to learn next',
                            style: CairnTypography.displayMedium(),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ranked from your skills, your team\'s brief and this week\'s market.',
                            style: CairnTypography.bodyLarge(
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
                  onTap: () =>
                      Navigator.of(context).pushNamed(CairnRoutes.skills),
                  child: Row(
                    children: [
                      const CairnIconBox(
                        backgroundColor: CairnColors.emeraldIconBg,
                        child: Icon(
                          Icons.tune_rounded,
                          size: 20,
                          color: CairnColors.primary,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Manage my skills & tracks',
                              style: CairnTypography.subtitle(),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${state.skills.length} skills · ${state.selectedTracks.join(", ")}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CairnTypography.body(
                                color: CairnColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: CairnColors.primary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                for (final item in recommendations) ...[
                  CairnCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CairnNumberBadge(
                              number: item.rank,
                              emerald: true,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.title,
                                style: CairnTypography.title(),
                              ),
                            ),
                            CairnBadge(
                              label: item.priority,
                              tone: item.isHighPriority
                                  ? CairnBadgeTone.red
                                  : CairnBadgeTone.amber,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.description,
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        CairnOutlinePillButton(
                          label: 'Study with AI',
                          onPressed: () => Navigator.of(context).pushNamed(
                            CairnRoutes.study,
                            arguments: item.title,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 10),
                const CairnSectionHeader(title: 'MARKET PULSE'),
                const SizedBox(height: 12),
                CairnCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CairnIconBox(
                            child: Icon(
                              Icons.article_outlined,
                              size: 18,
                              color: CairnColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Python backend roles up 18% in Cairo this quarter',
                              style: CairnTypography.bodyLarge(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(
                        height: 1,
                        color: CairnColors.borderSubtle,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const CairnIconBox(
                            child: Icon(
                              Icons.trending_up_rounded,
                              size: 18,
                              color: CairnColors.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Docker and automated tests appear in 62% of junior backend briefs',
                              style: CairnTypography.bodyLarge(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

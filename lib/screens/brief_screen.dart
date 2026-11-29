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
import '../widgets/cairn_logo.dart';

/// Screen 09: AI project brief displaying the active locked project brief.
class BriefScreen extends StatelessWidget {
  const BriefScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final reqs = state.briefRequirements;

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'AI project brief',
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
                    CairnCard(
                      variant: CairnCardVariant.emeraldTint,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: const [
                                CairnBadge(
                                  label: 'Cairn brief preview · demo template',
                                  tone: CairnBadgeTone.emerald,
                                  leading: CairnSparkleIcon(size: 14),
                                ),
                                CairnBadge(
                                  label: 'Preview locked',
                                  tone: CairnBadgeTone.red,
                                  leading: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 13,
                                    color: CairnColors.redBadgeText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            state.activeProjectTitle,
                            style: CairnTypography.displayMedium(),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            state.activeProjectSubtitle,
                            style: CairnTypography.bodyLarge(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const CairnSectionHeader(title: 'GOAL'),
                    const SizedBox(height: 10),
                    CairnCard(
                      child: Text(
                        state.activeProjectGoal,
                        style: CairnTypography.bodyLarge(
                          color: CairnColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    const CairnSectionHeader(title: 'EXACT REQUIREMENTS'),
                    const SizedBox(height: 10),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < reqs.length; i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              child: Row(
                                children: [
                                  CairnNumberBadge(number: i + 1),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      reqs[i],
                                      style: CairnTypography.bodyLarge(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i < reqs.length - 1)
                              const Divider(
                                height: 1,
                                color: CairnColors.borderSubtle,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    CairnPrimaryButton(
                      label: 'Accept and start',
                      onPressed: () =>
                          Navigator.of(context).pushNamedAndRemoveUntil(
                        CairnRoutes.shell,
                        (r) => false,
                        arguments: CairnTab.project,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CairnSecondaryButton(
                      label: 'Request changes (locked)',
                      textColor: CairnColors.textMuted,
                      leading: const Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: CairnColors.textMuted,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'This brief is locked. Deliver all ${reqs.length} requirements before the deadline.',
                            ),
                          ),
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
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.project,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

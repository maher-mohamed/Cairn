import 'package:material_ui/material_ui.dart';

import '../data/cairn_demo_data.dart';
import '../navigation/cairn_routes.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';

/// Step 3 screen: "Deadline passed, not submitted" using exact Cairn red/locked tokens.
class DeadlineMissedScreen extends StatelessWidget {
  const DeadlineMissedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Submission closed',
              showBack: true,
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
                      variant: CairnCardVariant.deadlineTint,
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
                              children: [
                                const CairnBadge(
                                  label: 'Deadline passed',
                                  tone: CairnBadgeTone.red,
                                  leading: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 13,
                                    color: CairnColors.redBadgeText,
                                  ),
                                ),
                                Text(
                                  'Not submitted',
                                  style: CairnTypography.body(
                                    color: CairnColors.redBadgeText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text('0', style: CairnTypography.heroNumber()),
                              const SizedBox(width: 8),
                              Text(
                                'days left',
                                style: CairnTypography.bodyLarge(
                                  color: CairnColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Inventory Pulse · Closed Thu, Dec 24 at 23:59 Cairo time',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const CairnSectionHeader(title: 'WHAT THIS MEANS'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'No delivery was submitted before the fixed deadline.',
                            style: CairnTypography.title(),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Because Cairn deadlines are locked with no extensions, this project cannot enter AI review and will not appear on your verified profile.',
                            style: CairnTypography.body(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const CairnSectionHeader(title: 'LAST RECORDED PROGRESS'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0;
                              i < CairnDemoData.milestones.length;
                              i++) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      CairnDemoData.milestones[i].title,
                                      style: CairnTypography.bodyLarge(),
                                    ),
                                  ),
                                  CairnBadge(
                                    label: i == 0 ? 'Done' : 'Incomplete',
                                    tone: i == 0
                                        ? CairnBadgeTone.emerald
                                        : CairnBadgeTone.red,
                                  ),
                                ],
                              ),
                            ),
                            if (i < CairnDemoData.milestones.length - 1)
                              const Divider(
                                height: 1,
                                color: CairnColors.borderSubtle,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    CairnSecondaryButton(
                      label: 'Submission locked',
                      textColor: CairnColors.textMuted,
                      leading: const Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: CairnColors.textMuted,
                      ),
                      onPressed: null,
                    ),
                    const SizedBox(height: 12),
                    CairnPrimaryButton(
                      label: 'Find your next team',
                      onPressed: () =>
                          Navigator.of(context).pushNamedAndRemoveUntil(
                        CairnRoutes.shell,
                        (r) => false,
                        arguments: CairnTab.teams,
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

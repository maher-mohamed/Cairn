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

/// Screen 21: Free vs Cairn Plus plans.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  int? _selectedTab;

  static const _freeFeatures = [
    'Join one team at a time',
    'AI project brief',
    'Basic skill profile',
    'Community access',
  ];

  static const _plusFeatures = [
    'Join up to 3 teams at once',
    'Priority company project matches',
    'Unlimited AI study tutor sessions',
    'Verified skill portfolio export',
  ];

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final selectedPlan = _selectedTab ?? (state.isPlusPlan ? 1 : 0);
    final isFreeTab = selectedPlan == 0;
    final features = isFreeTab ? _freeFeatures : _plusFeatures;
    final isCurrentPlan =
        (isFreeTab && !state.isPlusPlan) || (!isFreeTab && state.isPlusPlan);

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Plans',
              showBack: true,
              hasUnreadNotifications: state.hasUnreadNotifications,
              onBellTap: () =>
                  Navigator.of(context).pushNamed(CairnRoutes.notifications),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  CairnSpacing.screenHorizontal,
                  8,
                  CairnSpacing.screenHorizontal,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CairnSegmentedControl(
                      options: const ['Free', 'Cairn Plus'],
                      selectedIndex: selectedPlan,
                      onSelected: (i) => setState(() => _selectedTab = i),
                    ),
                    const SizedBox(height: 18),
                    CairnCard(
                      variant: isFreeTab
                          ? CairnCardVariant.standard
                          : CairnCardVariant.emeraldTint,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  isFreeTab ? 'Free' : 'Cairn Plus',
                                  style: CairnTypography.displayMedium(),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isFreeTab ? 'EGP 0' : 'EGP 199 / mo',
                                style: CairnTypography.title(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          for (final f in features) ...[
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: CairnColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    f,
                                    style: CairnTypography.bodyLarge(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (isCurrentPlan)
                      const CairnSecondaryButton(
                        label: 'Current plan',
                        textColor: CairnColors.textMuted,
                        onPressed: null,
                      )
                    else if (isFreeTab)
                      CairnSecondaryButton(
                        label: 'Switch to Free plan',
                        onPressed: () {
                          state.setPlusPlan(false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Switched back to the Free plan.'),
                            ),
                          );
                        },
                      )
                    else
                      CairnPrimaryButton(
                        label: 'Upgrade to Cairn Plus',
                        onPressed: () {
                          state.setPlusPlan(true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Upgraded to Cairn Plus!'),
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Cancel anytime · Billed monthly',
                        style: CairnTypography.body(
                          color: CairnColors.textSecondary,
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
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.profile,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

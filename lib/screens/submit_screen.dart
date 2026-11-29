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

/// Screen 12: Submit work checklist & delivery links connected to AI review.
class SubmitScreen extends StatefulWidget {
  const SubmitScreen({super.key});

  @override
  State<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends State<SubmitScreen> {
  late final TextEditingController _repoCtrl;
  late final TextEditingController _demoCtrl;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = CairnStateScope.read(context);
      _repoCtrl = TextEditingController(text: state.repoLink);
      _demoCtrl = TextEditingController(text: state.demoLink);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _repoCtrl.dispose();
    _demoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final reqs = state.briefRequirements;
    final checks = state.submittedChecks;
    final metCount = checks.where((c) => c).length;

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Submit work',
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
                      'Submit your work',
                      style: CairnTypography.displayMedium(),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Use this checklist to prepare your submission ($metCount of ${reqs.length} checked). These self-checks are not proof of completion; evidence-based AI review is not connected in this build.',
                      style: CairnTypography.bodyLarge(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < reqs.length; i++) ...[
                            InkWell(
                              onTap: () => state.toggleSubmissionCheck(i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                child: Row(
                                  children: [
                                    _SubmitCheckDot(
                                      checked: i < checks.length && checks[i],
                                    ),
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
                    const SizedBox(height: 18),
                    CairnTextField(
                      label: 'Repository link',
                      controller: _repoCtrl,
                    ),
                    const SizedBox(height: 16),
                    CairnTextField(
                      label: 'Live demo link',
                      controller: _demoCtrl,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: CairnColors.surface,
                        borderRadius: BorderRadius.circular(CairnRadius.input),
                        border: Border.all(color: CairnColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 18,
                            color: CairnColors.amberBadgeText,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Submitted before Thu, Dec 24, 23:59 Cairo time.',
                              style: CairnTypography.body(
                                color: CairnColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    CairnPrimaryButton(
                      label: 'Save demo submission',
                      leading: const Icon(
                        Icons.send_outlined,
                        size: 18,
                        color: CairnColors.onPrimary,
                      ),
                      onPressed: () {
                        state.submitProjectForReview(
                          repoLink: _repoCtrl.text,
                          demoLink: _demoCtrl.text,
                        );
                        Navigator.of(context).pushNamed(CairnRoutes.review);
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

class _SubmitCheckDot extends StatelessWidget {
  const _SubmitCheckDot({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    if (checked) {
      return Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: CairnColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 16,
          color: CairnColors.onPrimary,
        ),
      );
    }
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: CairnColors.blueBadgeText,
          width: 2.2,
        ),
      ),
    );
  }
}

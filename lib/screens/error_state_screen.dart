import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';

/// Reusable error state card built strictly from the Cairn design system.
class CairnErrorState extends StatelessWidget {
  const CairnErrorState({
    super.key,
    required this.title,
    required this.description,
    required this.onRetry,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String description;
  final VoidCallback onRetry;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return CairnCard(
      variant: CairnCardVariant.deadlineTint,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: CairnColors.redBadgeBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 26,
              color: CairnColors.redBadgeText,
            ),
          ),
          const SizedBox(height: 14),
          const CairnBadge(
            label: 'Connection error',
            tone: CairnBadgeTone.red,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: CairnTypography.headline(),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: CairnTypography.body(color: CairnColors.textSecondary),
          ),
          const SizedBox(height: 22),
          CairnPrimaryButton(
            label: 'Try again',
            onPressed: onRetry,
          ),
          if (secondaryLabel != null && onSecondary != null) ...[
            const SizedBox(height: 10),
            CairnSecondaryButton(
              label: secondaryLabel!,
              onPressed: onSecondary,
            ),
          ],
        ],
      ),
    );
  }
}

/// Step 3 screen showcasing the Error State using Cairn's exact design system.
class ErrorStateScreen extends StatelessWidget {
  const ErrorStateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Something went wrong',
              showBack: true,
              onBellTap: () =>
                  Navigator.of(context).pushNamed(CairnRoutes.notifications),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  CairnSpacing.screenHorizontal,
                  8,
                  CairnSpacing.screenHorizontal,
                  24,
                ),
                child: Column(
                  children: [
                    const Spacer(),
                    CairnErrorState(
                      title: 'Could not reach Cairn AI',
                      description:
                          'We could not load your project brief and milestone status. Your local progress is safe—check your connection and retry.',
                      onRetry: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Reconnected to Cairn AI.'),
                          ),
                        );
                        Navigator.of(context).maybePop();
                      },
                      secondaryLabel: 'Back to workspace',
                      onSecondary: () =>
                          Navigator.of(context).pushNamedAndRemoveUntil(
                        CairnRoutes.shell,
                        (r) => false,
                        arguments: CairnTab.project,
                      ),
                    ),
                    const Spacer(),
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

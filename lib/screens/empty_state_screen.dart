import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_inputs.dart';

/// Reusable empty state card built strictly from the Cairn design system.
class CairnEmptyState extends StatelessWidget {
  const CairnEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return CairnCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: CairnColors.emeraldTintBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 26, color: CairnColors.primary),
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 20),
          CairnPrimaryButton(
            label: actionLabel,
            onPressed: onAction,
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

/// Step 3 screen showcasing Empty States across Teams, Notifications & Project.
class EmptyStateScreen extends StatefulWidget {
  const EmptyStateScreen({super.key});

  @override
  State<EmptyStateScreen> createState() => _EmptyStateScreenState();
}

class _EmptyStateScreenState extends State<EmptyStateScreen> {
  int _mode = 0;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String title, String desc, String cta) =
        switch (_mode) {
      0 => (
          Icons.people_outline_rounded,
          'No matching teams yet',
          'No open teams currently match these filters. Clear your filters or start a team and let Cairn AI write your brief.',
          'Start a team',
        ),
      1 => (
          Icons.notifications_none_rounded,
          'All caught up',
          'No new brief updates, milestone reminders, or team join requests right now.',
          'Back to home',
        ),
      _ => (
          Icons.playlist_add_check_rounded,
          'No active project',
          'Join a team missing your skill or start a new team to receive your locked AI brief and deadline.',
          'Browse teams',
        ),
    };

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Empty state',
              showBack: true,
              hasUnreadNotifications: false,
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
                    CairnSegmentedControl(
                      options: const ['Teams', 'Alerts', 'Project'],
                      selectedIndex: _mode,
                      onSelected: (i) => setState(() => _mode = i),
                    ),
                    const Spacer(),
                    CairnEmptyState(
                      icon: icon,
                      title: title,
                      description: desc,
                      actionLabel: cta,
                      onAction: () {
                        if (_mode == 0) {
                          Navigator.of(context).pushNamed(CairnRoutes.createTeam);
                        } else if (_mode == 1) {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            CairnRoutes.shell,
                            (r) => false,
                            arguments: CairnTab.home,
                          );
                        } else {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            CairnRoutes.shell,
                            (r) => false,
                            arguments: CairnTab.teams,
                          );
                        }
                      },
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
        currentTab: CairnTab.home,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

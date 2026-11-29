import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_logo.dart';
import 'empty_state_screen.dart';

/// Screen 22: Notifications feed with unread badges and mark-all-read support.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final items = state.notifications;

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Notifications',
              showBack: true,
              hasUnreadNotifications: state.hasUnreadNotifications,
            ),
            if (items.isNotEmpty && state.hasUnreadNotifications)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  CairnSpacing.screenHorizontal,
                  2,
                  CairnSpacing.screenHorizontal,
                  6,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${state.unreadNotificationCount} unread',
                      style: CairnTypography.body(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                    TextButton(
                      onPressed: state.markAllNotificationsRead,
                      style: TextButton.styleFrom(
                        foregroundColor: CairnColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                      ),
                      child: Text(
                        'Mark all read',
                        style: CairnTypography.subtitle(
                          color: CairnColors.primary,
                        ).copyWith(fontSize: 13.5),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: items.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(
                        CairnSpacing.screenHorizontal,
                      ),
                      child: CairnEmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: 'All caught up',
                        description:
                            'Team activity, brief updates, and mentor reminders will show up here.',
                        actionLabel: 'Go home',
                        onAction: () =>
                            Navigator.of(context).pushNamedAndRemoveUntil(
                          CairnRoutes.shell,
                          (r) => false,
                          arguments: CairnTab.home,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        CairnSpacing.screenHorizontal,
                        10,
                        CairnSpacing.screenHorizontal,
                        24,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final n = items[index];
                        return CairnCard(
                          variant: n.isRead
                              ? CairnCardVariant.standard
                              : CairnCardVariant.emeraldTint,
                          onTap: () {
                            state.markNotificationRead(index);
                            if (n.routeTarget != null) {
                              Navigator.of(context).pushNamed(n.routeTarget!);
                            }
                          },
                          child: Row(
                            children: [
                              CairnIconBox(
                                backgroundColor: n.isRead
                                    ? CairnColors.surfaceElevated
                                    : CairnColors.emeraldIconBg,
                                child: n.icon == Icons.auto_awesome_outlined
                                    ? const CairnSparkleIcon(
                                        size: 18,
                                        color: CairnColors.primary,
                                      )
                                    : Icon(
                                        n.icon,
                                        size: 18,
                                        color: n.isRead
                                            ? CairnColors.textPrimary
                                            : CairnColors.primary,
                                      ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (!n.isRead) ...[
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: const BoxDecoration(
                                              color: CairnColors.primary,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            n.title,
                                            style: CairnTypography.subtitle(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      n.subtitle,
                                      style: CairnTypography.body(
                                        color: CairnColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                n.timeAgo,
                                style: CairnTypography.body(
                                  color: CairnColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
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

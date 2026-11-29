import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_inputs.dart';

/// Screen 23: Notification preferences, privacy, skills shortcut, language & sign out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Settings',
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
                    const CairnSectionHeader(title: 'NOTIFICATIONS'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          _SwitchRow(
                            label: 'Team activity',
                            value: state.teamActivityNotif,
                            onChanged: (v) =>
                                state.setSetting(teamActivity: v),
                          ),
                          const Divider(
                            height: 1,
                            color: CairnColors.borderSubtle,
                          ),
                          _SwitchRow(
                            label: 'Deadline reminders',
                            value: state.deadlineNotif,
                            onChanged: (v) =>
                                state.setSetting(deadlineReminders: v),
                          ),
                          const Divider(
                            height: 1,
                            color: CairnColors.borderSubtle,
                          ),
                          _SwitchRow(
                            label: 'Market news',
                            value: state.marketNewsNotif,
                            onChanged: (v) => state.setSetting(marketNews: v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'PRIVACY'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: _SwitchRow(
                        label: 'Visible to companies',
                        value: state.visibleToCompanies,
                        onChanged: (v) =>
                            state.setSetting(visibleToCompanies: v),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const CairnSectionHeader(title: 'ACCOUNT & PREFERENCES'),
                    const SizedBox(height: 12),
                    CairnCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          _SettingsLinkRow(
                            icon: Icons.tune_rounded,
                            label: 'My skills & tracks',
                            trailing: '${state.skills.length} skills',
                            onTap: () => Navigator.of(context)
                                .pushNamed(CairnRoutes.skills),
                          ),
                          const Divider(
                            height: 1,
                            color: CairnColors.borderSubtle,
                          ),
                          _SettingsLinkRow(
                            icon: Icons.group_add_outlined,
                            label: 'Team join requests',
                            trailing: state.pendingJoinRequestsCount > 0
                                ? '${state.pendingJoinRequestsCount} pending'
                                : null,
                            onTap: () => Navigator.of(context)
                                .pushNamed(CairnRoutes.joinRequests),
                          ),
                          const Divider(
                            height: 1,
                            color: CairnColors.borderSubtle,
                          ),
                          _SettingsLinkRow(
                            icon: Icons.workspace_premium_outlined,
                            label: 'Subscription plan',
                            trailing: state.isPlusPlan ? 'Cairn Plus' : 'Free',
                            onTap: () => Navigator.of(context)
                                .pushNamed(CairnRoutes.plans),
                          ),
                          const Divider(
                            height: 1,
                            color: CairnColors.borderSubtle,
                          ),
                          InkWell(
                            onTap: () => state.setSetting(
                              language: state.language == 'English'
                                  ? 'Arabic'
                                  : 'English',
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Row(
                                children: [
                                  const CairnIconBox(
                                    child: Icon(
                                      Icons.language_rounded,
                                      size: 18,
                                      color: CairnColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      'Language',
                                      style: CairnTypography.subtitle(),
                                    ),
                                  ),
                                  Text(
                                    state.language,
                                    style: CairnTypography.body(
                                      color: CairnColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(
                            height: 1,
                            color: CairnColors.borderSubtle,
                          ),
                          InkWell(
                            onTap: () async {
                              try {
                                await FirebaseAuth.instance.signOut();
                                if (!context.mounted) return;

                                CairnStateScope.read(context)
                                    .resetForSignedOut();

                                Navigator.of(context).pushNamedAndRemoveUntil(
                                  CairnRoutes.signedOut,
                                  (r) => false,
                                );
                              } catch (_) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Unable to sign out. Please try again.',
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  const CairnIconBox(
                                    child: Icon(
                                      Icons.logout_rounded,
                                      size: 18,
                                      color: CairnColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      'Sign out',
                                      style: CairnTypography.subtitle(),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: CairnColors.textSecondary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: CairnTypography.bodyLarge()),
          ),
          CairnSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SettingsLinkRow extends StatelessWidget {
  const _SettingsLinkRow({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            CairnIconBox(
              child: Icon(icon, size: 18, color: CairnColors.textPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: CairnTypography.subtitle()),
            ),
            if (trailing != null) ...[
              Text(
                trailing!,
                style: CairnTypography.body(color: CairnColors.textSecondary),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: CairnColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

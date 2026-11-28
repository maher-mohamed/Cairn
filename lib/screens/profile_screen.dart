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

/// Screen 14: Verified skill profile with editable info, live strengths/gaps,
/// verified projects & quick links to Skills, Join Requests, Academy, Plans & Settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onSwitchTab,
  });

  final ValueChanged<CairnTab> onSwitchTab;

  Future<void> _showEditProfileSheet(
    BuildContext context,
    CairnAppState state,
  ) {
    final nameCtrl = TextEditingController(text: state.userName);
    final headlineCtrl = TextEditingController(text: state.headline);

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CairnColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            CairnSpacing.screenHorizontal,
            20,
            CairnSpacing.screenHorizontal,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit profile', style: CairnTypography.headline()),
              const SizedBox(height: 16),
              CairnTextField(label: 'Full name', controller: nameCtrl),
              const SizedBox(height: 14),
              CairnTextField(label: 'Bio & location', controller: headlineCtrl),
              const SizedBox(height: 20),
              CairnPrimaryButton(
                label: 'Save profile',
                onPressed: () {
                  state.updateProfile(
                    name: nameCtrl.text,
                    headline: headlineCtrl.text,
                  );
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final strengths = state.strengths;
    final gaps = state.gaps;
    final reviews = state.verifiedReviews;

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
              12,
              CairnSpacing.screenHorizontal,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      CairnAvatar(
                        letter: state.firstName[0],
                        color: CairnColors.avatarBlue,
                        size: 76,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        state.userName,
                        style: CairnTypography.displayMedium(),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.headline,
                        style: CairnTypography.body(
                          color: CairnColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          CairnOutlinePillButton(
                            label: 'Edit profile',
                            onPressed: () =>
                                _showEditProfileSheet(context, state),
                          ),
                          CairnOutlinePillButton(
                            label: 'Edit skills',
                            onPressed: () => Navigator.of(context)
                                .pushNamed(CairnRoutes.skills),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        value: '${reviews.length}',
                        label: 'projects',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        value: state.averageRating.toStringAsFixed(1),
                        label: 'avg rating',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        value: '${strengths.length}',
                        label: 'strengths',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                CairnSectionHeader(
                  title: 'SELF-REPORTED STRENGTHS',
                  actionLabel: 'Edit skills',
                  onActionTap: () =>
                      Navigator.of(context).pushNamed(CairnRoutes.skills),
                ),
                const SizedBox(height: 12),
                CairnCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: strengths.isEmpty
                      ? Text(
                          'Rate skills at 60% or higher to highlight your strengths.',
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                        )
                      : Column(
                          children: [
                            for (final s in strengths)
                              _SkillScoreRow(
                                name: s.name,
                                track: s.track,
                                score: s.level,
                                color: CairnColors.primary,
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: 24),
                CairnSectionHeader(
                  title: 'DEVELOPMENT AREAS · SELF-REPORTED',
                  actionLabel: 'Fix these',
                  onActionTap: () => onSwitchTab(CairnTab.learn),
                ),
                const SizedBox(height: 12),
                CairnCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: gaps.isEmpty
                      ? Text(
                          'No skill gaps flagged right now. Add new skills you want to learn.',
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                        )
                      : Column(
                          children: [
                            for (final g in gaps)
                              _SkillScoreRow(
                                name: g.name,
                                track: g.track,
                                score: g.level,
                                color: CairnColors.amberBadgeText,
                              ),
                          ],
                        ),
                ),
                const SizedBox(height: 24),
                const CairnSectionHeader(title: 'PROJECT REVIEWS · PREVIEW'),
                const SizedBox(height: 12),
                for (final rev in reviews) ...[
                  CairnCard(
                    onTap: () =>
                        Navigator.of(context).pushNamed(CairnRoutes.review),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rev.projectTitle,
                                style: CairnTypography.subtitle(),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Demo checklist · ${rev.metCount} of ${rev.totalCount} items checked',
                                style: CairnTypography.body(
                                  color: CairnColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        CairnBadge(
                          label: 'Preview ${rev.score.toStringAsFixed(1)} / 10',
                          tone: CairnBadgeTone.emerald,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 14),
                const CairnSectionHeader(title: 'ACCOUNT & TEAM'),
                const SizedBox(height: 12),
                CairnCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      _AccountNavRow(
                        icon: Icons.tune_rounded,
                        label: 'My skills & tracks',
                        onTap: () =>
                            Navigator.of(context).pushNamed(CairnRoutes.skills),
                      ),
                      const Divider(height: 1, color: CairnColors.borderSubtle),
                      _AccountNavRow(
                        icon: Icons.group_add_outlined,
                        label: 'Team join requests',
                        badgeText: state.pendingJoinRequestsCount > 0
                            ? '${state.pendingJoinRequestsCount}'
                            : null,
                        onTap: () => Navigator.of(context)
                            .pushNamed(CairnRoutes.joinRequests),
                      ),
                      const Divider(height: 1, color: CairnColors.borderSubtle),
                      _AccountNavRow(
                        icon: Icons.workspace_premium_outlined,
                        label: state.isPlusPlan
                            ? 'Plans · Cairn Plus'
                            : 'Plans & Cairn Plus',
                        onTap: () =>
                            Navigator.of(context).pushNamed(CairnRoutes.plans),
                      ),
                      const Divider(height: 1, color: CairnColors.borderSubtle),
                      _AccountNavRow(
                        icon: Icons.school_outlined,
                        label: 'Academy dashboard',
                        onTap: () => Navigator.of(context)
                            .pushNamed(CairnRoutes.academy),
                      ),
                      const Divider(height: 1, color: CairnColors.borderSubtle),
                      _AccountNavRow(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        onTap: () => Navigator.of(context)
                            .pushNamed(CairnRoutes.settings),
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

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return CairnCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        children: [
          Text(
            value,
            style: CairnTypography.headline().copyWith(fontSize: 22),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: CairnTypography.body(color: CairnColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _SkillScoreRow extends StatelessWidget {
  const _SkillScoreRow({
    required this.name,
    this.track,
    required this.score,
    required this.color,
  });

  final String name;
  final String? track;
  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: CairnTypography.bodyLarge()),
                if (track != null)
                  Text(
                    track!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CairnTypography.label(
                      color: CairnColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: CairnProgressBar(
              value: score / 100.0,
              color: color,
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 30,
            child: Text(
              '$score',
              textAlign: TextAlign.right,
              style: CairnTypography.body(color: CairnColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountNavRow extends StatelessWidget {
  const _AccountNavRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeText,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: CairnColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: CairnTypography.subtitle()),
            ),
            if (badgeText != null) ...[
              CairnBadge(
                label: badgeText!,
                tone: CairnBadgeTone.emerald,
              ),
              const SizedBox(width: 8),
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

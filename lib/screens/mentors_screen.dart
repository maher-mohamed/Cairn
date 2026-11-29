import 'package:material_ui/material_ui.dart';

import '../data/cairn_demo_data.dart';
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

/// Screen 17: Mentors directory with track filters & upcoming booked sessions.
class MentorsScreen extends StatefulWidget {
  const MentorsScreen({super.key});

  @override
  State<MentorsScreen> createState() => _MentorsScreenState();
}

class _MentorsScreenState extends State<MentorsScreen> {
  String _selectedTrack = 'All';

  static const _filters = ['All', 'Backend', 'Data', 'Design'];

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final mentors = CairnDemoData.mentors
        .where((m) => _selectedTrack == 'All' || m.track == _selectedTrack)
        .toList();

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Mentors',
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
                      'Mentors with 5 or more years in the market.',
                      style: CairnTypography.bodyLarge(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                    if (state.bookings.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const CairnSectionHeader(title: 'UPCOMING SESSIONS'),
                      const SizedBox(height: 10),
                      for (final b in state.bookings) ...[
                        CairnCard(
                          variant: CairnCardVariant.emeraldTint,
                          child: Row(
                            children: [
                              CairnAvatar(
                                letter: b.mentor.letter,
                                color: b.mentor.color,
                                size: 40,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      b.mentor.name,
                                      style: CairnTypography.subtitle(),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${b.slot} · ${b.topic}',
                                      style: CairnTypography.body(
                                        color: CairnColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const CairnBadge(
                                label: 'Confirmed',
                                tone: CairnBadgeTone.emerald,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _filters.map((f) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CairnSelectChip(
                              label: f,
                              selected: _selectedTrack == f,
                              onTap: () => setState(() => _selectedTrack = f),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    for (final m in mentors) ...[
                      CairnCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CairnAvatar(
                                  letter: m.letter,
                                  color: m.color,
                                  size: 46,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name,
                                        style: CairnTypography.title(),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        m.title,
                                        style: CairnTypography.body(
                                          color: CairnColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_border_rounded,
                                  size: 16,
                                  color: CairnColors.textPrimary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${m.rating} · ${m.durationMin} min',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CairnTypography.bodyLarge(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'EGP ${m.priceEgp}',
                                  style: CairnTypography.title(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            CairnSoftButton(
                              label: 'Book session',
                              onPressed: () => Navigator.of(context).pushNamed(
                                CairnRoutes.booking,
                                arguments: m,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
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

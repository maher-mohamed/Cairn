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

/// Screen 18: Book a mentor session.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, this.mentor});

  final MentorItem? mentor;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _selectedSlot = 'Sat 11:00';
  final _topicCtrl = TextEditingController(text: 'Review my API design');

  static const _slots = ['Fri 18:00', 'Sat 11:00', 'Sat 17:00', 'Sun 20:00'];

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    final m = widget.mentor ?? CairnDemoData.mentors.first;

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: 'Book a mentor',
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
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CairnCard(
                              padding: const EdgeInsets.all(18),
                              child: Row(
                                children: [
                                  CairnAvatar(
                                    letter: m.letter,
                                    color: m.color,
                                    size: 48,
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
                            ),
                            const SizedBox(height: 24),
                            const CairnSectionHeader(
                              title: 'PICK A TIME (CAIRO)',
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: _slots.map((slot) {
                                return CairnSelectChip(
                                  label: slot,
                                  selected: _selectedSlot == slot,
                                  onTap: () =>
                                      setState(() => _selectedSlot = slot),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 20),
                            CairnTextField(
                              label: 'What do you want help with?',
                              controller: _topicCtrl,
                            ),
                            const SizedBox(height: 14),
                            CairnCard(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${m.durationMin} min session',
                                      style: CairnTypography.bodyLarge(),
                                    ),
                                  ),
                                  Text(
                                    'EGP ${m.priceEgp}',
                                    style: CairnTypography.title(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    CairnPrimaryButton(
                      label: 'Confirm booking',
                      onPressed: () {
                        state.bookMentor(m, _selectedSlot, _topicCtrl.text);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Booked ${m.name} for $_selectedSlot (Cairo time).',
                            ),
                          ),
                        );
                        Navigator.of(context).maybePop();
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

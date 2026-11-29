import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_motion.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_glass.dart';
import 'home_screen.dart';
import 'insights_screen.dart';
import 'profile_screen.dart';
import 'teams_screen.dart';
import 'workspace_screen.dart';

/// Main tabbed application shell hosting Home, Teams, Project, Learn, and Profile.
class CairnShellScreen extends StatefulWidget {
  const CairnShellScreen({
    super.key,
    this.initialTab = CairnTab.home,
  });

  final CairnTab initialTab;

  @override
  State<CairnShellScreen> createState() => _CairnShellScreenState();
}

class _CairnShellScreenState extends State<CairnShellScreen> {
  late CairnTab _currentTab = widget.initialTab;

  void _selectTab(CairnTab tab) {
    if (tab == _currentTab) return;
    setState(() => _currentTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final Widget page = switch (_currentTab) {
      CairnTab.home => HomeScreen(onSwitchTab: _selectTab),
      CairnTab.teams => const TeamsScreen(),
      CairnTab.project => const WorkspaceScreen(),
      CairnTab.learn => const InsightsScreen(),
      CairnTab.profile => ProfileScreen(onSwitchTab: _selectTab),
    };

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: CairnAmbientBackground(
        child: SafeArea(
          top: false,
          bottom: false,
          child: AnimatedSwitcher(
            duration: CairnMotion.page,
            reverseDuration: CairnMotion.control,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final eased = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
                reverseCurve: Curves.easeInCubic,
              );
              final slide = Tween<Offset>(
                begin: const Offset(0, 0.035),
                end: Offset.zero,
              ).animate(eased);
              final scale = Tween<double>(
                begin: 0.985,
                end: 1,
              ).animate(eased);
              return FadeTransition(
                opacity: eased,
                child: SlideTransition(
                  position: slide,
                  child: ScaleTransition(scale: scale, child: child),
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<CairnTab>(_currentTab),
              child: page,
            ),
          ),
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: _currentTab,
        onSelectTab: _selectTab,
      ),
    );
  }
}

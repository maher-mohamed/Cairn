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
      extendBody: true,
      body: CairnAmbientBackground(
        child: SafeArea(
          top: false,
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            reverseDuration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutQuart,
            switchOutCurve: Curves.easeInQuart,
            transitionBuilder: (child, animation) {
              final eased = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutQuart,
                reverseCurve: Curves.easeInQuart,
              );
              final slide = Tween<Offset>(
                begin: const Offset(0, 0.025),
                end: Offset.zero,
              ).animate(eased);
              return FadeTransition(
                opacity: eased,
                child: SlideTransition(position: slide, child: child),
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

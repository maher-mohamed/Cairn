import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../widgets/cairn_bottom_nav.dart';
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
    setState(() => _currentTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final Widget body = switch (_currentTab) {
      CairnTab.home => HomeScreen(onSwitchTab: _selectTab),
      CairnTab.teams => const TeamsScreen(),
      CairnTab.project => const WorkspaceScreen(),
      CairnTab.learn => const InsightsScreen(),
      CairnTab.profile => ProfileScreen(onSwitchTab: _selectTab),
    };

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(bottom: false, child: body),
      bottomNavigationBar: CairnBottomNav(
        currentTab: _currentTab,
        onSelectTab: _selectTab,
      ),
    );
  }
}

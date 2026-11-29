import 'package:material_ui/material_ui.dart';

import 'skills_screen.dart';

/// Screen 04: Onboarding track & skill setup, powered by [SkillsScreen].
class InterestsScreen extends StatelessWidget {
  const InterestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkillsScreen(isOnboarding: true);
  }
}

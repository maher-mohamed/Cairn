import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cairn/screens/academy_screen.dart';
import 'package:cairn/screens/create_team_screen.dart';
import 'package:cairn/screens/mentors_screen.dart';
import 'package:cairn/screens/notifications_screen.dart';
import 'package:cairn/screens/plans_screen.dart';
import 'package:cairn/screens/skills_screen.dart';
import 'package:cairn/screens/team_join_requests_screen.dart';
import 'package:cairn/state/cairn_app_state.dart';
import 'package:cairn/theme/cairn_theme.dart';

void main() {
  Future<void> expectVisibleBody(
    WidgetTester tester, {
    required Widget screen,
    required String bodyText,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = CairnAppState();
    addTearDown(state.dispose);

    await tester.pumpWidget(
      CairnStateScope(
        state: state,
        child: MaterialApp(
          theme: CairnTheme.darkTheme,
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(bodyText), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets('Skills screen renders its body', (tester) async {
    await expectVisibleBody(
      tester,
      screen: const SkillsScreen(),
      bodyText: 'Shape your skill profile',
    );
  });

  testWidgets('Team join requests screen renders its empty guidance', (
    tester,
  ) async {
    await expectVisibleBody(
      tester,
      screen: const TeamJoinRequestsScreen(),
      bodyText: 'Team join requests',
    );
  });

  testWidgets('Plans screen renders the selected plan details', (tester) async {
    await expectVisibleBody(
      tester,
      screen: const PlansScreen(),
      bodyText: 'EGP 0',
    );
  });

  testWidgets('Academy dashboard renders its learning hero', (tester) async {
    await expectVisibleBody(
      tester,
      screen: const AcademyScreen(),
      bodyText: 'Build skills that\\nship real work.',
    );
  });

  testWidgets('Create team screen renders its form guidance', (tester) async {
    await expectVisibleBody(
      tester,
      screen: const CreateTeamScreen(),
      bodyText:
          'Your team is open to people from every tech track. You do not choose required skills. After you approve members and mark the team ready, Cairn analyzes all accepted profiles before preparing the project brief.',
    );
  });

  testWidgets('Notifications screen renders its empty state', (tester) async {
    await expectVisibleBody(
      tester,
      screen: const NotificationsScreen(),
      bodyText: 'All caught up',
    );
  });

  testWidgets('Mentors screen renders its directory introduction', (
    tester,
  ) async {
    await expectVisibleBody(
      tester,
      screen: const MentorsScreen(),
      bodyText: 'Mentors with 5 or more years in the market.',
    );
  });
}

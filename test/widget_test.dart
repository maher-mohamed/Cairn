import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cairnn/main.dart';
import 'package:cairnn/navigation/cairn_routes.dart';
import 'package:cairnn/screens/cairn_shell_screen.dart';
import 'package:cairnn/screens/chat_screen.dart';
import 'package:cairnn/screens/insights_screen.dart';
import 'package:cairnn/screens/skills_screen.dart';
import 'package:cairnn/state/cairn_app_state.dart';
import 'package:cairnn/theme/cairn_theme.dart';
import 'package:cairnn/widgets/cairn_bottom_nav.dart';

void main() {
  testWidgets(
    'Onboarding carousel navigates through welcome, signup, and skills to home',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CairnApp());
      await tester.pumpAndSettle();

      // Slide 1
      expect(
        find.text('Join teams that actually need your skills'),
        findsOneWidget,
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Slide 2
      expect(
        find.text('One clear brief.\nA fixed deadline.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Slide 3 -> Get started -> WelcomeScreen
      expect(find.text('Get started'), findsOneWidget);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      expect(find.text('Build with a team that\nneeds you.'), findsOneWidget);

      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      expect(find.text('Create your account'), findsOneWidget);

      await tester.ensureVisible(find.text('Create account').last);
      await tester.tap(find.text('Create account').last);
      await tester.pumpAndSettle();
      expect(find.text('What do you build?'), findsOneWidget);

      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Youssef'), findsWidgets);
      expect(find.text('No active project'), findsOneWidget);
    },
  );

  testWidgets(
    'Adding a low-rated skill in SkillsScreen updates InsightsScreen',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final appState = CairnAppState();
      addTearDown(appState.dispose);

      await tester.pumpWidget(
        CairnStateScope(
          state: appState,
          child: MaterialApp(
            theme: CairnTheme.darkTheme,
            home: const SkillsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Kubernetes');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Kubernetes'), findsOneWidget);

      // Verify InsightsScreen picks up the added low-rated skill
      await tester.pumpWidget(
        CairnStateScope(
          state: appState,
          child: MaterialApp(
            theme: CairnTheme.darkTheme,
            home: const Scaffold(body: SafeArea(child: InsightsScreen())),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kubernetes'), findsOneWidget);
    },
  );

  testWidgets(
    'ChatScreen renders outgoing messages on the right and simulates reply',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final appState = CairnAppState();
      appState.joinTeam(appState.teams.first);
      addTearDown(appState.dispose);

      await tester.pumpWidget(
        CairnStateScope(
          state: appState,
          child: MaterialApp(
            theme: CairnTheme.darkTheme,
            home: const ChatScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      const outgoingText = 'Pushed the new endpoint PR!';
      await tester.enterText(find.byType(TextField), outgoingText);
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();

      final sentTextFinder = find.text(outgoingText);
      expect(sentTextFinder, findsOneWidget);

      // Verify outgoing bubble aligns to the right (WhatsApp-style)
      final alignWidget = tester.widget<Align>(
        find
            .ancestor(
              of: sentTextFinder,
              matching: find.byWidgetPredicate(
                (w) => w is Align && w.alignment == Alignment.centerRight,
              ),
            )
            .first,
      );
      expect(alignWidget.alignment, Alignment.centerRight);

      // Wait for simulated reply timer to finish cleanly
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pumpAndSettle();
      expect(
        find.text('Got it! Updating my task status in the workspace now.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('All 5 shell tabs and all named routes render without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final appState = CairnAppState();
    appState.joinTeam(appState.teams.first);
    addTearDown(appState.dispose);

    // Verify all 5 bottom navigation tabs
    for (final tab in CairnTab.values) {
      await tester.pumpWidget(
        CairnStateScope(
          state: appState,
          child: MaterialApp(
            theme: CairnTheme.darkTheme,
            home: CairnShellScreen(initialTab: tab),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    // Verify every named route in the app renders cleanly
    final routesToCheck = <String, String>{
      CairnRoutes.onboarding: 'Join teams that actually need your skills',
      CairnRoutes.welcome: 'Build with a team that\nneeds you.',
      CairnRoutes.signup: 'Create your account',
      CairnRoutes.signin: 'Welcome back',
      CairnRoutes.interests: 'What do you build?',
      CairnRoutes.skills: 'Shape your skill profile',
      CairnRoutes.teamDetail: 'Team detail',
      CairnRoutes.createTeam: 'Start a team',
      CairnRoutes.brief: 'AI project brief',
      CairnRoutes.chat: 'Store analytics · Chat',
      CairnRoutes.submit: 'Submit work',
      CairnRoutes.review: 'AI review and rating',
      CairnRoutes.study: 'AI study help',
      CairnRoutes.mentors: 'Mentors',
      CairnRoutes.booking: 'Book a mentor',
      CairnRoutes.competitions: 'Competitions',
      CairnRoutes.companies: 'Company projects',
      CairnRoutes.plans: 'Plans',
      CairnRoutes.notifications: 'Notifications',
      CairnRoutes.settings: 'Settings',
      CairnRoutes.academy: 'Academy dashboard',
      CairnRoutes.signedOut: 'You are signed out',
      CairnRoutes.joinRequests: 'Team join requests',
      CairnRoutes.deadlineMissed: 'Submission closed',
      CairnRoutes.emptyState: 'Empty state',
      CairnRoutes.errorState: 'Something went wrong',
    };

    for (final entry in routesToCheck.entries) {
      await tester.pumpWidget(
        CairnApp(
          key: ValueKey(entry.key),
          initialRoute: entry.key,
          appState: appState,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(entry.value),
        findsWidgets,
        reason: 'Missing title on ${entry.key}',
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'Exception on ${entry.key}',
      );
    }
  });
}

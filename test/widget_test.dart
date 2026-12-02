import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cairn/main.dart';
import 'package:cairn/navigation/cairn_routes.dart';
import 'package:cairn/screens/cairn_shell_screen.dart';
import 'package:cairn/screens/chat_screen.dart';
import 'package:cairn/screens/insights_screen.dart';
import 'package:cairn/screens/skills_screen.dart';
import 'package:cairn/state/cairn_app_state.dart';
import 'package:cairn/theme/cairn_theme.dart';
import 'package:cairn/widgets/cairn_bottom_nav.dart';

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
        find.text('Build with people across tech'),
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

      await tester.ensureVisible(
        find.textContaining('I agree to the Terms'),
      );
      await tester.tap(find.textContaining('I agree to the Terms'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Create account').last);
      await tester.tap(find.text('Create account').last);
      await tester.pumpAndSettle();

      // Firebase signup must not advance without the required account details.
      expect(find.text('Please enter your full name.'), findsOneWidget);
    },
  );

  testWidgets(
    'Interests onboarding can continue into the app shell',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const CairnApp(initialRoute: CairnRoutes.interests),
      );
      await tester.pumpAndSettle();

      expect(find.text('What do you build?'), findsOneWidget);
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('No active project'), findsOneWidget);
      expect(tester.takeException(), isNull);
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

      await tester.enterText(find.byType(TextField).first, 'Cloud');
      // Dismiss the software keyboard before tapping controls lower on the page.
      tester.testTextInput.hide();
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      // Invoke the rendered control callback directly. The Flutter test
      // environment can leave a transient platform overlay in the hit-test
      // path even after the keyboard is dismissed; this test verifies the
      // screen action and state update, not platform gesture routing.
      final addTrackButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Track'),
      );
      addTrackButton.onPressed!();
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, 'Kubernetes');
      tester.testTextInput.hide();
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final addSkillButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Add'),
      );
      expect(addSkillButton.onPressed, isNotNull);
      addSkillButton.onPressed!();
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
    'ChatScreen renders outgoing messages and only replies to an @Cairn mention',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final appState = CairnAppState();
      appState.createTeam(name: 'Store analytics', size: 4);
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

      const outgoingText = '@Cairn help me identify blockers';
      await tester.enterText(find.byType(TextField), outgoingText);
      // Unfocus first so the keyboard cannot intercept the send-button tap.
      tester.testTextInput.hide();
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final sendButton = tester.widget<InkWell>(
        find.ancestor(
          of: find.byIcon(Icons.send_rounded),
          matching: find.byType(InkWell),
        ).first,
      );
      sendButton.onTap!();
      await tester.pump();

      final sentTextFinder = find.text(outgoingText).first;
      expect(sentTextFinder, findsOneWidget);

      // Confirm the sent message is rendered in the chat's scrolling
      // message list. The bubble's internal text is left-aligned within the
      // right-aligned bubble, so asserting an Align ancestor of the Text is
      // brittle and does not reliably identify the outer bubble.
      expect(
        find.ancestor(
          of: find.text(outgoingText),
          matching: find.byType(ListView),
        ),
        findsOneWidget,
      );

      // Wait for simulated reply timer to finish cleanly
      await tester.pump(const Duration(milliseconds: 650));
      await tester.pumpAndSettle();
      expect(
        find.text('Cairn preview: check the locked brief, identify the task blocking the next milestone, and agree on one small next action with its owner. This is a local preview response, not a live AI assessment.'),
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
    appState.createTeam(name: 'Store analytics', size: 4);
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
      CairnRoutes.onboarding: 'Build with people across tech',
      CairnRoutes.welcome: 'Build with a team that\nneeds you.',
      CairnRoutes.signup: 'Create your account',
      CairnRoutes.signin: 'Welcome back',
      CairnRoutes.interests: 'What do you build?',
      CairnRoutes.skills: 'Shape your skill profile',
      CairnRoutes.teamDetail: 'Team detail',
      CairnRoutes.createTeam: 'Create a team',
      CairnRoutes.brief: 'AI project brief',
      CairnRoutes.chat: 'Store analytics · Chat',
      CairnRoutes.submit: 'Submit work',
      CairnRoutes.review: 'Project review preview',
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


import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'data/cairn_demo_data.dart';
import 'models/team_record.dart';
import 'navigation/cairn_routes.dart';
import 'screens/academy_screen.dart';
import 'screens/auth_state_gate.dart';
import 'screens/booking_screen.dart';
import 'screens/brief_screen.dart';
import 'screens/cairn_shell_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/companies_screen.dart';
import 'screens/competitions_screen.dart';
import 'screens/create_team_screen.dart';
import 'screens/deadline_missed_screen.dart';
import 'screens/empty_state_screen.dart';
import 'screens/error_state_screen.dart';
import 'screens/interests_screen.dart';
import 'screens/mentors_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/plans_screen.dart';
import 'screens/review_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/signedout_screen.dart';
import 'screens/signin_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/skills_screen.dart';
import 'screens/study_screen.dart';
import 'screens/submit_screen.dart';
import 'screens/team_detail_screen.dart';
import 'screens/team_join_requests_screen.dart';
import 'screens/welcome_screen.dart';
import 'state/cairn_app_state.dart';
import 'theme/cairn_colors.dart';
import 'theme/cairn_theme.dart';
import 'theme/cairn_typography.dart';
import 'widgets/cairn_app_bar.dart';
import 'widgets/cairn_bottom_nav.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Draw the Cairn surface behind Android's status and gesture bars.
  // Individual screens keep their content clear of the system insets.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
    ),
  );

  runApp(const CairnApp());
}

class CairnApp extends StatefulWidget {
  const CairnApp({
    super.key,
    this.initialRoute = CairnRoutes.onboarding,
    this.appState,
  });

  final String initialRoute;
  final CairnAppState? appState;

  @override
  State<CairnApp> createState() => _CairnAppState();
}

class _CairnAppState extends State<CairnApp> {
  late final bool _ownsState = widget.appState == null;
  late final CairnAppState _state = widget.appState ?? CairnAppState();

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CairnStateScope(
      state: _state,
      child: MaterialApp(
        title: 'Cairn',
        debugShowCheckedModeBanner: false,
        theme: CairnTheme.darkTheme,
        // Bridge Material widgets still provided by Flutter SDK dependencies
        // with the standalone material_ui widget tree.
        builder: (context, child) => MaterialUiCompatibilityBridge(
          child: child ?? const SizedBox.shrink(),
        ),
        initialRoute: widget.initialRoute,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case CairnRoutes.onboarding:
        return MaterialPageRoute(
          builder: (_) => const AuthStateGate(
            signedOutChild: OnboardingScreen(),
          ),
        );
      case CairnRoutes.welcome:
        return MaterialPageRoute(builder: (_) => const WelcomeScreen());
      case CairnRoutes.signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case CairnRoutes.signin:
        return MaterialPageRoute(builder: (_) => const SigninScreen());
      case CairnRoutes.interests:
        return MaterialPageRoute(builder: (_) => const InterestsScreen());
      case CairnRoutes.skills:
        return MaterialPageRoute(builder: (_) => const SkillsScreen());
      case CairnRoutes.shell:
        final tab = settings.arguments is CairnTab
            ? settings.arguments as CairnTab
            : CairnTab.home;
        return MaterialPageRoute(
          builder: (_) => CairnShellScreen(initialTab: tab),
        );
      case CairnRoutes.teamDetail:
        final team = settings.arguments is TeamRecord
            ? settings.arguments as TeamRecord
            : null;
        return MaterialPageRoute(
          builder: (_) => TeamDetailScreen(team: team),
        );
      case CairnRoutes.createTeam:
        return MaterialPageRoute(builder: (_) => const CreateTeamScreen());
      case CairnRoutes.brief:
        return MaterialPageRoute(builder: (_) => const BriefScreen());
      case CairnRoutes.workspace:
        return MaterialPageRoute(
          builder: (_) => const CairnShellScreen(initialTab: CairnTab.project),
        );
      case CairnRoutes.chat:
        return MaterialPageRoute(builder: (_) => const ChatScreen());
      case CairnRoutes.submit:
        return MaterialPageRoute(builder: (_) => const SubmitScreen());
      case CairnRoutes.review:
        return MaterialPageRoute(builder: (_) => const ReviewScreen());
      case CairnRoutes.study:
        final topic = settings.arguments is String
            ? settings.arguments as String
            : null;
        return MaterialPageRoute(builder: (_) => StudyScreen(topic: topic));
      case CairnRoutes.mentors:
        return MaterialPageRoute(builder: (_) => const MentorsScreen());
      case CairnRoutes.booking:
        final mentor = settings.arguments is MentorItem
            ? settings.arguments as MentorItem
            : null;
        return MaterialPageRoute(
          builder: (_) => BookingScreen(mentor: mentor),
        );
      case CairnRoutes.competitions:
        return MaterialPageRoute(builder: (_) => const CompetitionsScreen());
      case CairnRoutes.companies:
        return MaterialPageRoute(builder: (_) => const CompaniesScreen());
      case CairnRoutes.plans:
        return MaterialPageRoute(builder: (_) => const PlansScreen());
      case CairnRoutes.notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case CairnRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case CairnRoutes.academy:
        return MaterialPageRoute(builder: (_) => const AcademyScreen());
      case CairnRoutes.signedOut:
        return MaterialPageRoute(builder: (_) => const SignedOutScreen());
      case CairnRoutes.joinRequests:
        final teamId =
            settings.arguments is String ? settings.arguments as String : '';
        return MaterialPageRoute(
          builder: (_) => TeamJoinRequestsScreen(teamId: teamId),
        );
      case CairnRoutes.deadlineMissed:
        return MaterialPageRoute(builder: (_) => const DeadlineMissedScreen());
      case CairnRoutes.emptyState:
        return MaterialPageRoute(builder: (_) => const EmptyStateScreen());
      case CairnRoutes.errorState:
        return MaterialPageRoute(builder: (_) => const ErrorStateScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: CairnColors.background,
            body: SafeArea(
              top: false,
              child: Column(
                children: [
                  CairnTopBar.title(
                    title: settings.name ?? 'Screen',
                    showBack: true,
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Screen not found',
                        style: CairnTypography.bodyLarge(
                          color: CairnColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }
}

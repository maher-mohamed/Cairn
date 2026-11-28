/// Named routes for all Cairn screens.
abstract final class CairnRoutes {
  // 00–04 Onboarding & Auth
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const signup = '/signup';
  static const signin = '/signin';
  static const interests = '/interests';
  static const skills = '/skills';

  // Main tabbed shell (05 Home, 06 Teams, 10 Project/Workspace, 15 Learn/Insights, 14 Profile)
  static const shell = '/app';

  // 07–13 Team & Project flow
  static const teamDetail = '/team';
  static const createTeam = '/create';
  static const brief = '/brief';
  static const workspace = '/workspace';
  static const chat = '/chat';
  static const submit = '/submit';
  static const review = '/review';

  // 16–24 Learn, Marketplace, Account
  static const study = '/study';
  static const mentors = '/mentors';
  static const booking = '/booking';
  static const competitions = '/competitions';
  static const companies = '/companies';
  static const plans = '/plans';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const academy = '/academy';
  static const signedOut = '/signedout';

  // Step 3 extra & state screens
  static const joinRequests = '/join-requests';
  static const deadlineMissed = '/deadline-missed';
  static const emptyState = '/empty-state';
  static const errorState = '/error-state';
}

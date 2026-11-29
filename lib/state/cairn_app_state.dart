import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/cairn_demo_data.dart';
import '../domain/learning_engine.dart';
import '../domain/review_scorer.dart';
import '../domain/skill_analysis.dart';
import '../domain/team_matcher.dart';
import '../models/models.dart';
import '../navigation/cairn_routes.dart';
import '../theme/cairn_colors.dart';

// Re-exported so existing screens that import this file keep compiling.
export '../models/models.dart';

/// Central reactive application state driving all screens in Cairn.
class CairnAppState extends ChangeNotifier {
  /// Demo fixtures are opt-in. Production sessions start with account-owned data only.
  CairnAppState({bool seedDemoData = false}) {
    _teams = seedDemoData ? List.of(CairnDemoData.teams) : [];
    _activeTeam = null;
    _tasks = [];
    _milestones = [];
    _chatMessages = [];
    _joinRequests =
        seedDemoData ? List.of(CairnDemoData.joinRequests) : [];
    _notifications = seedDemoData
        ? [
            const AppNotification(
              title: 'Welcome to Cairn!',
              subtitle: 'Explore open teams or create a team of your own.',
              timeAgo: 'Just now',
              icon: Icons.celebration_rounded,
              isRead: false,
            ),
          ]
        : [];
  }

  Timer? _replyTimer;

  // User profile
  String _userName = '';
  String _email = '';
  String _headline = 'Builder · Set your goals';
  bool _isPlusPlan = false;

  String get userName => _userName;
  String get firstName {
    final trimmed = _userName.trim();
    if (trimmed.isEmpty) return 'Builder';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get email => _email;
  String get headline => _headline;
  bool get isPlusPlan => _isPlusPlan;

  // Tracks & Skills
  final Set<String> _selectedTracks = {};
  final List<UserSkill> _skills = [];

  Set<String> get selectedTracks => Set.unmodifiable(_selectedTracks);
  List<UserSkill> get skills => List.unmodifiable(_skills);

  List<UserSkill> get strengths => SkillAnalysis.strengths(_skills);
  List<UserSkill> get gaps => SkillAnalysis.gaps(_skills);

  /// "What to learn next" insights from the user's skills and tracks.
  List<LearningRecommendation> get insightsRecommendations =>
      LearningEngine.recommend(skills: _skills, tracks: _selectedTracks);

  // Teams & Active Project
  late List<TeamItem> _teams;
  TeamItem? _activeTeam;
  String? _ownedTeamId;
  bool _hasActiveProject = false;
  final Set<String> _pendingJoinTeamIds = {};
  String _activeProjectTitle = '';
  String _activeProjectSubtitle = '';
  String _activeProjectGoal = '';
  List<String> _briefRequirements = [];
  int _daysLeft = 0;
  List<MilestoneItem> _milestones = [];
  List<TaskItem> _tasks = [];

  List<TeamItem> get teams => List.unmodifiable(_teams);
  TeamItem? get activeTeam => _activeTeam;
  bool get hasActiveProject => _hasActiveProject;
  bool isTeamCreator(String teamId) => _ownedTeamId == teamId;
  bool hasRequestedToJoin(String teamId) => _pendingJoinTeamIds.contains(teamId);
  String get activeProjectTitle => _activeProjectTitle;
  String get activeProjectSubtitle => _activeProjectSubtitle;
  String get activeProjectGoal => _activeProjectGoal;
  List<String> get briefRequirements => List.unmodifiable(_briefRequirements);
  int get daysLeft => _daysLeft;
  List<MilestoneItem> get milestones => List.unmodifiable(_milestones);
  List<TaskItem> get tasks => List.unmodifiable(_tasks);

  int get completedTasksCount => _tasks.where((t) => t.status == 'Done').length;
  int get completedMilestonesCount =>
      _milestones.where((m) => m.status == 'Done').length;

  /// Computes a live match score based on user's skills & selected tracks.
  int matchPercentForTeam(TeamItem team) => TeamMatcher.matchPercent(
        team: team,
        skills: _skills,
        tracks: _selectedTracks,
      );

  // Chat
  late final List<ChatMessage> _chatMessages;
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);

  // Submit & Reviews
  final List<bool> _submittedChecks = [false, false, false, false, false, false];
  String _repoLink = '';
  String _demoLink = '';
  final List<ProjectReviewSummary> _verifiedReviews = [];

  List<bool> get submittedChecks => List.unmodifiable(_submittedChecks);
  String get repoLink => _repoLink;
  String get demoLink => _demoLink;
  List<ProjectReviewSummary> get verifiedReviews =>
      List.unmodifiable(_verifiedReviews);
  ProjectReviewSummary? get latestReview =>
      _verifiedReviews.isEmpty ? null : _verifiedReviews.first;

  double get averageRating {
    if (_verifiedReviews.isEmpty) return 0.0;
    final sum = _verifiedReviews.fold<double>(0, (acc, r) => acc + r.score);
    return sum / _verifiedReviews.length;
  }

  // Mentors, Competitions, Companies, Join requests, Notifications, Settings
  final List<MentorBooking> _bookings = [];
  final Set<String> _registeredCompetitions = {};
  final Set<String> _appliedCompanies = {};
  late final List<JoinRequestItem> _joinRequests;
  late final List<AppNotification> _notifications;

  List<MentorBooking> get bookings => List.unmodifiable(_bookings);
  Set<String> get registeredCompetitions =>
      Set.unmodifiable(_registeredCompetitions);
  Set<String> get appliedCompanies => Set.unmodifiable(_appliedCompanies);
  List<JoinRequestItem> get joinRequests => List.unmodifiable(_joinRequests);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;
  bool get hasUnreadNotifications => unreadNotificationCount > 0;
  int get pendingJoinRequestsCount =>
      _joinRequests.where((r) => r.status == 'Pending').length;

  bool _teamActivityNotif = true;
  bool _deadlineNotif = true;
  bool _marketNewsNotif = false;
  bool _visibleToCompanies = true;
  String _language = 'English';

  bool get teamActivityNotif => _teamActivityNotif;
  bool get deadlineNotif => _deadlineNotif;
  bool get marketNewsNotif => _marketNewsNotif;
  bool get visibleToCompanies => _visibleToCompanies;
  String get language => _language;

  // --- Session lifecycle ---

  /// Clears all account-scoped in-memory data before a different user session
  /// is shown. This intentionally does not restore demo fixtures.
  void resetForSignedOut() {
    _replyTimer?.cancel();
    _replyTimer = null;

    _userName = '';
    _email = '';
    _headline = 'Builder · Set your goals';
    _isPlusPlan = false;

    _selectedTracks.clear();
    _skills.clear();

    _teams.clear();
    _activeTeam = null;
    _ownedTeamId = null;
    _hasActiveProject = false;
    _pendingJoinTeamIds.clear();
    _activeProjectTitle = '';
    _activeProjectSubtitle = '';
    _activeProjectGoal = '';
    _briefRequirements = [];
    _daysLeft = 0;
    _milestones = [];
    _tasks = [];
    _chatMessages.clear();

    for (var i = 0; i < _submittedChecks.length; i++) {
      _submittedChecks[i] = false;
    }
    _repoLink = '';
    _demoLink = '';
    _verifiedReviews.clear();

    _bookings.clear();
    _registeredCompetitions.clear();
    _appliedCompanies.clear();
    _joinRequests.clear();
    _notifications.clear();

    _teamActivityNotif = true;
    _deadlineNotif = true;
    _marketNewsNotif = false;
    _visibleToCompanies = true;
    _language = 'English';

    notifyListeners();
  }

  // --- Mutations ---

  void updateProfile({
    String? name,
    String? email,
    String? headline,
  }) {
    if (name != null && name.trim().isNotEmpty) _userName = name.trim();
    if (email != null && email.trim().isNotEmpty) _email = email.trim();
    if (headline != null && headline.trim().isNotEmpty) {
      _headline = headline.trim();
    }
    notifyListeners();
  }

  void toggleTrack(String track) {
    if (_selectedTracks.contains(track)) {
      _selectedTracks.remove(track);
    } else {
      _selectedTracks.add(track);
    }
    notifyListeners();
  }

  void setSkillLevel(
    String skillName,
    int level, {
    String? track,
  }) {
    final clamped = level.clamp(5, 100).toInt();
    final idx = _skills.indexWhere(
      (skill) =>
          skill.name.toLowerCase() == skillName.toLowerCase() &&
          skill.track == track,
    );
    if (idx >= 0) {
      _skills[idx] = _skills[idx].copyWith(level: clamped);
    } else {
      _skills.add(
        UserSkill(
          name: skillName.trim(),
          level: clamped,
          track: track,
        ),
      );
    }
    notifyListeners();
  }

  void addSkill(
    String name, {
    int initialLevel = 35,
    String? track,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final exists = _skills.any(
      (skill) =>
          skill.name.toLowerCase() == trimmed.toLowerCase() &&
          skill.track == track,
    );
    if (exists) return;
    _skills.add(
      UserSkill(
        name: trimmed,
        level: initialLevel.clamp(5, 100).toInt(),
        track: track,
      ),
    );
    notifyListeners();
  }

  void removeSkill(String name, {String? track}) {
    _skills.removeWhere(
      (skill) =>
          skill.name.toLowerCase() == name.toLowerCase() &&
          skill.track == track,
    );
    notifyListeners();
  }

  /// Creates a recruiting team only. Project generation starts after the
  /// creator accepts members and explicitly marks the team ready.
  TeamItem createTeam({
    required String name,
    required int size,
  }) {
    final cleanName = name.trim().isEmpty ? 'New Cairn team' : name.trim();
    final safeSize = size.clamp(2, 6).toInt();
    final trackLabel = _selectedTracks.isEmpty
        ? 'Open tech team'
        : _selectedTracks.join(' · ');
    final newTeam = TeamItem(
      id: 'team-${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      track: trackLabel,
      level: 'All levels',
      currentMembers: 1,
      maxMembers: safeSize,
      matchPercent: 75,
      needs: const [],
      members: [
        TeamMember(
          name: firstName,
          letter: firstName.isEmpty ? 'B' : firstName[0].toUpperCase(),
          color: CairnColors.avatarBlue,
          role: trackLabel == 'Open tech team' ? 'Builder' : trackLabel,
        ),
      ],
      skillGapCovered: 0,
      levelFit: 0,
      availableHours: 0,
      aiReason:
          'Open to every tech track. Cairn analyzes accepted member profiles when the creator starts a project.',
    );

    _teams.insert(0, newTeam);
    _activeTeam = newTeam;
    _ownedTeamId = newTeam.id;
    _hasActiveProject = false;
    _activeProjectTitle = '';
    _activeProjectSubtitle = '';
    _activeProjectGoal = '';
    _briefRequirements = [];
    _daysLeft = 0;
    _milestones = [];
    _tasks = [];
    _chatMessages.clear();
    _notifications.insert(
      0,
      AppNotification(
        title: 'Team created',
        subtitle: 'Your team is recruiting. Review join requests when they arrive.',
        timeAgo: 'now',
        icon: Icons.people_outline_rounded,
        routeTarget: CairnRoutes.shell,
      ),
    );
    notifyListeners();
    return newTeam;
  }

  /// Sends a join request without joining the team or starting its project.
  bool requestToJoin(TeamItem team) {
    if (team.currentMembers >= team.maxMembers) return false;
    if (!_pendingJoinTeamIds.add(team.id)) return false;
    _notifications.insert(
      0,
      AppNotification(
        title: 'Join request sent',
        subtitle: 'Your request to join ${team.name} is pending approval.',
        timeAgo: 'now',
        icon: Icons.hourglass_top_rounded,
        routeTarget: CairnRoutes.shell,
      ),
    );
    notifyListeners();
    return true;
  }

  /// Backwards-compatible entry point; joining now means requesting approval.
  void joinTeam(TeamItem team) {
    requestToJoin(team);
  }

  /// Starts a demo brief only after the creator explicitly marks a team ready.
  /// The live AI profile analysis and brief-generation service are not wired yet.
  bool startProjectForActiveTeam() {
    final team = _activeTeam;
    if (team == null ||
        _ownedTeamId != team.id ||
        team.currentMembers < 2 ||
        _hasActiveProject) {
      return false;
    }

    _activeProjectTitle = 'Inventory Pulse';
    _activeProjectSubtitle =
        'Curated library blueprint preview for ${team.name}. Live AI adaptation to member profiles is not connected in this build.';
    _activeProjectGoal =
        'Build an inventory operations dashboard that imports sales data, tracks product stock, and helps a small retailer act on low-stock alerts.';
    _briefRequirements = List.of(CairnDemoData.briefRequirements);
    _daysLeft = 21;
    _milestones = const [
      MilestoneItem(title: 'Repository, schema, and CI', status: 'In progress'),
      MilestoneItem(title: 'CSV import and stock API', status: 'To do'),
      MilestoneItem(title: 'Dashboard and low-stock alerts', status: 'To do'),
      MilestoneItem(title: 'Testing, deployment, and delivery', status: 'To do'),
    ];
    final members = team.members;
    _tasks = [
      TaskItem(
        title: 'Confirm data model and initialize the repository',
        assignee: members.first.name,
        status: 'In progress',
      ),
      TaskItem(
        title: 'Implement CSV import and stock API',
        assignee: members.length > 1 ? members[1].name : members.first.name,
        status: 'To do',
      ),
      TaskItem(
        title: 'Build dashboard and low-stock alerts',
        assignee: members.last.name,
        status: 'To do',
      ),
      TaskItem(
        title: 'Add automated tests and deployment guide',
        assignee: members.first.name,
        status: 'To do',
      ),
    ];
    _hasActiveProject = true;
    _notifications.insert(
      0,
      const AppNotification(
        title: 'Project brief preview ready',
        subtitle: 'Demo template · 21-day preview schedule',
        timeAgo: 'now',
        icon: Icons.auto_awesome_outlined,
        routeTarget: CairnRoutes.brief,
      ),
    );
    notifyListeners();
    return true;
  }

  void cycleTaskStatus(int index) {
    if (index < 0 || index >= _tasks.length) return;
    final current = _tasks[index];
    final nextStatus = switch (current.status) {
      'To do' => 'In progress',
      'In progress' => 'Done',
      _ => 'To do',
    };
    _tasks[index] = TaskItem(
      title: current.title,
      assignee: current.assignee,
      status: nextStatus,
    );
    notifyListeners();
  }

  void addTask({required String title, required String assignee}) {
    final clean = title.trim();
    if (clean.isEmpty) return;
    _tasks.add(
      TaskItem(
        title: clean,
        assignee: assignee.trim().isEmpty ? 'You' : assignee.trim(),
        status: 'To do',
      ),
    );
    notifyListeners();
  }

  void cycleMilestoneStatus(int index) {
    if (index < 0 || index >= _milestones.length) return;
    final current = _milestones[index];
    final nextStatus = switch (current.status) {
      'To do' => 'In progress',
      'In progress' => 'Done',
      _ => 'To do',
    };
    _milestones[index] = MilestoneItem(
      title: current.title,
      status: nextStatus,
    );
    notifyListeners();
  }

  void sendChatMessage(String text, {bool simulateReply = true}) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    _chatMessages.add(
      ChatMessage(
        sender: 'You',
        text: clean,
        isMe: true,
        timeLabel: _nowLabel(),
        isRead: true,
      ),
    );
    notifyListeners();

    final mentionsCairn = RegExp(
      r'(^|\s)@cairn\b',
      caseSensitive: false,
    ).hasMatch(clean);
    if (!simulateReply || !mentionsCairn) return;

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 550), () {
      final prompt = clean
          .replaceFirst(
            RegExp(r'(^|\s)@cairn\b', caseSensitive: false),
            '',
          )
          .trim()
          .toLowerCase();
      final response = prompt.contains('blocker') ||
              prompt.contains('stuck') ||
              prompt.contains('help')
          ? 'Cairn preview: check the locked brief, identify the task blocking the next milestone, and agree on one small next action with its owner. This is a local preview response, not a live AI assessment.'
          : 'Cairn preview: I can help interpret the locked brief and plan the next step. Live project-aware AI assistance is not connected in this build.';
      _chatMessages.add(
        ChatMessage(
          sender: 'Cairn AI · Preview',
          text: response,
          isAi: true,
          timeLabel: _nowLabel(),
        ),
      );
      notifyListeners();
    });
  }

  void toggleSubmissionCheck(int index) {
    if (index < 0 || index >= _submittedChecks.length) return;
    _submittedChecks[index] = !_submittedChecks[index];
    notifyListeners();
  }

  void submitProjectForReview({
    required String repoLink,
    required String demoLink,
  }) {
    _repoLink = repoLink.trim();
    _demoLink = demoLink.trim();
    final met = _submittedChecks.where((c) => c).length;
    final total = _submittedChecks.length;
    final summary = ReviewScorer.score(
      projectTitle: _activeProjectTitle,
      metCount: met,
      totalCount: total,
    );

    final existingIdx = _verifiedReviews.indexWhere(
      (r) => r.projectTitle == summary.projectTitle,
    );
    if (existingIdx >= 0) {
      _verifiedReviews[existingIdx] = summary;
    } else {
      _verifiedReviews.insert(0, summary);
    }

    _notifications.insert(
      0,
      AppNotification(
        title: 'AI review ready: ${summary.score}/10',
        subtitle: '$_activeProjectTitle · $met of $total requirements met',
        timeAgo: 'now',
        icon: Icons.verified_outlined,
        routeTarget: CairnRoutes.review,
      ),
    );
    notifyListeners();
  }

  void bookMentor(MentorItem mentor, String slot, String topic) {
    _bookings.insert(
      0,
      MentorBooking(
        mentor: mentor,
        slot: slot,
        topic: topic.trim().isEmpty ? 'Project review' : topic.trim(),
      ),
    );
    _notifications.insert(
      0,
      AppNotification(
        title: 'Session booked with ${mentor.name}',
        subtitle: '$slot Cairo time · ${mentor.durationMin} min',
        timeAgo: 'now',
        icon: Icons.calendar_today_outlined,
        routeTarget: CairnRoutes.mentors,
      ),
    );
    notifyListeners();
  }

  void registerCompetition(String name) {
    _registeredCompetitions.add(name);
    notifyListeners();
  }

  void applyToCompanyProject(String projectTitle) {
    _appliedCompanies.add(projectTitle);
    notifyListeners();
  }

  void updateJoinRequestStatus(int index, String status) {
    if (index < 0 || index >= _joinRequests.length) return;
    final request = _joinRequests[index];
    if (request.status != 'Pending') return;

    _joinRequests[index] = request.copyWith(status: status);

    final team = _activeTeam;
    if (status == 'Accepted' &&
        team != null &&
        _ownedTeamId == team.id &&
        request.teamName.trim().toLowerCase() == team.name.trim().toLowerCase() &&
        team.currentMembers < team.maxMembers) {
      final member = TeamMember(
        name: request.applicantName,
        letter: request.letter,
        color: request.color,
        role: request.trackAndSkill,
      );
      final updatedTeam = team.copyWith(
        currentMembers: team.currentMembers + 1,
        members: [...team.members, member],
      );
      _activeTeam = updatedTeam;
      final teamIndex = _teams.indexWhere((item) => item.id == team.id);
      if (teamIndex >= 0) _teams[teamIndex] = updatedTeam;
    }
    notifyListeners();
  }

  void markNotificationRead(int index) {
    if (index < 0 || index >= _notifications.length) return;
    if (_notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void setPlusPlan(bool isPlus) {
    _isPlusPlan = isPlus;
    notifyListeners();
  }

  void setSetting({
    bool? teamActivity,
    bool? deadlineReminders,
    bool? marketNews,
    bool? visibleToCompanies,
    String? language,
  }) {
    if (teamActivity != null) _teamActivityNotif = teamActivity;
    if (deadlineReminders != null) _deadlineNotif = deadlineReminders;
    if (marketNews != null) _marketNewsNotif = marketNews;
    if (visibleToCompanies != null) _visibleToCompanies = visibleToCompanies;
    if (language != null) _language = language;
    notifyListeners();
  }

  static String _nowLabel() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    super.dispose();
  }
}

/// InheritedNotifier providing [CairnAppState] to the whole widget tree.
class CairnStateScope extends InheritedNotifier<CairnAppState> {
  const CairnStateScope({
    super.key,
    required CairnAppState state,
    required super.child,
  }) : super(notifier: state);

  static CairnAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CairnStateScope>();
    assert(scope != null, 'No CairnStateScope found in widget tree');
    return scope!.notifier!;
  }

  static CairnAppState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<CairnStateScope>();
    final scope = element?.widget as CairnStateScope?;
    assert(scope != null, 'No CairnStateScope found in widget tree');
    return scope!.notifier!;
  }
}

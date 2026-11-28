import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/cairn_demo_data.dart';
import '../navigation/cairn_routes.dart';
import '../theme/cairn_colors.dart';

class UserSkill {
  const UserSkill({
    required this.name,
    required this.level,
  });

  final String name;
  final int level; // 0..100

  String get label {
    if (level >= 72) return 'Advanced';
    if (level >= 45) return 'Intermediate';
    return 'Beginner';
  }

  UserSkill copyWith({String? name, int? level}) => UserSkill(
        name: name ?? this.name,
        level: level ?? this.level,
      );
}

class LearningRecommendation {
  const LearningRecommendation({
    required this.rank,
    required this.title,
    required this.priority,
    required this.description,
    required this.isHighPriority,
  });

  final int rank;
  final String title;
  final String priority;
  final String description;
  final bool isHighPriority;
}

class MentorBooking {
  const MentorBooking({
    required this.mentor,
    required this.slot,
    required this.topic,
  });

  final MentorItem mentor;
  final String slot;
  final String topic;
}

class ProjectReviewSummary {
  const ProjectReviewSummary({
    required this.projectTitle,
    required this.score,
    required this.metCount,
    required this.totalCount,
    required this.briefMatch,
    required this.codeQuality,
    required this.testsScore,
    required this.onTimeScore,
  });

  final String projectTitle;
  final double score;
  final int metCount;
  final int totalCount;
  final int briefMatch;
  final int codeQuality;
  final int testsScore;
  final int onTimeScore;
}

class AppNotification {
  const AppNotification({
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.icon,
    this.routeTarget,
    this.isRead = false,
  });

  final String title;
  final String subtitle;
  final String timeAgo;
  final IconData icon;
  final String? routeTarget;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
        title: title,
        subtitle: subtitle,
        timeAgo: timeAgo,
        icon: icon,
        routeTarget: routeTarget,
        isRead: isRead ?? this.isRead,
      );
}

/// Central reactive application state driving all screens in Cairn.
class CairnAppState extends ChangeNotifier {
  CairnAppState() {
    _teams = List.of(CairnDemoData.teams);
    _activeTeam = null;
    _tasks = [];
    _milestones = [];
    _chatMessages = [];
    _joinRequests = [];
    _notifications = [
      const AppNotification(
        title: 'Welcome to Cairn!',
        subtitle: 'Explore teams matching your skills or start your own project.',
        timeAgo: 'Just now',
        icon: Icons.celebration_rounded,
        isRead: false,
      ),
    ];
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

  List<UserSkill> get strengths {
    final list = _skills.where((s) => s.level >= 60).toList()
      ..sort((a, b) => b.level.compareTo(a.level));
    return list;
  }

  List<UserSkill> get gaps {
    final list = _skills.where((s) => s.level < 60).toList()
      ..sort((a, b) => a.level.compareTo(b.level));
    return list;
  }

  /// Dynamically generates "What to learn next" insights from user's skills & tracks.
  List<LearningRecommendation> get insightsRecommendations {
    final results = <LearningRecommendation>[];
    final seen = <String>{};

    // 1. Prioritize existing weak skills (< 60%)
    final sortedGaps = List<UserSkill>.from(gaps);
    for (final skill in sortedGaps) {
      if (results.length >= 4) break;
      seen.add(skill.name.toLowerCase());
      final isHigh = skill.level < 40;
      results.add(
        LearningRecommendation(
          rank: results.length + 1,
          title: skill.name,
          priority: isHigh ? 'High' : 'Medium',
          isHighPriority: isHigh,
          description: _descriptionForSkill(skill.name, skill.level),
        ),
      );
    }

    // 2. Suggest track-specific skills missing from the user's profile
    const trackSuggestions = <String, List<String>>{
      'Backend': ['Docker', 'Testing', 'FastAPI', 'PostgreSQL'],
      'Frontend': ['React', 'TypeScript', 'CSS Grid'],
      'Mobile': ['Flutter', 'Dart', 'State management'],
      'Data & AI': ['pandas', 'Machine learning', 'SQL'],
      'DevOps': ['Docker', 'CI/CD', 'Linux'],
      'UI design': ['Design systems', 'Figma', 'Accessibility'],
    };

    for (final track in _selectedTracks) {
      final suggestions = trackSuggestions[track] ?? const [];
      for (final s in suggestions) {
        if (results.length >= 4) break;
        if (!seen.contains(s.toLowerCase()) &&
            !_skills.any((u) => u.name.toLowerCase() == s.toLowerCase())) {
          seen.add(s.toLowerCase());
          results.add(
            LearningRecommendation(
              rank: results.length + 1,
              title: s,
              priority: 'Medium',
              isHighPriority: false,
              description:
                  'Recommended for your $track track and active project requirements.',
            ),
          );
        }
      }
    }

    // 3. Fallback if all skills are strong (>= 60%)
    if (results.isEmpty && _skills.isNotEmpty) {
      final lowest = List<UserSkill>.from(_skills)
        ..sort((a, b) => a.level.compareTo(b.level));
      for (final s in lowest.take(3)) {
        results.add(
          LearningRecommendation(
            rank: results.length + 1,
            title: s.name,
            priority: 'Level up',
            isHighPriority: false,
            description:
                'You are already solid (${s.level}%). One more shipped project takes you to mastery.',
          ),
        );
      }
    }

    return results;
  }

  String _descriptionForSkill(String skillName, int level) {
    final lower = skillName.toLowerCase();
    if (lower.contains('docker')) {
      return 'Needed for your deploy task. Currently at $level% — 6 of 10 backend postings ask for it.';
    }
    if (lower.contains('test') || lower.contains('pytest')) {
      return 'Currently at $level%. Adding unit tests lifts your AI delivery score and code reliability.';
    }
    if (lower.contains('rest') || lower.contains('api')) {
      return 'Currently at $level%. You are close — building one more endpoint gets you to advanced.';
    }
    return 'Currently rated $level%. Practicing this closes a key gap for your selected tracks.';
  }

  // Teams & Active Project
  late List<TeamItem> _teams;
  TeamItem? _activeTeam;
  String _activeProjectTitle = '';
  String _activeProjectSubtitle = '';
  String _activeProjectGoal = '';
  List<String> _briefRequirements = [];
  int _daysLeft = 0;
  List<MilestoneItem> _milestones = [];
  List<TaskItem> _tasks = [];

  List<TeamItem> get teams => List.unmodifiable(_teams);
  TeamItem? get activeTeam => _activeTeam;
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
  int matchPercentForTeam(TeamItem team) {
    int bonus = 0;
    for (final track in _selectedTracks) {
      if (track.toLowerCase().contains(team.track.toLowerCase()) ||
          (team.track == 'Data' && track == 'Data & AI')) {
        bonus += 3;
      }
    }
    for (final need in team.needs) {
      final cleanNeed = need.replaceFirst('Needs ', '').toLowerCase();
      for (final skill in _skills) {
        if (skill.level >= 50 &&
            (cleanNeed.contains(skill.name.toLowerCase()) ||
                skill.name.toLowerCase().contains(cleanNeed))) {
          bonus += 4;
        }
      }
    }
    return (team.matchPercent - 4 + bonus).clamp(55, 99);
  }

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

  void setSkillLevel(String skillName, int level) {
    final clamped = level.clamp(5, 100);
    final idx = _skills.indexWhere(
      (s) => s.name.toLowerCase() == skillName.toLowerCase(),
    );
    if (idx >= 0) {
      _skills[idx] = _skills[idx].copyWith(level: clamped);
    } else {
      _skills.add(UserSkill(name: skillName.trim(), level: clamped));
    }
    notifyListeners();
  }

  void addSkill(String name, {int initialLevel = 35}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final exists = _skills.any(
      (s) => s.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) return;
    _skills.add(UserSkill(name: trimmed, level: initialLevel.clamp(5, 100)));
    notifyListeners();
  }

  void removeSkill(String name) {
    _skills.removeWhere((s) => s.name.toLowerCase() == name.toLowerCase());
    notifyListeners();
  }

  void joinTeam(TeamItem team) {
    _activeTeam = team;
    _activeProjectTitle = '${team.name} MVP';
    _activeProjectSubtitle =
        'Deliver a production-ready ${team.track.toLowerCase()} solution covering ${team.needs.join(" & ").toLowerCase()}.';
    _activeProjectGoal =
        'Collaborate with ${team.members.map((m) => m.name).join(", ")} to ship every requirement in the locked brief before the fixed deadline.';
    _daysLeft = 21;
    _tasks = [
      TaskItem(
        title: 'Set up repo and team architecture',
        assignee: firstName,
        status: 'Done',
      ),
      TaskItem(
        title: team.needs.isNotEmpty
            ? 'Implement ${team.needs.first.replaceFirst("Needs ", "")} module'
            : 'Build core API endpoints',
        assignee: firstName,
        status: 'In progress',
      ),
      TaskItem(
        title: 'Build primary user flows & UI',
        assignee: team.members.isNotEmpty ? team.members.first.name : 'Teammate',
        status: 'To do',
      ),
    ];
    _chatMessages.add(
      ChatMessage(
        sender: 'Cairn AI',
        text:
            '$firstName joined ${team.name}! Your brief and initial tasks are ready in the workspace.',
        isAi: true,
        timeLabel: _nowLabel(),
      ),
    );
    _notifications.insert(
      0,
      AppNotification(
        title: 'Joined ${team.name}',
        subtitle: 'Workspace and brief are ready',
        timeAgo: 'now',
        icon: Icons.people_outline_rounded,
        routeTarget: CairnRoutes.workspace,
      ),
    );
    notifyListeners();
  }

  void createTeamAndBrief({
    required String name,
    required List<String> missingSkills,
    required int size,
  }) {
    final cleanName = name.trim().isEmpty ? 'Inventory pulse' : name.trim();
    final newTeam = TeamItem(
      id: 'team-${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      track: _selectedTracks.isNotEmpty ? _selectedTracks.first : 'Backend',
      level: 'Intermediate',
      currentMembers: 1,
      maxMembers: size,
      matchPercent: 95,
      needs: missingSkills.isEmpty
          ? ['Needs Frontend']
          : missingSkills.map((s) => 'Needs $s').toList(),
      members: [
        TeamMember(
          name: firstName,
          letter: firstName[0].toUpperCase(),
          color: CairnColors.avatarBlue,
          role: _selectedTracks.isNotEmpty
              ? _selectedTracks.join(' · ')
              : 'Builder',
        ),
      ],
      skillGapCovered: 95,
      levelFit: 92,
      availableHours: 85,
      aiReason: 'Created by you around your strongest tracks.',
    );

    _teams.insert(0, newTeam);
    _activeTeam = newTeam;
    _activeProjectTitle = cleanName;
    _activeProjectSubtitle =
        'A focused ${newTeam.track.toLowerCase()} build designed for $size builders, combining your strengths with ${missingSkills.join(", ")}.';
    _activeProjectGoal =
        'Ship a working, tested MVP for $cleanName with clean documentation and one-command deployment.';
    _briefRequirements = List.of(CairnDemoData.briefRequirements);
    _daysLeft = 28;
    _milestones = const [
      MilestoneItem(title: 'Repo, schema, CI', status: 'In progress'),
      MilestoneItem(title: 'Core API & integration', status: 'To do'),
      MilestoneItem(title: 'UI polish & alerts', status: 'To do'),
      MilestoneItem(title: 'Deploy and deliver', status: 'To do'),
    ];
    _tasks = [
      TaskItem(
        title: 'Initialize repository and architecture',
        assignee: firstName,
        status: 'In progress',
      ),
      const TaskItem(
        title: 'Design API contract & database schema',
        assignee: 'You',
        status: 'To do',
      ),
    ];
    _notifications.insert(
      0,
      AppNotification(
        title: 'Your brief is ready',
        subtitle: '$cleanName, locked',
        timeAgo: 'now',
        icon: Icons.auto_awesome_outlined,
        routeTarget: CairnRoutes.brief,
      ),
    );
    notifyListeners();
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

    if (!simulateReply) return;

    _replyTimer?.cancel();
    _replyTimer = Timer(const Duration(milliseconds: 550), () {
      final lower = clean.toLowerCase();
      final ChatMessage reply;
      if (lower.contains('ai') ||
          lower.contains('docker') ||
          lower.contains('blocker') ||
          lower.contains('deadline')) {
        reply = ChatMessage(
          sender: 'Cairn AI',
          text:
              'Reminder: $_daysLeft days left on $_activeProjectTitle. Keeping tests passing before Dockerizing will boost your review score.',
          isAi: true,
          timeLabel: _nowLabel(),
        );
      } else {
        reply = ChatMessage(
          sender: _activeTeam?.members.isNotEmpty == true
              ? _activeTeam!.members.first.name
              : 'Sara',
          text: 'Got it! Updating my task status in the workspace now.',
          timeLabel: _nowLabel(),
        );
      }
      _chatMessages.add(reply);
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
    final briefScore = ((met / total) * 100).round();
    final codeQuality = (76 + (met * 2)).clamp(70, 96);
    final testsScore = met >= total ? 86 : 68;
    final overall =
        ((briefScore * 0.4 + codeQuality * 0.3 + testsScore * 0.2 + 100 * 0.1) /
                10)
            .clamp(5.0, 9.8);

    final summary = ProjectReviewSummary(
      projectTitle: _activeProjectTitle,
      score: double.parse(overall.toStringAsFixed(1)),
      metCount: met,
      totalCount: total,
      briefMatch: briefScore,
      codeQuality: codeQuality,
      testsScore: testsScore,
      onTimeScore: 100,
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
    _joinRequests[index] = _joinRequests[index].copyWith(status: status);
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

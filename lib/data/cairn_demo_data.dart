import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';

class TeamMember {
  const TeamMember({
    required this.name,
    required this.letter,
    required this.color,
    required this.role,
  });

  final String name;
  final String letter;
  final Color color;
  final String role;
}

class TeamItem {
  const TeamItem({
    required this.id,
    required this.name,
    required this.track,
    required this.level,
    required this.currentMembers,
    required this.maxMembers,
    required this.matchPercent,
    required this.needs,
    required this.members,
    required this.skillGapCovered,
    required this.levelFit,
    required this.availableHours,
    required this.aiReason,
  });

  final String id;
  final String name;
  final String track;
  final String level;
  final int currentMembers;
  final int maxMembers;
  final int matchPercent;
  final List<String> needs;
  final List<TeamMember> members;
  final int skillGapCovered;
  final int levelFit;
  final int availableHours;
  final String aiReason;

  TeamItem copyWith({
    int? currentMembers,
    int? maxMembers,
    List<TeamMember>? members,
  }) {
    return TeamItem(
      id: id,
      name: name,
      track: track,
      level: level,
      currentMembers: currentMembers ?? this.currentMembers,
      maxMembers: maxMembers ?? this.maxMembers,
      matchPercent: matchPercent,
      needs: needs,
      members: members ?? this.members,
      skillGapCovered: skillGapCovered,
      levelFit: levelFit,
      availableHours: availableHours,
      aiReason: aiReason,
    );
  }
}

class MilestoneItem {
  const MilestoneItem({
    required this.title,
    required this.status,
  });

  final String title;
  final String status; // 'Done', 'In progress', 'To do'
}

class TaskItem {
  const TaskItem({
    required this.title,
    required this.assignee,
    required this.status,
  });

  final String title;
  final String assignee;
  final String status; // 'Done', 'In progress', 'To do'
}

class ChatMessage {
  const ChatMessage({
    required this.sender,
    required this.text,
    this.isAi = false,
    this.isMe = false,
    this.timeLabel = '09:30',
    this.isRead = true,
  });

  final String sender;
  final String text;
  final bool isAi;
  final bool isMe;
  final String timeLabel;
  final bool isRead;
}

class MentorItem {
  const MentorItem({
    required this.name,
    required this.letter,
    required this.color,
    required this.title,
    required this.track,
    required this.rating,
    required this.durationMin,
    required this.priceEgp,
  });

  final String name;
  final String letter;
  final Color color;
  final String title;
  final String track;
  final double rating;
  final int durationMin;
  final int priceEgp;
}

class CompanyProjectItem {
  const CompanyProjectItem({
    required this.title,
    required this.company,
    required this.budgetEgp,
    required this.matchPercent,
    required this.skills,
  });

  final String title;
  final String company;
  final int budgetEgp;
  final int matchPercent;
  final List<String> skills;
}

class NotificationItemData {
  const NotificationItemData({
    required this.title,
    required this.subtitle,
    required this.timeAgo,
    required this.icon,
    this.routeTarget,
  });

  final String title;
  final String subtitle;
  final String timeAgo;
  final IconData icon;
  final String? routeTarget;
}

class JoinRequestItem {
  const JoinRequestItem({
    required this.id,
    required this.applicantName,
    required this.letter,
    required this.color,
    required this.trackAndSkill,
    required this.teamName,
    required this.matchPercent,
    required this.timeAgo,
    required this.aiNote,
    this.status = 'Pending',
  });

  final String id;
  final String applicantName;
  final String letter;
  final Color color;
  final String trackAndSkill;
  final String teamName;
  final int matchPercent;
  final String timeAgo;
  final String aiNote;
  final String status;

  JoinRequestItem copyWith({String? status}) => JoinRequestItem(
        id: id,
        applicantName: applicantName,
        letter: letter,
        color: color,
        trackAndSkill: trackAndSkill,
        teamName: teamName,
        matchPercent: matchPercent,
        timeAgo: timeAgo,
        aiNote: aiNote,
        status: status ?? this.status,
      );
}

/// Complete demo dataset matching every screenshot in the Cairn design.
abstract final class CairnDemoData {
  static const tracks = <String>[
    'Backend',
    'Frontend',
    'Mobile',
    'Data & AI',
    'DevOps',
    'UI design',
  ];

  static const initialSkills = <({String name, double level, String label})>[
    (name: 'Python', level: 0.78, label: 'Advanced'),
    (name: 'SQL', level: 0.62, label: 'Intermediate'),
    (name: 'Git', level: 0.63, label: 'Intermediate'),
    (name: 'REST APIs', level: 0.45, label: 'Intermediate'),
  ];

  static const sara = TeamMember(
    name: 'Sara',
    letter: 'S',
    color: CairnColors.avatarPlum,
    role: 'Frontend · React',
  );
  static const karim = TeamMember(
    name: 'Karim',
    letter: 'K',
    color: CairnColors.avatarPurple,
    role: 'Data · pandas',
  );
  static const nour = TeamMember(
    name: 'Nour',
    letter: 'N',
    color: CairnColors.avatarOlive,
    role: 'UI design',
  );
  static const ali = TeamMember(
    name: 'Ali',
    letter: 'A',
    color: CairnColors.avatarTeal,
    role: 'Mobile · Flutter',
  );
  static const mona = TeamMember(
    name: 'Mona',
    letter: 'M',
    color: CairnColors.avatarBrown,
    role: 'Backend · FastAPI',
  );
  static const hassan = TeamMember(
    name: 'Hassan',
    letter: 'H',
    color: CairnColors.avatarGreen,
    role: 'Backend',
  );
  static const dina = TeamMember(
    name: 'Dina',
    letter: 'D',
    color: CairnColors.avatarPlum,
    role: 'Data',
  );
  static const omar = TeamMember(
    name: 'Omar',
    letter: 'O',
    color: CairnColors.avatarLeaf,
    role: 'DevOps',
  );
  static const youssef = TeamMember(
    name: 'Youssef',
    letter: 'Y',
    color: CairnColors.avatarBlue,
    role: 'Backend & Data',
  );
  static const tarek = TeamMember(
    name: 'Tarek',
    letter: 'T',
    color: CairnColors.avatarBurgundy,
    role: 'Data · ML',
  );

  static const teams = <TeamItem>[
    TeamItem(
      id: 'store-analytics',
      name: 'Store analytics',
      track: 'Data',
      level: 'Intermediate',
      currentMembers: 3,
      maxMembers: 4,
      matchPercent: 92,
      needs: ['Needs Backend', 'Needs Python'],
      members: [sara, karim, nour],
      skillGapCovered: 96,
      levelFit: 88,
      availableHours: 80,
      aiReason: 'You know Python and SQL, the team has no one on Backend.',
    ),
    TeamItem(
      id: 'used-cars-app',
      name: 'Used cars app',
      track: 'Mobile',
      level: 'Intermediate',
      currentMembers: 2,
      maxMembers: 4,
      matchPercent: 84,
      needs: ['Needs API integration'],
      members: [ali, mona],
      skillGapCovered: 88,
      levelFit: 84,
      availableHours: 79,
      aiReason:
          'Your REST API and backend experience complements their mobile client.',
    ),
    TeamItem(
      id: 'clinic-booking',
      name: 'Clinic booking',
      track: 'Frontend',
      level: 'Beginner',
      currentMembers: 3,
      maxMembers: 5,
      matchPercent: 78,
      needs: ['Needs React', 'Needs UI design'],
      members: [hassan, dina, omar],
      skillGapCovered: 76,
      levelFit: 80,
      availableHours: 78,
      aiReason: 'Strong team cadence and open slot matching your weekly hours.',
    ),
    TeamItem(
      id: 'study-planner-ai',
      name: 'Study planner AI',
      track: 'Data',
      level: 'Advanced',
      currentMembers: 2,
      maxMembers: 4,
      matchPercent: 71,
      needs: ['Needs Machine learning'],
      members: [youssef, tarek],
      skillGapCovered: 74,
      levelFit: 68,
      availableHours: 72,
      aiReason: 'Python data pipelines fit well with their model workflow.',
    ),
  ];

  static const briefRequirements = <String>[
    'CSV sales import: accept product ID, quantity, and date; validate required columns and return row-level errors for invalid records.',
    'Stock dashboard: show current stock per product, sales trends, and last-updated time, with filters by product and date range.',
    'Low-stock alerts: support a configurable threshold per product and avoid duplicate alerts when stock has not changed.',
    'REST API: expose documented endpoints for imports, product stock, and alert status with input validation and consistent error responses.',
    'Automated tests: cover CSV validation, stock calculations, and alert thresholds, with clear instructions for running the test suite.',
    'Deployment and handoff: provide a reproducible Docker setup and a README covering environment variables, database setup, screenshots, and the live demo.',
  ];

  static const milestones = <MilestoneItem>[
    MilestoneItem(title: 'Repo, schema, CI', status: 'Done'),
    MilestoneItem(title: 'Import and API', status: 'In progress'),
    MilestoneItem(title: 'Dashboard and alerts', status: 'To do'),
    MilestoneItem(title: 'Deploy and deliver', status: 'To do'),
  ];

  static const workspaceTasks = <TaskItem>[
    TaskItem(
      title: 'Set up repo, CI and database schema',
      assignee: 'You',
      status: 'Done',
    ),
    TaskItem(
      title: 'Build sales import endpoint',
      assignee: 'You',
      status: 'In progress',
    ),
    TaskItem(
      title: 'Build stock level chart views',
      assignee: 'Sara',
      status: 'In progress',
    ),
    TaskItem(
      title: 'Implement low-stock alert job',
      assignee: 'Karim',
      status: 'To do',
    ),
  ];

  static const initialChatMessages = <ChatMessage>[
    ChatMessage(
      sender: 'Cairn AI',
      text:
          'Milestone 2 is due Thursday. Import endpoint is the blocker for the dashboard.',
      isAi: true,
      timeLabel: '09:12',
    ),
    ChatMessage(
      sender: 'Sara',
      text: 'I can mock the data until the endpoint is ready.',
      timeLabel: '09:15',
    ),
    ChatMessage(
      sender: 'You',
      text: 'Working on the CSV parser & endpoint now, will push by tonight.',
      isMe: true,
      timeLabel: '09:18',
      isRead: true,
    ),
    ChatMessage(
      sender: 'Karim',
      text: 'Alerts job is next on my list, starting tonight.',
      timeLabel: '09:20',
    ),
  ];

  static const mentors = <MentorItem>[
    MentorItem(
      name: 'Dina Farouk',
      letter: 'D',
      color: CairnColors.avatarPlum,
      title: 'Senior ML engineer · 8 years',
      track: 'Data',
      rating: 4.9,
      durationMin: 60,
      priceEgp: 250,
    ),
    MentorItem(
      name: 'Hassan Mahmoud',
      letter: 'H',
      color: CairnColors.avatarGreen,
      title: 'Backend architect · 11 years',
      track: 'Backend',
      rating: 4.9,
      durationMin: 60,
      priceEgp: 300,
    ),
    MentorItem(
      name: 'Laila Samir',
      letter: 'L',
      color: CairnColors.avatarPlum,
      title: 'Product designer · 6 years',
      track: 'Design',
      rating: 4.9,
      durationMin: 60,
      priceEgp: 200,
    ),
  ];

  static const companyProjects = <CompanyProjectItem>[
    CompanyProjectItem(
      title: 'Retail dashboard',
      company: 'Nile Labs',
      budgetEgp: 12000,
      matchPercent: 88,
      skills: ['Python', 'REST APIs', 'Docker'],
    ),
    CompanyProjectItem(
      title: 'Invoice parser API',
      company: 'Delta Pay',
      budgetEgp: 9500,
      matchPercent: 81,
      skills: ['Python', 'REST APIs', 'Docker'],
    ),
  ];

  static const notifications = <NotificationItemData>[
    NotificationItemData(
      title: 'Your brief is ready',
      subtitle: 'Inventory Pulse, locked',
      timeAgo: '2m',
      icon: Icons.auto_awesome_outlined,
      routeTarget: '/brief',
    ),
    NotificationItemData(
      title: 'Milestone 2 due Thursday',
      subtitle: 'Import endpoint is blocking',
      timeAgo: '1h',
      icon: Icons.access_time_rounded,
      routeTarget: '/workspace',
    ),
    NotificationItemData(
      title: 'Mona wants to join your team',
      subtitle: 'Matches Frontend',
      timeAgo: '3h',
      icon: Icons.people_outline_rounded,
      routeTarget: '/join-requests',
    ),
    NotificationItemData(
      title: 'Build Week 02 is open',
      subtitle: 'Register by Dec 20',
      timeAgo: '1d',
      icon: Icons.emoji_events_outlined,
      routeTarget: '/competitions',
    ),
  ];

  static const joinRequests = <JoinRequestItem>[
    JoinRequestItem(
      id: 'req-mona',
      applicantName: 'Mona',
      letter: 'M',
      color: CairnColors.avatarBrown,
      trackAndSkill: 'Frontend · React & TypeScript',
      teamName: 'Store analytics',
      matchPercent: 91,
      timeAgo: '3h',
      aiNote: 'Covers your open UI responsiveness tasks and joins 12h/week.',
    ),
    JoinRequestItem(
      id: 'req-omar',
      applicantName: 'Omar',
      letter: 'O',
      color: CairnColors.avatarLeaf,
      trackAndSkill: 'DevOps · Docker & CI/CD',
      teamName: 'Inventory Pulse',
      matchPercent: 87,
      timeAgo: '5h',
      aiNote: 'Directly solves the one-command Docker deploy requirement.',
    ),
  ];
}

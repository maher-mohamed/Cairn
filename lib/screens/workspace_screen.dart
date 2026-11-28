import 'package:material_ui/material_ui.dart';

import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_buttons.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_inputs.dart';

/// Screen 10: Interactive Project Workspace with live tasks, add-task sheet,
/// task filters, milestones & quick actions.
class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  String _taskFilter = 'All';

  static const _filters = ['All', 'To do', 'In progress', 'Done'];

  CairnBadgeTone _toneForStatus(String status) {
    return switch (status) {
      'Done' => CairnBadgeTone.emerald,
      'In progress' => CairnBadgeTone.blue,
      _ => CairnBadgeTone.neutral,
    };
  }

  Future<void> _showAddTaskSheet(BuildContext context, CairnAppState state) {
    final titleCtrl = TextEditingController();
    final assignees = [
      'You',
      ...?state.activeTeam?.members.map((m) => m.name),
    ];
    String selectedAssignee = assignees.first;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CairnColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                CairnSpacing.screenHorizontal,
                20,
                CairnSpacing.screenHorizontal,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('New task', style: CairnTypography.headline()),
                  const SizedBox(height: 14),
                  CairnTextField(
                    label: 'Task title',
                    controller: titleCtrl,
                    hintText: 'e.g. Write pytest suite for CSV import',
                  ),
                  const SizedBox(height: 16),
                  const CairnSectionHeader(title: 'ASSIGN TO'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: assignees.map((person) {
                      return CairnSelectChip(
                        label: person,
                        selected: selectedAssignee == person,
                        onTap: () =>
                            setSheetState(() => selectedAssignee = person),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  CairnPrimaryButton(
                    label: 'Add task',
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty) return;
                      state.addTask(
                        title: titleCtrl.text,
                        assignee: selectedAssignee,
                      );
                      Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    if (state.activeTeam == null || !state.hasActiveProject) {
      return Column(
        children: [
          CairnTopBar.brand(
            hasUnreadNotifications: state.hasUnreadNotifications,
            onBellTap: () =>
                Navigator.of(context).pushNamed(CairnRoutes.notifications),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.folder_open_rounded,
                      size: 64,
                      color: CairnColors.textMuted,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.activeTeam == null ? 'No active project workspace' : 'Your team is still recruiting',
                      style: CairnTypography.headline(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.activeTeam == null
                          ? 'Request to join an open team or create a team of your own.'
                          : 'Your team needs accepted members before the creator can start a project. The workspace and brief will appear after the team is ready.',
                      style: CairnTypography.body(
                        color: CairnColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        if (state.activeTeam != null) {
                          Navigator.of(context).pushNamed(
                            CairnRoutes.teamDetail,
                            arguments: state.activeTeam,
                          );
                        } else {
                          Navigator.of(context).pushNamed(
                            CairnRoutes.shell,
                            arguments: CairnTab.teams,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: CairnColors.primary,
                        foregroundColor: CairnColors.background,
                      ),
                      child: Text(
                        state.activeTeam == null ? 'Explore teams' : 'Manage team',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    final tasks = state.tasks;
    final indexedTasks = <({int index, dynamic task})>[
      for (var i = 0; i < tasks.length; i++)
        if (_taskFilter == 'All' || tasks[i].status == _taskFilter)
          (index: i, task: tasks[i]),
    ];

    return Column(
      children: [
        CairnTopBar.brand(
          hasUnreadNotifications: state.hasUnreadNotifications,
          onBellTap: () =>
              Navigator.of(context).pushNamed(CairnRoutes.notifications),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              CairnSpacing.screenHorizontal,
              8,
              CairnSpacing.screenHorizontal,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Fixed deadline card
                CairnCard(
                  variant: CairnCardVariant.deadlineTint,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            const CairnBadge(
                              label: 'Fixed deadline',
                              tone: CairnBadgeTone.red,
                              leading: Icon(
                                Icons.lock_outline_rounded,
                                size: 13,
                                color: CairnColors.redBadgeText,
                              ),
                            ),
                            Text(
                              state.activeProjectTitle,
                              style: CairnTypography.body(
                                color: CairnColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${state.daysLeft}',
                            style: CairnTypography.heroNumber(),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'days left',
                            style: CairnTypography.bodyLarge(
                              color: CairnColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Delivery Thu, Dec 24 · ${state.completedTasksCount} of ${tasks.length} tasks done',
                        style: CairnTypography.body(
                          color: CairnColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      CairnProgressBar(
                        value: tasks.isEmpty
                            ? 0
                            : state.completedTasksCount / tasks.length,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3 quick action tiles: Brief, Chat, Submit
                Row(
                  children: [
                    Expanded(
                      child: _WorkspaceActionTile(
                        icon: Icons.flag_outlined,
                        label: 'Brief',
                        onTap: () =>
                            Navigator.of(context).pushNamed(CairnRoutes.brief),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _WorkspaceActionTile(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Chat',
                        onTap: () =>
                            Navigator.of(context).pushNamed(CairnRoutes.chat),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _WorkspaceActionTile(
                        icon: Icons.send_outlined,
                        label: 'Submit',
                        onTap: () =>
                            Navigator.of(context).pushNamed(CairnRoutes.submit),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                const CairnSectionHeader(title: 'MILESTONES · TAP TO UPDATE'),
                const SizedBox(height: 12),
                CairnCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0;
                          i < state.milestones.length;
                          i++) ...[
                        InkWell(
                          onTap: () => state.cycleMilestoneStatus(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                _MilestoneStatusDot(
                                  status: state.milestones[i].status,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    state.milestones[i].title,
                                    style: CairnTypography.subtitle(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                CairnBadge(
                                  label: state.milestones[i].status,
                                  tone: _toneForStatus(
                                    state.milestones[i].status,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (i < state.milestones.length - 1)
                          const Divider(
                            height: 1,
                            color: CairnColors.borderSubtle,
                          ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                CairnSectionHeader(
                  title: 'TASKS · TAP STATUS TO MOVE',
                  actionLabel: '+ Add task',
                  onActionTap: () => _showAddTaskSheet(context, state),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((f) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: CairnSelectChip(
                          label: f,
                          selected: _taskFilter == f,
                          onTap: () => setState(() => _taskFilter = f),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                if (indexedTasks.isEmpty)
                  CairnCard(
                    child: Text(
                      'No tasks in "$_taskFilter" yet.',
                      style: CairnTypography.body(
                        color: CairnColors.textSecondary,
                      ),
                    ),
                  )
                else
                  for (final entry in indexedTasks) ...[
                    CairnCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.task.title,
                                  style: CairnTypography.subtitle(),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  entry.task.assignee,
                                  style: CairnTypography.body(
                                    color: CairnColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          CairnBadge(
                            label: entry.task.status,
                            tone: _toneForStatus(entry.task.status),
                            outlined: true,
                            onTap: () => state.cycleTaskStatus(entry.index),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WorkspaceActionTile extends StatelessWidget {
  const _WorkspaceActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CairnCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: CairnColors.primary),
          const SizedBox(height: 12),
          Text(label, style: CairnTypography.subtitle()),
        ],
      ),
    );
  }
}

class _MilestoneStatusDot extends StatelessWidget {
  const _MilestoneStatusDot({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    if (status == 'Done') {
      return Container(
        width: 24,
        height: 24,
        decoration: const BoxDecoration(
          color: CairnColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 16,
          color: CairnColors.onPrimary,
        ),
      );
    }
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: status == 'In progress'
              ? CairnColors.blueBadgeText
              : CairnColors.border,
          width: 2.2,
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/cairn_demo_data.dart';
import '../navigation/cairn_routes.dart';
import '../state/cairn_app_state.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_spacing.dart';
import '../theme/cairn_typography.dart';
import '../widgets/cairn_app_bar.dart';
import '../widgets/cairn_bottom_nav.dart';
import '../widgets/cairn_cards.dart';
import '../widgets/cairn_logo.dart';

/// Screen 11: WhatsApp-style team chat with right-aligned outgoing bubbles,
/// left-aligned teammate/AI bubbles, timestamps, read receipts & auto-scroll.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  int _lastCount = 0;

  static const _quickPrompts = [
    'Status update?',
    'Who is on Docker?',
    '@Cairn help me identify blockers',
  ];

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send([String? preset]) {
    final text = (preset ?? _msgCtrl.text).trim();
    if (text.isEmpty) return;
    CairnStateScope.read(context).sendChatMessage(text);
    if (preset == null) _msgCtrl.clear();
    _scrollToBottom();
  }

  Color _avatarColorFor(String sender, TeamItem? team) {
    if (team != null) {
      for (final m in team.members) {
        if (m.name.toLowerCase() == sender.toLowerCase()) return m.color;
      }
    }
    if (sender == 'Karim') return CairnColors.avatarPurple;
    if (sender == 'Sara') return CairnColors.avatarPlum;
    return CairnColors.avatarTeal;
  }

  @override
  Widget build(BuildContext context) {
    final state = CairnStateScope.of(context);
    if (state.activeTeam == null) {
      return Scaffold(
        backgroundColor: CairnColors.background,
        body: SafeArea(top: false,
          child: Column(
            children: [
              CairnTopBar.title(
                title: 'Chat',
                showBack: true,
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
                          Icons.chat_bubble_outline_rounded,
                          size: 64,
                          color: CairnColors.textMuted,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No team chat yet',
                          style: CairnTypography.headline(),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Join a team or create a project team to chat with teammates and AI in real-time.',
                          style: CairnTypography.body(
                            color: CairnColors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final messages = state.chatMessages;
    if (messages.length != _lastCount) {
      _lastCount = messages.length;
      _scrollToBottom();
    }

    return Scaffold(
      backgroundColor: CairnColors.background,
      body: SafeArea(top: false,
        bottom: false,
        child: Column(
          children: [
            CairnTopBar.title(
              title: '${state.activeTeam?.name ?? "Team"} · Chat',
              showBack: true,
              hasUnreadNotifications: state.hasUnreadNotifications,
              onBellTap: () =>
                  Navigator.of(context).pushNamed(CairnRoutes.notifications),
            ),
            Expanded(
              child: ListView.separated(
                controller: _scrollCtrl,
                padding: const EdgeInsets.fromLTRB(
                  CairnSpacing.screenHorizontal,
                  8,
                  CairnSpacing.screenHorizontal,
                  16,
                ),
                itemCount: messages.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final m = messages[index];
                  if (m.isMe) {
                    return _OutgoingBubble(message: m);
                  }
                  return _IncomingBubble(
                    message: m,
                    avatarColor: _avatarColorFor(m.sender, state.activeTeam),
                  );
                },
              ),
            ),
            // Cairn is mention-only. The current local reply is a clearly labelled preview.
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CairnSpacing.screenHorizontal,
                vertical: 4,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Mention @Cairn when you need help with the brief or a blocker.',
                  style: CairnTypography.label(
                    color: CairnColors.textMuted,
                  ),
                ),
              ),
            ),
            // Quick suggestion chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: CairnSpacing.screenHorizontal,
                vertical: 6,
              ),
              child: Row(
                children: _quickPrompts.map((prompt) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => _send(prompt),
                      borderRadius: BorderRadius.circular(CairnRadius.pill),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: CairnColors.surface,
                          borderRadius: BorderRadius.circular(CairnRadius.pill),
                          border: Border.all(color: CairnColors.border),
                        ),
                        child: Text(
                          prompt,
                          style: CairnTypography.badge(
                            color: CairnColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            // Composer bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CairnSpacing.screenHorizontal,
                4,
                CairnSpacing.screenHorizontal,
                12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      onSubmitted: (_) => _send(),
                      textInputAction: TextInputAction.send,
                      style: CairnTypography.bodyLarge(),
                      cursorColor: CairnColors.primary,
                      decoration: const InputDecoration(
                        hintText: 'Message your team',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    onTap: _send,
                    borderRadius: BorderRadius.circular(CairnRadius.button),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: CairnColors.primary,
                        borderRadius: BorderRadius.circular(CairnRadius.button),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        size: 20,
                        color: CairnColors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CairnBottomNav(
        currentTab: CairnTab.project,
        onSelectTab: (tab) => Navigator.of(context).pushNamedAndRemoveUntil(
          CairnRoutes.shell,
          (r) => false,
          arguments: tab,
        ),
      ),
    );
  }
}

class _OutgoingBubble extends StatelessWidget {
  const _OutgoingBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 9),
          decoration: BoxDecoration(
            color: CairnColors.emeraldSoftButton,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
            border: Border.all(
              color: CairnColors.emeraldTintBorder,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  message.text,
                  style: CairnTypography.bodyLarge(
                    color: CairnColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message.timeLabel,
                    style: CairnTypography.label(
                      color: CairnColors.textSecondary,
                    ).copyWith(fontSize: 11),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    message.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                    size: 15,
                    color: CairnColors.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IncomingBubble extends StatelessWidget {
  const _IncomingBubble({
    required this.message,
    required this.avatarColor,
  });

  final ChatMessage message;
  final Color avatarColor;

  @override
  Widget build(BuildContext context) {
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.74;

    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.isAi)
            const CairnIconBox(
              size: 30,
              backgroundColor: CairnColors.emeraldIconBg,
              child: CairnSparkleIcon(size: 16),
            )
          else
            CairnAvatar(
              letter: message.sender.isNotEmpty ? message.sender[0] : 'T',
              color: avatarColor,
              size: 30,
            ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxBubbleWidth),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 9),
              decoration: BoxDecoration(
                color: message.isAi
                    ? CairnColors.emeraldTintBg
                    : CairnColors.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(4),
                ),
                border: Border.all(
                  color: message.isAi
                      ? CairnColors.emeraldTintBorder
                      : CairnColors.border,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      if (message.isAi) ...[
                        const CairnSparkleIcon(size: 14),
                        const SizedBox(width: 5),
                      ],
                      Flexible(
                        child: Text(
                          message.sender,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: CairnTypography.subtitle(
                            color: CairnColors.primary,
                          ).copyWith(fontSize: 13.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    message.text,
                    style: CairnTypography.bodyLarge(),
                  ),
                  const SizedBox(height: 5),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      message.timeLabel,
                      style: CairnTypography.label(
                        color: CairnColors.textMuted,
                      ).copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

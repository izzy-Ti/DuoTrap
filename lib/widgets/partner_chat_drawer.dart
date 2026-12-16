import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/theme/duotrap_theme.dart';

/// Docked 1-on-1 Private Partner Chat Drawer with 4 one-tap quick-reply pills.
/// Automatically locks shut when [chatLocked] is true (Round 5).
class PartnerChatDrawer extends StatefulWidget {
  const PartnerChatDrawer({
    super.key,
    required this.myPlayerId,
    required this.partnerName,
    required this.messages,
    required this.chatLocked,
    required this.onSendMessage,
  });

  final String myPlayerId;
  final String partnerName;
  final List<PartnerMessage> messages;
  final bool chatLocked;
  final ValueChanged<String> onSendMessage;

  @override
  State<PartnerChatDrawer> createState() => _PartnerChatDrawerState();
}

class _PartnerChatDrawerState extends State<PartnerChatDrawer> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _expanded = false;
  int _lastSeenCount = 0;

  @override
  void didUpdateWidget(covariant PartnerChatDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length > oldWidget.messages.length) {
      if (_expanded) {
        _lastSeenCount = widget.messages.length;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
            );
          }
        });
      }
    }
    if (widget.chatLocked && _expanded) {
      _expanded = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendCurrent() {
    if (widget.chatLocked) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSendMessage(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final unread = _expanded
        ? 0
        : (widget.messages.length - _lastSeenCount).clamp(0, 99);

    return Container(
      decoration: BoxDecoration(
        color: DuoTrapColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border.all(color: DuoTrapColors.grenadinePink, width: 1.5),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: widget.chatLocked
                  ? null
                  : () {
                      setState(() {
                        _expanded = !_expanded;
                        if (_expanded) {
                          _lastSeenCount = widget.messages.length;
                        }
                      });
                    },
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.chatLocked
                          ? Icons.lock_outline_rounded
                          : Icons.chat_bubble_outline_rounded,
                      size: 18,
                      color: DuoTrapColors.grenadinePink,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.chatLocked
                            ? 'Partner Chat Locked (Final Round)'
                            : 'Private Chat with ${widget.partnerName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DuoTrapColors.grenadinePink,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (unread > 0 && !widget.chatLocked)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: DuoTrapColors.grenadinePink,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: DuoTrapColors.deepIndigo,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (!widget.chatLocked)
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_up_rounded,
                        color: DuoTrapColors.grenadinePink,
                      ),
                  ],
                ),
              ),
            ),
            if (!widget.chatLocked && _expanded) ...[
              Divider(height: 1, color: DuoTrapColors.borderSubtle),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: widget.messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            'Message ${widget.partnerName} silently. Only you two can see this.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: DuoTrapColors.mutedText,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        itemCount: widget.messages.length,
                        itemBuilder: (context, index) {
                          final msg = widget.messages[index];
                          final isMe = msg.senderId == widget.myPlayerId;
                          return Align(
                            alignment: isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isMe
                                    ? DuoTrapColors.grenadinePink
                                    : DuoTrapColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: DuoTrapColors.borderSubtle,
                                ),
                              ),
                              child: Text(
                                msg.text,
                                style: TextStyle(
                                  color: isMe
                                      ? DuoTrapColors.deepIndigo
                                      : DuoTrapColors.grenadinePink,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: GameConstants.quickReplies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final pill = GameConstants.quickReplies[index];
                    return ActionChip(
                      label: Text(pill),
                      backgroundColor: DuoTrapColors.surfaceElevated,
                      side: BorderSide(color: DuoTrapColors.borderStrong),
                      labelStyle: const TextStyle(
                        color: DuoTrapColors.grenadinePink,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      onPressed: () => widget.onSendMessage(pill),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('partner_chat_input'),
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendCurrent(),
                        style: const TextStyle(
                          color: DuoTrapColors.grenadinePink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Whisper to partner...',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      key: const Key('partner_chat_send_button'),
                      style: IconButton.styleFrom(
                        backgroundColor: DuoTrapColors.grenadinePink,
                        foregroundColor: DuoTrapColors.deepIndigo,
                      ),
                      icon: const Icon(Icons.send_rounded, size: 18),
                      onPressed: _sendCurrent,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

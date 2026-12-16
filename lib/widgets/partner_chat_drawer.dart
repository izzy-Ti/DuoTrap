import 'package:flutter/material.dart';

import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/theme/duotrap_theme.dart';

/// Simple, high-contrast 1-on-1 Partner Chat Drawer docked at the bottom.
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
    if (widget.messages.length > oldWidget.messages.length && _expanded) {
      _lastSeenCount = widget.messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
          );
        }
      });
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
      decoration: const BoxDecoration(
        color: DuoTrapColors.black,
        border: Border(top: BorderSide(color: DuoTrapColors.amber, width: 2.5)),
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
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.chatLocked
                          ? Icons.lock_rounded
                          : Icons.chat_bubble_rounded,
                      size: 18,
                      color: DuoTrapColors.amber,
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
                          color: DuoTrapColors.amber,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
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
                          color: DuoTrapColors.amber,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: DuoTrapColors.black,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    if (!widget.chatLocked)
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_up_rounded,
                        color: DuoTrapColors.amber,
                        size: 24,
                      ),
                  ],
                ),
              ),
            ),
            if (!widget.chatLocked && _expanded) ...[
              const Divider(height: 1, color: DuoTrapColors.amber),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 150),
                child: widget.messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            'Private chat with ${widget.partnerName}.',
                            style: TextStyle(
                              color: DuoTrapColors.amberMuted,
                              fontWeight: FontWeight.w700,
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
                                    ? DuoTrapColors.amber
                                    : DuoTrapColors.black,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: DuoTrapColors.amber,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                msg.text,
                                style: TextStyle(
                                  color: isMe
                                      ? DuoTrapColors.black
                                      : DuoTrapColors.amber,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: GameConstants.quickReplies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final pill = GameConstants.quickReplies[index];
                    return ActionChip(
                      label: Text(pill),
                      backgroundColor: DuoTrapColors.black,
                      side: const BorderSide(
                        color: DuoTrapColors.amber,
                        width: 1.6,
                      ),
                      labelStyle: const TextStyle(
                        color: DuoTrapColors.amber,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                      onPressed: () => widget.onSendMessage(pill),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('partner_chat_input'),
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendCurrent(),
                        style: const TextStyle(
                          color: DuoTrapColors.amber,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Whisper...',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      key: const Key('partner_chat_send_button'),
                      style: IconButton.styleFrom(
                        backgroundColor: DuoTrapColors.amber,
                        foregroundColor: DuoTrapColors.black,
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

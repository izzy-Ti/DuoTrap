import 'package:flutter/material.dart';

import 'package:duotrap/l10n/app_strings.dart';
import 'package:duotrap/models/game_models.dart';
import 'package:duotrap/theme/duotrap_theme.dart';

/// Airy white 1-on-1 Partner Chat drawer with live latest-message preview on
/// the collapsed bar and one-tap quick replies.
class PartnerChatDrawer extends StatefulWidget {
  const PartnerChatDrawer({
    super.key,
    required this.myPlayerId,
    required this.partnerName,
    required this.messages,
    required this.chatLocked,
    required this.strings,
    required this.onSendMessage,
  });

  final String myPlayerId;
  final String partnerName;
  final List<PartnerMessage> messages;
  final bool chatLocked;
  final AppStrings strings;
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
    final s = widget.strings;
    final unread = _expanded
        ? 0
        : (widget.messages.length - _lastSeenCount).clamp(0, 99);
    final latest = widget.messages.isNotEmpty ? widget.messages.last : null;

    final headerText = widget.chatLocked
        ? s.chatLockedTitle
        : (unread > 0 && latest != null
              ? '${latest.senderName}: ${latest.text}'
              : s.chatWithTitle(widget.partnerName));

    return Container(
      decoration: const BoxDecoration(
        color: DuoTrapColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: DuoTrapColors.shadow,
            blurRadius: 18,
            offset: Offset(0, -5),
          ),
        ],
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
                top: Radius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: widget.chatLocked
                            ? DuoTrapColors.coralSoft
                            : DuoTrapColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.chatLocked
                            ? Icons.lock_rounded
                            : Icons.chat_bubble_rounded,
                        size: 16,
                        color: widget.chatLocked
                            ? DuoTrapColors.coral
                            : DuoTrapColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        headerText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: DuoTrapColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (unread > 0 && !widget.chatLocked)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: DuoTrapColors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: DuoTrapColors.card,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    if (!widget.chatLocked)
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_up_rounded,
                        color: DuoTrapColors.muted,
                      ),
                  ],
                ),
              ),
            ),
            if (!widget.chatLocked && _expanded) ...[
              const Divider(height: 1),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 150),
                child: widget.messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            s.chatEmptyHint(widget.partnerName),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: DuoTrapColors.muted,
                              fontWeight: FontWeight.w500,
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
                                horizontal: 13,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: isMe
                                    ? DuoTrapColors.primary
                                    : DuoTrapColors.inputFill,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                msg.text,
                                style: TextStyle(
                                  color: isMe
                                      ? DuoTrapColors.card
                                      : DuoTrapColors.ink,
                                  fontWeight: FontWeight.w600,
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
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  itemCount: s.quickReplies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final pill = s.quickReplies[index];
                    return ActionChip(
                      label: Text(pill),
                      backgroundColor: DuoTrapColors.primarySoft,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      labelStyle: const TextStyle(
                        color: DuoTrapColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      onPressed: () => widget.onSendMessage(pill),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('partner_chat_input'),
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendCurrent(),
                        style: const TextStyle(
                          color: DuoTrapColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: s.chatInputHint,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      key: const Key('partner_chat_send_button'),
                      style: IconButton.styleFrom(
                        backgroundColor: DuoTrapColors.primary,
                        foregroundColor: DuoTrapColors.card,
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

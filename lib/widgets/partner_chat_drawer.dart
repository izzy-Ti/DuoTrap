import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../models/game_models.dart';
import '../theme/duotrap_theme.dart';

/// Docked 1-on-1 team chat sheet with crisp hairline framing and quick replies.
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
  int _seenCount = 0;

  @override
  void didUpdateWidget(covariant PartnerChatDrawer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_expanded) {
      _seenCount = widget.messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    }
    if (widget.chatLocked && _expanded) {
      setState(() => _expanded = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? override]) {
    final text = (override ?? _controller.text).trim();
    if (text.isEmpty || widget.chatLocked) return;
    HapticFeedback.selectionClick();
    widget.onSendMessage(text);
    if (override == null) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final unread = (_expanded || widget.chatLocked)
        ? 0
        : (widget.messages.length - _seenCount).clamp(0, 99);
    final latest = widget.messages.isNotEmpty ? widget.messages.last : null;

    return Container(
      decoration: const BoxDecoration(
        color: DuoTrapColors.card,
        border: Border(
          top: BorderSide(color: DuoTrapColors.ink, width: 1.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header bar
            InkWell(
              onTap: widget.chatLocked
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _expanded = !_expanded;
                        if (_expanded) _seenCount = widget.messages.length;
                      });
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      widget.chatLocked
                          ? Icons.lock_outline_rounded
                          : Icons.chat_bubble_outline_rounded,
                      size: 18,
                      color: widget.chatLocked
                          ? DuoTrapColors.primary
                          : DuoTrapColors.ink,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: widget.chatLocked
                          ? Text(
                              s.chatLockedTitle,
                              style: const TextStyle(
                                color: DuoTrapColors.primary,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : (latest != null && !_expanded)
                              ? Text(
                                  '${latest.senderName}: ${latest.text}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: DuoTrapColors.ink,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : Text(
                                  s.chatWithTitle(widget.partnerName),
                                  style: const TextStyle(
                                    color: DuoTrapColors.ink,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                    ),
                    if (unread > 0) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: DuoTrapColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$unread',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (!widget.chatLocked)
                      Icon(
                        _expanded
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_up_rounded,
                        color: DuoTrapColors.muted,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),

            // Expanded sheet
            if (_expanded && !widget.chatLocked) ...[
              const Divider(),
              SizedBox(
                height: 145,
                child: widget.messages.isEmpty
                    ? Center(
                        child: Text(
                          s.chatEmptyHint(widget.partnerName),
                          style: const TextStyle(
                            color: DuoTrapColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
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
                                  horizontal: 11, vertical: 7),
                              constraints: const BoxConstraints(maxWidth: 260),
                              decoration: BoxDecoration(
                                color: isMe
                                    ? DuoTrapColors.ink
                                    : DuoTrapColors.inputFill,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                msg.text,
                                style: TextStyle(
                                  color: isMe ? Colors.white : DuoTrapColors.ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Quick-reply pills
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: s.quickReplies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 6),
                  itemBuilder: (context, index) {
                    final pill = s.quickReplies[index];
                    return GestureDetector(
                      onTap: () => _send(pill),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        decoration: BoxDecoration(
                          color: DuoTrapColors.canvas,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: DuoTrapColors.border,
                            width: 1.25,
                          ),
                        ),
                        child: Text(
                          pill,
                          style: const TextStyle(
                            color: DuoTrapColors.ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),

              // Input bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('partner_chat_input'),
                        controller: _controller,
                        style: const TextStyle(
                          color: DuoTrapColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: s.chatInputHint,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      key: const Key('partner_chat_send_button'),
                      borderRadius: BorderRadius.circular(9),
                      onTap: () => _send(),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: DuoTrapColors.ink,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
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

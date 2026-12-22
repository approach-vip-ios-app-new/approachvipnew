import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:approachable/core/di/injection_container.dart';
import 'package:approachable/core/network/realtime_events_service.dart';
import 'package:approachable/core/routing/app_routes.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
import 'package:approachable/features/chat/domain/entities/chat_thread.dart';
import 'package:approachable/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:approachable/features/chat/presentation/bloc/chat_event.dart';
import 'package:approachable/features/chat/presentation/bloc/chat_state.dart';
import 'package:approachable/shared/widgets/app_avatar.dart';
import 'package:approachable/shared/widgets/app_button.dart';
import 'package:approachable/shared/widgets/app_icon_button.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class ChatDetailPage extends StatefulWidget {
  const ChatDetailPage({
    super.key,
    required this.chatId,
  });

  final String chatId;

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  StreamSubscription<Map<String, dynamic>>? _wsSub;

  static const _gradients = [
    AppColors.avatarG1,
    AppColors.avatarG2,
    AppColors.avatarG3,
    AppColors.avatarG4,
    AppColors.avatarG5,
    AppColors.avatarG6,
  ];

  LinearGradient _gradientFor(int index) =>
      _gradients[index.abs() % _gradients.length];

  @override
  void initState() {
    super.initState();
    if (sl.isRegistered<RealtimeEventsService>()) {
      _wsSub = sl<RealtimeEventsService>().events.listen(_handleRealtimeEvent);
    }
  }

  void _handleRealtimeEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    final type = event['type']?.toString();
    if (type == 'message.new') {
      final msg = event['message'];
      if (msg is Map<String, dynamic> &&
          msg['connectionId']?.toString() == widget.chatId) {
        context.read<ChatBloc>().add(
              ChatIncomingMessageReceived(
                connectionId: widget.chatId,
                id: (msg['id'] ?? '').toString(),
                body: (msg['body'] ?? '').toString(),
                fromMe: msg['fromMe'] == true,
                createdAt: (msg['createdAt'] ?? '').toString(),
              ),
            );
        _scrollToBottom();
      }
    } else if (type == 'message.read' ||
        type == 'connection.ended' ||
        type == 'app.resumed') {
      context.read<ChatBloc>().add(ChatThreadRequested(widget.chatId));
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    context.read<ChatBloc>().add(
          ChatMessageSent(chatId: widget.chatId, body: text),
        );
    _messageController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 480,
          child: BlocBuilder<ChatBloc, ChatState>(
            builder: (context, state) {
              if (state is ChatLoading || state is ChatInitial) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              }
              if (state is ChatError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.message,
                          style: AppTypography.body(color: AppColors.mute),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Retry',
                          expand: false,
                          onPressed: () => context
                              .read<ChatBloc>()
                              .add(ChatThreadRequested(widget.chatId)),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (state is! ChatThreadLoaded) {
                return const SizedBox.shrink();
              }

              final thread = state.thread;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                    child: Row(
                      children: [
                        AppIconButton(
                          icon: CupertinoIcons.back,
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.chats);
                            }
                          },
                        ),
                        const SizedBox(width: 10),
                        if (thread.kind == ChatKind.direct)
                          AppAvatar(
                            initials: thread.initials,
                            size: 40,
                            borderWidth: 2,
                            gradient: _gradientFor(thread.gradientIndex),
                          )
                        else
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: AppColors.green,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              thread.kind == ChatKind.community
                                  ? CupertinoIcons.person_2_fill
                                  : CupertinoIcons.chat_bubble_2_fill,
                              color: AppColors.white,
                              size: 18,
                            ),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                thread.title,
                                style: AppTypography.sectionTitle(
                                  color: AppColors.ink,
                                ).copyWith(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                switch (thread.kind) {
                                  ChatKind.direct => 'Connected',
                                  ChatKind.community => 'Community chat',
                                  ChatKind.support => 'Approach Support',
                                },
                                style: AppTypography.body(color: AppColors.mute)
                                    .copyWith(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        AppIconButton(
                          icon: CupertinoIcons.ellipsis,
                          onPressed: () => context.push(
                            AppRoutes.safetyReport,
                            extra: {
                              'memberId': thread.otherMemberId,
                              'memberName': thread.title,
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  Expanded(
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      itemCount: thread.messages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final msg = thread.messages[index];
                        return _MessageBubble(
                          message: msg,
                          showSenderName:
                              thread.kind == ChatKind.community && !msg.isMine,
                        );
                      },
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.line),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendMessage(),
                            style: AppTypography.body(color: AppColors.ink),
                            decoration: InputDecoration(
                              hintText: 'Message',
                              hintStyle:
                                  AppTypography.body(color: AppColors.mute),
                              filled: true,
                              fillColor: AppColors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide:
                                    const BorderSide(color: AppColors.line),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide:
                                    const BorderSide(color: AppColors.line),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide:
                                    const BorderSide(color: AppColors.ink),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 42,
                          height: 42,
                          child: Material(
                            color: AppColors.ink,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: _sendMessage,
                              customBorder: const CircleBorder(),
                              child: const Icon(
                                CupertinoIcons.arrow_up,
                                color: AppColors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.showSenderName,
  });

  final ChatMessage message;
  final bool showSenderName;

  String _formatTimestamp(String raw) {
    final trimmed = raw.trim();
    final dt = (trimmed.isEmpty || trimmed == 'Just now')
        ? DateTime.now()
        : DateTime.tryParse(trimmed)?.toLocal();
    if (dt == null) return trimmed;
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hh = h12.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hh:$mm $suffix';
  }

  @override
  Widget build(BuildContext context) {
    final alignment =
        message.isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bg = message.isMine ? AppColors.ink : AppColors.white;
    final fg = message.isMine ? AppColors.white : AppColors.ink;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        if (showSenderName) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              message.senderName,
              style: AppTypography.body(color: AppColors.mute)
                  .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.72,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              border: message.isMine
                  ? null
                  : Border.all(color: AppColors.line),
            ),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 8,
              runSpacing: 2,
              children: [
                Text(
                  message.body,
                  style: AppTypography.body(color: fg).copyWith(fontSize: 14),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 1),
                  child: Text(
                    _formatTimestamp(message.timestampLabel),
                    style: AppTypography.body(
                      color: message.isMine
                          ? AppColors.white.withValues(alpha: 0.65)
                          : AppColors.mute,
                    ).copyWith(fontSize: 10.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

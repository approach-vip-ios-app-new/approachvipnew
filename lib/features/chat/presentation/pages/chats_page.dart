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
import 'package:approachable/shared/widgets/responsive_container.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key});

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  final _searchController = TextEditingController();
  bool _communityExpanded = true;
  StreamSubscription<Map<String, dynamic>>? _wsSub;

  @override
  void initState() {
    super.initState();
    if (sl.isRegistered<RealtimeEventsService>()) {
      _wsSub = sl<RealtimeEventsService>().events.listen((event) {
        if (!mounted) return;
        final type = event['type']?.toString();
        if (type == 'message.new' ||
            type == 'wave.accepted' ||
            type == 'connection.ended' ||
            type == 'app.resumed') {
          context.read<ChatBloc>().add(const ChatsRequested());
        }
      });
    }
  }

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
  void dispose() {
    _wsSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openChat(BuildContext context, String chatId) async {
    await context.push('/chat/$chatId');
    if (context.mounted) {
      context.read<ChatBloc>().add(const ChatsRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 480,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Chats',
                      style: AppTypography.pageTitle(fontSize: 32),
                    ),
                    IconButton(
                      onPressed: () => context.push(AppRoutes.incomingWaves),
                      icon: const Icon(
                        CupertinoIcons.heart,
                        color: AppColors.ink,
                        size: 24,
                      ),
                      tooltip: 'Approach requests',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: (value) =>
                      context.read<ChatBloc>().add(ChatSearchChanged(value)),
                  style: AppTypography.body(color: AppColors.ink),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: AppTypography.body(color: AppColors.mute),
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.line),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.line),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.ink),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: BlocBuilder<ChatBloc, ChatState>(
                    builder: (context, state) {
                      if (state is ChatLoading || state is ChatInitial) {
                        return const Center(
                          child: CircularProgressIndicator.adaptive(),
                        );
                      }
                      if (state is ChatError) {
                        return Center(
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
                                    .add(const ChatsRequested()),
                              ),
                            ],
                          ),
                        );
                      }
                      if (state is! ChatsLoaded) {
                        return const SizedBox.shrink();
                      }

                      final communityThreads = state.communityAndSupport;
                      final directThreads = state.directThreads;

                      return ListView(
                        padding: const EdgeInsets.only(bottom: 24),
                        children: [
                          if (communityThreads.isNotEmpty) ...[
                            InkWell(
                              onTap: () => setState(
                                () => _communityExpanded = !_communityExpanded,
                              ),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'COMMUNITY & SUPPORT',
                                      style: AppTypography.body(
                                        color: AppColors.mute,
                                      ).copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    Icon(
                                      _communityExpanded
                                          ? CupertinoIcons.chevron_up
                                          : CupertinoIcons.chevron_down,
                                      size: 14,
                                      color: AppColors.mute,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_communityExpanded) ...[
                              const SizedBox(height: 8),
                              for (var i = 0; i < communityThreads.length; i++) ...[
                                _ChatThreadTile(
                                  thread: communityThreads[i],
                                  gradient: _gradientFor(
                                    communityThreads[i].gradientIndex,
                                  ),
                                  onTap: () => _openChat(
                                    context,
                                    communityThreads[i].id,
                                  ),
                                ),
                                if (i < communityThreads.length - 1)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.line,
                                  ),
                              ],
                            ],
                            const SizedBox(height: 16),
                          ],
                          if (directThreads.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 32),
                              child: Center(
                                child: Text(
                                  'Your accepted connections will appear here.',
                                  style:
                                      AppTypography.body(color: AppColors.mute),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                          else
                            for (var i = 0; i < directThreads.length; i++) ...[
                              _ChatThreadTile(
                                thread: directThreads[i],
                                gradient: _gradientFor(
                                  directThreads[i].gradientIndex,
                                ),
                                onTap: () => _openChat(
                                  context,
                                  directThreads[i].id,
                                ),
                              ),
                              if (i < directThreads.length - 1)
                                const Divider(
                                  height: 1,
                                  color: AppColors.line,
                                ),
                            ],
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatThreadTile extends StatelessWidget {
  const _ChatThreadTile({
    required this.thread,
    required this.gradient,
    required this.onTap,
  });

  final ChatThread thread;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleText = thread.kind == ChatKind.direct &&
            thread.messages.isNotEmpty
        ? thread.messages.last.body
        : thread.subtitle;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            if (thread.kind == ChatKind.direct)
              AppAvatar(
                initials: thread.initials,
                size: 48,
                borderWidth: 2,
                gradient: gradient,
              )
            else
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  thread.kind == ChatKind.community
                      ? CupertinoIcons.person_2
                      : CupertinoIcons.checkmark_shield,
                  color: AppColors.white,
                  size: 22,
                ),
              ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thread.title,
                    style: AppTypography.sectionTitle(
                      color: AppColors.ink,
                    ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitleText,
                    style: AppTypography.body(color: AppColors.mute)
                        .copyWith(fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

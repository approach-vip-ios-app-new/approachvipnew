import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:approachable/core/routing/app_routes.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
import 'package:approachable/shared/widgets/app_avatar.dart';
import 'package:approachable/shared/widgets/app_button.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class ConnectionStatusPage extends StatelessWidget {
  const ConnectionStatusPage({
    super.key,
    required this.isSent,
    this.memberName,
    this.chatId,
    this.initials,
    this.gradientIndex = 0,
  });

  final bool isSent;
  final String? memberName;
  final String? chatId;
  final String? initials;
  final int gradientIndex;

  static const _gradients = [
    AppColors.avatarG1,
    AppColors.avatarG2,
    AppColors.avatarG3,
    AppColors.avatarG4,
    AppColors.avatarG5,
    AppColors.avatarG6,
  ];

  String _resolvedInitials() {
    if (initials != null && initials!.trim().isNotEmpty) {
      return initials!.trim();
    }
    final name = memberName?.trim() ?? '';
    if (name.isEmpty) return 'AP';
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = _gradients[gradientIndex.abs() % _gradients.length];
    final title = isSent ? 'Request sent' : 'Connected';
    final subtitle = isSent
        ? 'Your request is waiting for a response.'
        : 'You and ${memberName ?? 'your new connection'} can now chat.';

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 480,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppAvatar(
                    initials: _resolvedInitials(),
                    size: 84,
                    borderWidth: 3,
                    gradient: gradient,
                  ),
                  const SizedBox(height: 22),
                  Text(
                    title,
                    style: AppTypography.pageTitle(fontSize: 32),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: AppTypography.body(color: AppColors.mute),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  if (!isSent) ...[
                    AppButton(
                      label: 'Send a Message',
                      onPressed: () {
                        final id = chatId?.trim() ?? '';
                        if (id.isNotEmpty) {
                          context.go('/chat/$id');
                        } else {
                          context.go(AppRoutes.chats);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  AppButton(
                    label: 'Keep exploring',
                    variant: isSent
                        ? AppButtonVariant.dark
                        : AppButtonVariant.ghost,
                    onPressed: () => context.go(AppRoutes.nearby),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

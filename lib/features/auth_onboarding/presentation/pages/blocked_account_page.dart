import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:approachable/core/routing/app_routes.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
import 'package:approachable/shared/widgets/app_button.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class BlockedAccountPage extends StatelessWidget {
  const BlockedAccountPage({
    super.key,
    this.message,
  });

  final String? message;

  @override
  Widget build(BuildContext context) {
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
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.ink.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      CupertinoIcons.exclamationmark_shield,
                      size: 34,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Account unavailable',
                    style: AppTypography.pageTitle(fontSize: 30),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    message ??
                        'Your account has been suspended or banned. Contact support if you think this is a mistake.',
                    style: AppTypography.body(color: AppColors.mute),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  AppButton(
                    label: 'Back to Welcome',
                    onPressed: () => context.go(AppRoutes.welcome),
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

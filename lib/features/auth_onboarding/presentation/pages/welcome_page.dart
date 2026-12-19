import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';

/// Welcome screen matching the updated Approachable design.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
        body: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.45),
              radius: 1.15,
              colors: [
                Color(0xFF33261B),
                Color(0xFF19130E),
                AppColors.darkBackground,
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: ResponsiveContainer(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Approachable',
                        maxLines: 1,
                        softWrap: false,
                        style: AppTypography.wordmark(
                          fontSize: 52,
                          color: AppColors.cream,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: 144,
                      height: 144,
                      child: ClipOval(
                        child: Image.asset(
                          'assets/welcome_screens/Friends smiling together at a café.jpg',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 290),
                      child: Text(
                        "A community for people who'd rather meet in person.",
                        textAlign: TextAlign.center,
                        style: AppTypography.body(
                          color: AppColors.cream.withValues(alpha: 0.85),
                        ).copyWith(fontSize: 16, height: 1.45),
                      ),
                    ),
                    const SizedBox(height: 36),
                    SizedBox(
                      height: 52,
                      width: double.infinity,
                      child: Material(
                        color: AppColors.cream,
                        shape: const StadiumBorder(),
                        child: InkWell(
                          onTap: () => context.push(AppRoutes.signIn),
                          customBorder: const StadiumBorder(),
                          child: Center(
                            child: Text(
                              'Sign In',
                              style: AppTypography.button(color: AppColors.ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 52,
                      width: double.infinity,
                      child: Material(
                        color: Colors.transparent,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: AppColors.cream.withValues(alpha: 0.35),
                            width: 1.2,
                          ),
                        ),
                        child: InkWell(
                          onTap: () => context.push(AppRoutes.signUp),
                          customBorder: const StadiumBorder(),
                          child: Center(
                            child: Text(
                              'Create an account',
                              style: AppTypography.button(color: AppColors.cream),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

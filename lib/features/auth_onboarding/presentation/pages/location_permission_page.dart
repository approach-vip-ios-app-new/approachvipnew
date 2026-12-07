import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/auth_onboarding_bloc.dart';
import '../bloc/auth_onboarding_event.dart';
import '../bloc/auth_onboarding_state.dart';

/// Location permission prompt screen with privacy explanation (M1, M4).
class LocationPermissionPage extends StatelessWidget {
  const LocationPermissionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthOnboardingBloc, AuthOnboardingState>(
      listener: (context, state) {
        if (state is LocationPermissionGrantedState) {
          context.go(AppRoutes.nearby);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthOnboardingLoading;

        return Scaffold(
          backgroundColor: AppColors.cream,
          body: SafeArea(
            child: Center(
              child: ResponsiveContainer(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                  const Icon(
                    CupertinoIcons.location_solid,
                    size: 72,
                    color: AppColors.green,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    "See who's around",
                    textAlign: TextAlign.center,
                    style: AppTypography.pageTitle(
                      fontSize: 36,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Only your approximate area is shared. You can hide anytime with Ghost Mode.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(color: AppColors.mute),
                  ),
                  const SizedBox(height: 32),
                  AppButton(
                    label: isLoading ? 'Allowing…' : 'Allow Location',
                    onPressed: isLoading
                        ? null
                        : () => context
                            .read<AuthOnboardingBloc>()
                            .add(const LocationPermissionRequested()),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.activities),
                    child: Text(
                      'Not now',
                      style: AppTypography.body(color: AppColors.ink)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
        );
      },
    );
  }
}

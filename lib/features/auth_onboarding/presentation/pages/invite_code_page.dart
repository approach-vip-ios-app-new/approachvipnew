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

/// Invite code entry screen (M2).
class InviteCodePage extends StatefulWidget {
  const InviteCodePage({super.key});

  @override
  State<InviteCodePage> createState() => _InviteCodePageState();
}

class _InviteCodePageState extends State<InviteCodePage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthOnboardingBloc, AuthOnboardingState>(
      listener: (context, state) {
        if (state is InviteRedeemedState) {
          final alreadySignedIn = !context.canPop() ||
              state.user.inviteCodes.isNotEmpty ||
              state.user.referralCode != null;
          if (alreadySignedIn) {
            context.push(AppRoutes.profileSetup);
          } else {
            context.push(AppRoutes.signUp);
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthOnboardingLoading;
        final error = state is AuthOnboardingError ? state.message : null;

        return Scaffold(
          backgroundColor: AppColors.cream,
          body: SafeArea(
            child: ResponsiveContainer(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  AppIconButton(
                    icon: CupertinoIcons.back,
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.signIn);
                      }
                    },
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Invite only.',
                    style: AppTypography.pageTitle(
                      fontSize: 40,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Enter your member invitation. You'll confirm your email before joining.",
                    style: AppTypography.body(color: AppColors.mute),
                  ),
                  const SizedBox(height: 28),
                  AppTextField(
                    controller: _controller,
                    hintText: 'APPR-7K2Q-M4XT',
                    textCapitalization: TextCapitalization.characters,
                    style: AppTypography.inviteCode(color: AppColors.ink),
                    onChanged: (value) {
                      final raw = value
                          .toUpperCase()
                          .replaceAll(RegExp(r'[^A-Z0-9]'), '');
                      final buf = StringBuffer();
                      for (var i = 0; i < raw.length && i < 12; i++) {
                        if (i == 4 || i == 8) buf.write('-');
                        buf.write(raw[i]);
                      }
                      final formatted = buf.toString();
                      if (formatted != value) {
                        _controller.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(
                            offset: formatted.length,
                          ),
                        );
                      }
                    },
                    onSubmitted: (_) => _submit(context),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      error,
                      style: AppTypography.body(
                        color: Theme.of(context).colorScheme.error,
                      ).copyWith(fontSize: 14),
                    ),
                  ],
                  const SizedBox(height: 24),
                  AppButton(
                    label: isLoading ? 'Checking…' : 'Continue',
                    onPressed: isLoading ? null : () => _submit(context),
                  ),
                ],
              ),
            ),
            ),
          ),
        );
      },
    );
  }

  void _submit(BuildContext context) {
    context
        .read<AuthOnboardingBloc>()
        .add(InviteCodeRedeemed(_controller.text));
  }
}

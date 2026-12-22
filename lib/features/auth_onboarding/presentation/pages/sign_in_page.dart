import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/auth_onboarding_bloc.dart';
import '../bloc/auth_onboarding_event.dart';
import '../bloc/auth_onboarding_state.dart';

enum _AuthMethod { password, code }

/// Sign In & Create Account screen supporting password or 8-digit email OTP code.
class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    this.isSignUp = false,
  });

  final bool isSignUp;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _inviteController = TextEditingController();

  late _AuthMethod _method =
      widget.isSignUp ? _AuthMethod.code : _AuthMethod.password;
  bool _googleLoading = false;

  @override
  void initState() {
    super.initState();
    final bloc = context.read<AuthOnboardingBloc>();
    if (bloc.state is AuthOnboardingError) {
      bloc.add(const AuthOnboardingErrorCleared());
    }
  }
  bool _codeSent = false;
  String _otpCode = '';
  int _cooldown = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _inviteController.dispose();
    super.dispose();
  }

  void _startCooldown([int seconds = 60]) {
    _timer?.cancel();
    setState(() => _cooldown = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldown <= 1) {
        timer.cancel();
        setState(() => _cooldown = 0);
      } else {
        setState(() => _cooldown--);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthOnboardingBloc, AuthOnboardingState>(
      listener: (context, state) {
        if (state is! AuthOnboardingLoading && _googleLoading) {
          setState(() => _googleLoading = false);
        }
        if (state is EmailCodeSentState) {
          setState(() => _codeSent = true);
          _startCooldown(state.cooldownSeconds);
        } else if (state is AuthAccountBlockedState) {
          context.go(AppRoutes.accountBlocked, extra: state.message);
        } else if (state is AuthOnboardingError &&
            state.retryAfterSeconds != null) {
          _startCooldown(state.retryAfterSeconds!);
        } else if (state is AuthAuthenticatedState) {
          if (widget.isSignUp || !state.user.onboarded) {
            context.push(AppRoutes.profileSetup);
          } else {
            context.go(AppRoutes.nearby);
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthOnboardingLoading;
        final error = state is AuthOnboardingError ? state.message : null;

        final title = _codeSent
            ? 'Check your email'
            : widget.isSignUp
                ? 'Create account'
                : 'Welcome back';

        return Scaffold(
          backgroundColor: AppColors.cream,
          body: SafeArea(
            child: ResponsiveContainer(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppIconButton(
                        icon: CupertinoIcons.back,
                        onPressed: () {
                          final bloc = context.read<AuthOnboardingBloc>();
                          if (bloc.state is AuthOnboardingError) {
                            bloc.add(const AuthOnboardingErrorCleared());
                          }
                          context.pop();
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: AppTypography.pageTitle(
                                fontSize: 38,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (_codeSent) ...[
                              Text(
                                'Enter the 8-digit code sent to\n${_emailController.text.trim()}',
                                textAlign: TextAlign.center,
                                style: AppTypography.body(color: AppColors.mute),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Check your spam folder if you don't see it.",
                                textAlign: TextAlign.center,
                                style: AppTypography.body(color: AppColors.mute)
                                    .copyWith(fontSize: 13.5),
                              ),
                  const SizedBox(height: 24),
                  _OtpBoxRow(
                    enabled: !isLoading,
                    onChanged: (value) => setState(() => _otpCode = value),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    if (error.toLowerCase().contains('verify'))
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.green.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'Verification link sent to ${_emailController.text.trim()}. Tap the link in your inbox, then tap ${widget.isSignUp ? 'Create account' : 'Sign In'} to continue.',
                          style: AppTypography.body(color: AppColors.green)
                              .copyWith(fontSize: 13.5, fontWeight: FontWeight.w500),
                        ),
                      )
                    else
                      _ErrorText(error),
                  ],
                  const SizedBox(height: 24),
                  _PillSubmitButton(
                    label: isLoading ? 'Verifying…' : 'Verify code',
                    enabled: !isLoading && _otpCode.length == 8,
                    onPressed: () => context.read<AuthOnboardingBloc>().add(
                          EmailCodeVerified(
                            email: _emailController.text,
                            code: _otpCode,
                          ),
                        ),
                  ),
                  const SizedBox(height: 12),
                  _OutlinedPillButton(
                    label:
                        _cooldown > 0 ? 'Resend in ${_cooldown}s' : 'Resend code',
                    enabled: !isLoading && _cooldown == 0,
                    onPressed: () => _requestCode(context),
                  ),
                  const SizedBox(height: 20),
                  _OutlinedPillButton(
                    label: 'Change email',
                    enabled: !isLoading,
                    onPressed: () {
                      _timer?.cancel();
                      setState(() {
                        _codeSent = false;
                        _otpCode = '';
                        _cooldown = 0;
                      });
                      context
                          .read<AuthOnboardingBloc>()
                          .add(const AuthOnboardingErrorCleared());
                    },
                  ),
                ] else ...[
                  _MethodToggle(
                    selected: _method,
                    firstLabel: 'Password',
                    onChanged: (next) => setState(() => _method = next),
                  ),
                  const SizedBox(height: 20),
                  const _FieldLabel('Email'),
                  AppTextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  if (_method == _AuthMethod.password) ...[
                    const SizedBox(height: 14),
                    const _FieldLabel('Password'),
                    AppTextField(
                      controller: _passwordController,
                      obscureText: true,
                    ),
                  ],
                  if (widget.isSignUp) ...[
                    const SizedBox(height: 14),
                    const _FieldLabel('Referral code (optional)'),
                    AppTextField(
                      controller: _inviteController,
                      textCapitalization: TextCapitalization.characters,
                    ),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    if (error.toLowerCase().contains('verify'))
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.green.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'Verification link sent to ${_emailController.text.trim()}. Tap the link in your inbox, then tap ${widget.isSignUp ? 'Create account' : 'Sign In'} to continue.',
                          style: AppTypography.body(color: AppColors.green)
                              .copyWith(fontSize: 13.5, fontWeight: FontWeight.w500),
                        ),
                      )
                    else
                      _ErrorText(error),
                  ],
                  const SizedBox(height: 22),
                  AppButton(
                    label: (isLoading && !_googleLoading)
                        ? 'Please wait…'
                        : _method == _AuthMethod.code
                            ? 'Send Code'
                            : widget.isSignUp
                                ? 'Create account'
                                : 'Sign In',
                    onPressed: isLoading ? null : () => _submit(context),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: (isLoading && _googleLoading)
                        ? 'Please wait…'
                        : 'Continue with Google',
                    variant: AppButtonVariant.ghost,
                    onPressed: isLoading
                        ? null
                        : () {
                            setState(() => _googleLoading = true);
                            context.read<AuthOnboardingBloc>().add(
                                  GoogleSignInSubmitted(
                                    inviteCode: widget.isSignUp
                                        ? _inviteController.text.trim()
                                        : null,
                                  ),
                                );
                          },
                  ),
                  if (!widget.isSignUp &&
                      _method == _AuthMethod.password) ...[
                    const SizedBox(height: 14),
                    Center(
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _method = _AuthMethod.code),
                        child: Text(
                          'Forgot password? Use an email code',
                          style: AppTypography.body(color: AppColors.ink)
                              .copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        final bloc = context.read<AuthOnboardingBloc>();
                        if (bloc.state is AuthOnboardingError) {
                          bloc.add(const AuthOnboardingErrorCleared());
                        }
                        context.push(
                          widget.isSignUp ? AppRoutes.signIn : AppRoutes.signUp,
                        );
                      },
                      child: Text(
                        widget.isSignUp
                            ? 'Already a member? Sign in'
                            : 'New here? Create an account',
                        style: AppTypography.body(color: AppColors.ink)
                            .copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            ),
            ),
            ),
            ],
            ),
            ),
          ),
        );
      },
    );
  }

  void _requestCode(BuildContext context) {
    context.read<AuthOnboardingBloc>().add(
          EmailCodeRequested(
            email: _emailController.text,
            inviteCode: widget.isSignUp ? _inviteController.text : null,
          ),
        );
  }

  void _submit(BuildContext context) {
    if (_method == _AuthMethod.code) {
      _requestCode(context);
      return;
    }

    final bloc = context.read<AuthOnboardingBloc>();
    if (widget.isSignUp) {
      bloc.add(
        SignUpSubmitted(
          name: '',
          email: _emailController.text,
          password: _passwordController.text,
          inviteCode: _inviteController.text,
        ),
      );
    } else {
      bloc.add(
        SignInSubmitted(
          email: _emailController.text,
          password: _passwordController.text,
        ),
      );
    }
  }
}

class _OtpBoxRow extends StatefulWidget {
  const _OtpBoxRow({
    required this.enabled,
    required this.onChanged,
  });

  final bool enabled;
  final ValueChanged<String> onChanged;

  @override
  State<_OtpBoxRow> createState() => _OtpBoxRowState();
}

class _OtpBoxRowState extends State<_OtpBoxRow> {
  static const int _length = 8;
  late final List<TextEditingController> _controllers =
      List.generate(_length, (_) => TextEditingController());
  late final List<FocusNode> _focusNodes =
      List.generate(_length, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _emitCode() {
    widget.onChanged(_controllers.map((c) => c.text).join());
  }

  void _handleChanged(int index, String value) {
    if (value.length > 1) {
      // Handle pasted multi-digit code
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < _length; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final nextFocus = digits.length.clamp(0, _length - 1);
      _focusNodes[nextFocus].requestFocus();
      _emitCode();
      return;
    }

    if (value.isNotEmpty && index < _length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    _emitCode();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_length, (index) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == _length - 1 ? 0 : 6),
            child: SizedBox(
              height: 50,
              child: Focus(
                onKeyEvent: (_, event) {
                  if (event is KeyDownEvent &&
                      event.logicalKey == LogicalKeyboardKey.backspace &&
                      _controllers[index].text.isEmpty &&
                      index > 0) {
                    _controllers[index - 1].clear();
                    _focusNodes[index - 1].requestFocus();
                    _emitCode();
                    return KeyEventResult.handled;
                  }
                  return KeyEventResult.ignored;
                },
                child: TextField(
                controller: _controllers[index],
                focusNode: _focusNodes[index],
                enabled: widget.enabled,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTypography.inviteCode(
                  fontSize: 18,
                  color: AppColors.ink,
                ).copyWith(letterSpacing: 0),
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.ink,
                      width: 1.4,
                    ),
                  ),
                ),
                onChanged: (value) => _handleChanged(index, value),
              ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _PillSubmitButton extends StatelessWidget {
  const _PillSubmitButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: Material(
        color: enabled ? AppColors.ink : AppColors.ink.withValues(alpha: 0.38),
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          customBorder: const StadiumBorder(),
          child: Center(
            child: Text(
              label,
              style: AppTypography.button(color: AppColors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlinedPillButton extends StatelessWidget {
  const _OutlinedPillButton({
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(
            color: enabled ? AppColors.ink : AppColors.line,
            width: 1.2,
          ),
        ),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          customBorder: const StadiumBorder(),
          child: Center(
            child: Text(
              label,
              style: AppTypography.button(
                color: enabled ? AppColors.ink : AppColors.mute,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MethodToggle extends StatelessWidget {
  const _MethodToggle({
    required this.selected,
    required this.firstLabel,
    required this.onChanged,
  });

  final _AuthMethod selected;
  final String firstLabel;
  final ValueChanged<_AuthMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.creamSecondary,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          _TogglePill(
            label: firstLabel,
            active: selected == _AuthMethod.password,
            onTap: () => onChanged(_AuthMethod.password),
          ),
          _TogglePill(
            label: 'Email code',
            active: selected == _AuthMethod.code,
            onTap: () => onChanged(_AuthMethod.code),
          ),
        ],
      ),
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 40,
          decoration: BoxDecoration(
            color: active ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTypography.button(
                fontSize: 14,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: AppTypography.body(color: AppColors.mute).copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: AppTypography.body(color: Theme.of(context).colorScheme.error)
          .copyWith(fontSize: 14),
    );
  }
}

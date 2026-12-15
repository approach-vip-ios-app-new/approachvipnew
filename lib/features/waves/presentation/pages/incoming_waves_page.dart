import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:approachable/core/routing/app_routes.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
import 'package:approachable/features/waves/domain/entities/wave_request.dart';
import 'package:approachable/features/waves/presentation/bloc/waves_bloc.dart';
import 'package:approachable/features/waves/presentation/bloc/waves_event.dart';
import 'package:approachable/features/waves/presentation/bloc/waves_state.dart';
import 'package:approachable/shared/widgets/app_avatar.dart';
import 'package:approachable/shared/widgets/app_button.dart';
import 'package:approachable/shared/widgets/app_icon_button.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class IncomingWavesPage extends StatelessWidget {
  const IncomingWavesPage({super.key});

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
                const SizedBox(height: 12),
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
                const SizedBox(height: 16),
                Text(
                  'Approach requests',
                  style: AppTypography.pageTitle(fontSize: 30),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: BlocConsumer<WavesBloc, WavesState>(
                    listener: (context, state) {
                      if (state is WaveAcceptedState) {
                        context.push(
                          AppRoutes.connected,
                          extra: {
                            'memberName': state.wave.memberName,
                            'chatId': (state.wave.connectionId?.isNotEmpty == true)
                                ? state.wave.connectionId
                                : null,
                            'initials': state.wave.memberInitials,
                            'gradientIndex': state.wave.gradientIndex,
                          },
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is WavesLoading || state is WavesInitial) {
                        return const Center(
                          child: CircularProgressIndicator.adaptive(),
                        );
                      }
                      if (state is WavesError) {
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
                                    .read<WavesBloc>()
                                    .add(const IncomingWavesRequested()),
                              ),
                            ],
                          ),
                        );
                      }

                      final waves = switch (state) {
                        WavesLoaded(:final waves) => waves,
                        WaveAcceptedState(:final remainingWaves) =>
                          remainingWaves,
                        _ => const <WaveRequest>[],
                      };

                      if (waves.isEmpty) {
                        return Center(
                          child: Text(
                            'No requests yet',
                            style: AppTypography.body(color: AppColors.mute),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: waves.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final wave = waves[index];
                          return _WaveRequestCard(
                            wave: wave,
                            gradient: _gradientFor(wave.gradientIndex),
                            onDecline: () => context.read<WavesBloc>().add(
                                  WaveResponded(
                                    waveId: wave.id,
                                    accept: false,
                                  ),
                                ),
                            onAccept: () => context.read<WavesBloc>().add(
                                  WaveResponded(
                                    waveId: wave.id,
                                    accept: true,
                                  ),
                                ),
                          );
                        },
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

class _WaveRequestCard extends StatelessWidget {
  const _WaveRequestCard({
    required this.wave,
    required this.gradient,
    required this.onDecline,
    required this.onAccept,
  });

  final WaveRequest wave;
  final LinearGradient gradient;
  final VoidCallback onDecline;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final subtitle = wave.note.isNotEmpty
        ? wave.note
        : 'Would like to connect with you.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppAvatar(
                initials: wave.memberInitials,
                size: 48,
                borderWidth: 2,
                gradient: gradient,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wave.memberName,
                      style: AppTypography.sectionTitle(
                        color: AppColors.ink,
                      ).copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTypography.body(color: AppColors.mute),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Decline',
                  variant: AppButtonVariant.ghost,
                  size: AppButtonSize.small,
                  onPressed: onDecline,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Accept',
                  variant: AppButtonVariant.green,
                  size: AppButtonSize.small,
                  onPressed: onAccept,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

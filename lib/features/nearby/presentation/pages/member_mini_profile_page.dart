import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/entities/nearby_member.dart';
import '../bloc/nearby_bloc.dart';
import '../bloc/nearby_event.dart';
import '../bloc/nearby_state.dart';

/// Dark Member Mini Profile screen ported from `MemberScreen` in `RealScreens.tsx`.
class MemberMiniProfilePage extends StatelessWidget {
  const MemberMiniProfilePage({
    super.key,
    required this.memberId,
  });

  final String memberId;

  static LinearGradient _gradientFor(int index) {
    return switch (index % 6) {
      0 => AppColors.avatarG1,
      1 => AppColors.avatarG2,
      2 => AppColors.avatarG3,
      3 => AppColors.avatarG4,
      4 => AppColors.avatarG5,
      _ => AppColors.avatarG6,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark,
      child: BlocConsumer<NearbyBloc, NearbyState>(
        listener: (context, state) {
          if (state is ApproachSentSuccess) {
            context.pushReplacement(AppRoutes.waveSent);
          } else if (state is NearbyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          final loaded = state is NearbyLoaded ? state : const NearbyLoaded();
          final member = loaded.members.isEmpty
              ? null
              : loaded.members.firstWhere(
                  (m) => m.id == memberId,
                  orElse: () => loaded.members.first,
                );

          if (member == null) {
            return Scaffold(
              backgroundColor: AppColors.darkBackground,
              body: SafeArea(
                child: Center(
                  child: Text(
                    'Member unavailable',
                    style: AppTypography.body(color: AppColors.cream),
                  ),
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: AppColors.darkBackground,
            body: ResponsiveContainer(
              maxWidth: 520,
              child: ListView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + 32,
                ),
                children: [
                  // Hero portrait / gradient
                  SizedBox(
                    height: 420,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: _gradientFor(member.gradientIndex),
                          ),
                          child: Center(
                            child: Text(
                              member.initials,
                              style: AppTypography.wordmark(
                                fontSize: 96,
                                color: AppColors.white.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.45, 1.0],
                              colors: [
                                Colors.transparent,
                                AppColors.darkBackground,
                              ],
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  AppIconButton(
                                    icon: CupertinoIcons.back,
                                    backgroundColor:
                                        AppColors.darkBackground
                                            .withValues(alpha: 0.5),
                                    borderColor: AppColors.white
                                        .withValues(alpha: 0.2),
                                    iconColor: AppColors.white,
                                    onPressed: () => context.pop(),
                                  ),
                                  AppIconButton(
                                    icon: CupertinoIcons.ellipsis,
                                    backgroundColor:
                                        AppColors.darkBackground
                                            .withValues(alpha: 0.5),
                                    borderColor: AppColors.white
                                        .withValues(alpha: 0.2),
                                    iconColor: AppColors.white,
                                    onPressed: () =>
                                        context.push(AppRoutes.safetyReport),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Details
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.age > 0
                              ? '${member.name}, ${member.age}'
                              : member.name,
                          style: AppTypography.pageTitle(
                            fontSize: 36,
                            color: AppColors.cream,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: member.vibes
                              .map(
                                (v) => AppChip(
                                  label: v,
                                  darkSurface: true,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          member.bio,
                          style: AppTypography.body(
                            color: AppColors.cream.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${member.hereFor.map((s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}').join(' · ')} · ${member.distanceBand.label}',
                          style: AppTypography.body(
                            color: AppColors.cream.withValues(alpha: 0.6),
                          ).copyWith(fontSize: 13.5),
                        ),
                        const SizedBox(height: 28),
                        AppButton(
                          label: member.approachStatus == ApproachStatus.pending
                              ? 'Request pending'
                              : 'Request to Approach',
                          variant: AppButtonVariant.green,
                          onPressed:
                              member.approachStatus == ApproachStatus.pending
                                  ? null
                                  : () => _openApproachSheet(context, member),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openApproachSheet(BuildContext context, NearbyMember member) {
    final bloc = context.read<NearbyBloc>();
    final noteController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (sheetCtx) => Theme(
        data: AppTheme.light,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            8,
            24,
            24 + MediaQuery.viewInsetsOf(sheetCtx).bottom,
          ),
          child: ResponsiveContainer(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Approach ${member.name.split(' ').first}',
                  style: AppTypography.pageTitle(
                    fontSize: 28,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  controller: noteController,
                  hintText: 'Add a short note (optional)',
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Send Request',
                  onPressed: () {
                    Navigator.pop(sheetCtx);
                    bloc.add(
                      ApproachSent(
                        memberId: member.id,
                        note: noteController.text,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

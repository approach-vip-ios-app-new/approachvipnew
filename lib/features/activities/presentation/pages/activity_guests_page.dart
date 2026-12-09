import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:approachable/core/routing/app_routes.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
import 'package:approachable/features/activities/domain/entities/activity_item.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_bloc.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_event.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_state.dart';
import 'package:approachable/shared/widgets/app_avatar.dart';
import 'package:approachable/shared/widgets/app_icon_button.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class ActivityGuestsPage extends StatelessWidget {
  const ActivityGuestsPage({
    super.key,
    required this.activityId,
  });

  final String activityId;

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
            child: BlocBuilder<ActivitiesBloc, ActivitiesState>(
              builder: (context, state) {
                if (state is ActivitiesLoading || state is ActivitiesInitial) {
                  return const Center(
                    child: CircularProgressIndicator.adaptive(),
                  );
                }
                if (state is! ActivityDetailLoaded) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      AppIconButton(
                        icon: CupertinoIcons.back,
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.activities);
                          }
                        },
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Only the host can manage this guest list.',
                            style: AppTypography.body(color: AppColors.mute),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                final activity = state.activity;
                final approvedCount = activity.guests
                    .where((g) => g.status == RsvpStatus.going)
                    .length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    AppIconButton(
                      icon: CupertinoIcons.back,
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/activities/${activity.id}');
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Guest list',
                      style: AppTypography.pageTitle(fontSize: 32),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      activity.title,
                      style: AppTypography.body(color: AppColors.ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$approvedCount / ${activity.capacity} approved',
                      style: AppTypography.body(color: AppColors.mute)
                          .copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: activity.guests.isEmpty
                          ? Center(
                              child: Text(
                                'No guests yet',
                                style: AppTypography.body(color: AppColors.mute),
                              ),
                            )
                          : ListView.separated(
                              itemCount: activity.guests.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1, color: AppColors.line),
                              itemBuilder: (context, index) {
                                final guest = activity.guests[index];
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    children: [
                                      AppAvatar(
                                        initials: guest.initials,
                                        size: 46,
                                        borderWidth: 2,
                                        gradient:
                                            _gradientFor(guest.gradientIndex),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              guest.name,
                                              style: AppTypography.sectionTitle(
                                                color: AppColors.ink,
                                              ).copyWith(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              guest.status.name,
                                              style: AppTypography.body(
                                                color: AppColors.mute,
                                              ).copyWith(fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (guest.status == RsvpStatus.requested)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            AppIconButton(
                                              icon: CupertinoIcons.xmark,
                                              size: 42,
                                              onPressed: () => context
                                                  .read<ActivitiesBloc>()
                                                  .add(
                                                    ActivityGuestResponded(
                                                      activityId: activity.id,
                                                      guestId: guest.id,
                                                      approve: false,
                                                    ),
                                                  ),
                                            ),
                                            const SizedBox(width: 8),
                                            AppIconButton(
                                              icon: CupertinoIcons.check_mark,
                                              size: 42,
                                              backgroundColor: AppColors.green,
                                              borderColor: AppColors.green,
                                              iconColor: AppColors.white,
                                              onPressed: () => context
                                                  .read<ActivitiesBloc>()
                                                  .add(
                                                    ActivityGuestResponded(
                                                      activityId: activity.id,
                                                      guestId: guest.id,
                                                      approve: true,
                                                    ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:approachable/core/config/app_config.dart';
import 'package:approachable/core/di/injection_container.dart';
import 'package:approachable/core/routing/app_routes.dart';
import 'package:approachable/core/theme/app_colors.dart';
import 'package:approachable/core/theme/app_typography.dart';
import 'package:approachable/features/activities/domain/entities/activity_item.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_bloc.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_event.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_state.dart';
import 'package:approachable/shared/widgets/app_avatar.dart';
import 'package:approachable/shared/widgets/app_button.dart';
import 'package:approachable/shared/widgets/app_icon_button.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class ActivityDetailPage extends StatelessWidget {
  const ActivityDetailPage({
    super.key,
    required this.activityId,
  });

  final String activityId;

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this activity?'),
        content: const Text(
          'Guests will be notified that this activity has been cancelled.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel activity'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<ActivitiesBloc>().add(ActivityCancelled(activityId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 480,
          child: BlocBuilder<ActivitiesBloc, ActivitiesState>(
            builder: (context, state) {
              if (state is ActivitiesLoading || state is ActivitiesInitial) {
                return const Center(
                  child: CircularProgressIndicator.adaptive(),
                );
              }
              if (state is ActivitiesError) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppIconButton(
                        icon: CupertinoIcons.back,
                        backgroundColor: AppColors.inkSecondary,
                        borderColor: AppColors.darkBorder,
                        iconColor: AppColors.white,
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
                            state.message,
                            style:
                                AppTypography.body(color: AppColors.mute),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              if (state is! ActivityDetailLoaded) {
                return const SizedBox.shrink();
              }

              final activity = state.activity;
              final isMock = !sl.isRegistered<AppConfig>() ||
                  sl<AppConfig>().useMockData;
              final showSecret = !isMock ||
                  activity.isHostedByMe ||
                  activity.rsvpStatus == RsvpStatus.going;

              return ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 220,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.darkBackground,
                              AppColors.inkSecondary,
                            ],
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            CupertinoIcons.calendar,
                            color: AppColors.mute,
                            size: 48,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        left: 16,
                        child: AppIconButton(
                          icon: CupertinoIcons.back,
                          backgroundColor: AppColors.ink.withValues(alpha: 0.65),
                          borderColor: AppColors.darkBorder,
                          iconColor: AppColors.white,
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.activities);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (activity.category.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Text(
                              activity.category,
                              style: AppTypography.body(
                                color: AppColors.cream,
                              ).copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          activity.title,
                          style: AppTypography.pageTitle(
                            color: AppColors.white,
                            fontSize: 32,
                          ),
                        ),
                        if (activity.isFree) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Free activity',
                            style: AppTypography.body(color: AppColors.cream)
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          [
                            if (activity.startsAtLabel.isNotEmpty)
                              activity.startsAtLabel,
                            if (activity.area.isNotEmpty &&
                                activity.city.isNotEmpty &&
                                activity.area.toLowerCase() !=
                                    activity.city.toLowerCase())
                              '${activity.area}, ${activity.city}'
                            else if (activity.area.isNotEmpty)
                              activity.area
                            else if (activity.city.isNotEmpty)
                              activity.city,
                          ].join(' · '),
                          style: AppTypography.body(color: AppColors.mute),
                        ),
                        const SizedBox(height: 18),
                        InkWell(
                          onTap: (activity.hostType == 'member' &&
                                  activity.hostId.isNotEmpty &&
                                  activity.hostId != 'admin')
                              ? () => context.push('/member/${activity.hostId}')
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          child: Row(
                            children: [
                              AppAvatar(
                                initials: activity.hostInitials,
                                imageUrl: activity.hostPhotoUrl,
                                size: 42,
                                borderWidth: 2,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Hosted by ${activity.hostName}',
                                  style:
                                      AppTypography.body(color: AppColors.white),
                                ),
                              ),
                              if (activity.isPast)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.white.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Past event',
                                    style: AppTypography.body(
                                      color: AppColors.mute,
                                    ).copyWith(fontSize: 11),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap: () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: 'https://approachable.app/e/${activity.id}',
                              ),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Event link copied'),
                                ),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  CupertinoIcons.share,
                                  size: 16,
                                  color: AppColors.cream,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Share event link',
                                  style: AppTypography.body(
                                    color: AppColors.cream,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          activity.description,
                          style: AppTypography.body(
                            color: AppColors.white.withValues(alpha: 0.84),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: showSecret && activity.secretAddress.isNotEmpty
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 2),
                                          child: Icon(
                                            CupertinoIcons.location_solid,
                                            size: 14,
                                            color: AppColors.mute,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            activity.secretAddress,
                                            style: AppTypography.body(
                                              color: AppColors.cream,
                                            ).copyWith(fontSize: 13),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (activity.hostNotes.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      const Divider(
                                        height: 1,
                                        color: AppColors.darkBorder,
                                      ),
                                      const SizedBox(height: 10),
                                      for (final line in activity.hostNotes
                                          .split('\n')
                                          .where((l) => l.trim().isNotEmpty))
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 6),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding:
                                                    const EdgeInsets.only(top: 2),
                                                child: Icon(
                                                  line.contains('@')
                                                      ? CupertinoIcons.mail
                                                      : (line
                                                                  .toLowerCase()
                                                                  .startsWith(
                                                                    'http',
                                                                  ) ||
                                                              line
                                                                  .toLowerCase()
                                                                  .startsWith(
                                                                    'www.',
                                                                  ))
                                                          ? CupertinoIcons.globe
                                                          : CupertinoIcons.phone,
                                                  size: 14,
                                                  color: AppColors.mute,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  line,
                                                  style: AppTypography.body(
                                                    color: AppColors.cream,
                                                  ).copyWith(fontSize: 13),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ],
                                )
                              : Text(
                                  'Exact address is shared with approved guests.',
                                  style:
                                      AppTypography.body(color: AppColors.cream)
                                          .copyWith(fontSize: 13),
                                ),
                        ),
                        if (activity.mapsUrl.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          AppButton(
                            label: 'Open in Maps',
                            variant: AppButtonVariant.light,
                            onPressed: () async {
                              final uri = Uri.tryParse(activity.mapsUrl);
                              if (uri == null) return;
                              try {
                                final opened = await launchUrl(
                                  uri,
                                  mode: LaunchMode.externalApplication,
                                );
                                if (!opened) {
                                  await launchUrl(
                                    uri,
                                    mode: LaunchMode.platformDefault,
                                  );
                                }
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Could not open Maps.'),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                        const SizedBox(height: 14),
                        if (isMock) ...[
                          Text(
                            'Capacity · ${activity.capacity} · ${activity.requiresApproval ? 'Host approval required' : 'Open to members'}',
                            style: AppTypography.body(color: AppColors.mute)
                                .copyWith(fontSize: 13),
                          ),
                          const SizedBox(height: 24),
                          if (activity.isHostedByMe) ...[
                          AppButton(
                            label: 'Edit event',
                            variant: AppButtonVariant.green,
                            leading: const Icon(
                              CupertinoIcons.pencil,
                              size: 16,
                              color: AppColors.white,
                            ),
                            onPressed: () async {
                              await context
                                  .push('/activities/${activity.id}/edit');
                              if (context.mounted) {
                                context.read<ActivitiesBloc>().add(
                                      ActivityDetailRequested(activity.id),
                                    );
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: 'Guest list',
                            variant: AppButtonVariant.light,
                            onPressed: () async {
                              await context
                                  .push('/activities/${activity.id}/guests');
                              if (context.mounted) {
                                context.read<ActivitiesBloc>().add(
                                      ActivityDetailRequested(activity.id),
                                    );
                                  }
                            },
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: activity.isCancelled
                                ? 'Cancelled'
                                : 'Cancel activity',
                            variant: AppButtonVariant.dark,
                            onPressed: activity.isCancelled
                                ? null
                                : () => _confirmCancel(context),
                          ),
                        ] else if (activity.rsvpStatus != RsvpStatus.none) ...[
                          AppButton(
                            label: switch (activity.rsvpStatus) {
                              RsvpStatus.going => "You're going",
                              RsvpStatus.requested => 'Waiting for host',
                              RsvpStatus.declined => 'Request declined',
                              RsvpStatus.none => '',
                            },
                            variant: AppButtonVariant.dark,
                            onPressed: null,
                          ),
                          if (activity.rsvpStatus != RsvpStatus.declined) ...[
                            const SizedBox(height: 12),
                            AppButton(
                              label: 'Cancel request / RSVP',
                              variant: AppButtonVariant.light,
                              onPressed: () => context
                                  .read<ActivitiesBloc>()
                                  .add(
                                    ActivityRsvpToggled(
                                      activityId: activity.id,
                                      cancel: true,
                                    ),
                                  ),
                            ),
                          ],
                        ] else
                          AppButton(
                            label: activity.requiresApproval
                                ? 'Request to Join'
                                : "I'm Going",
                            variant: AppButtonVariant.green,
                            onPressed: activity.isCancelled
                                ? null
                                : () => context.read<ActivitiesBloc>().add(
                                      ActivityRsvpToggled(
                                        activityId: activity.id,
                                        cancel: false,
                                      ),
                                    ),
                          ),
                        ],
                      ],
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

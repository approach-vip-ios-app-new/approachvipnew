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
import 'package:approachable/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:approachable/features/nearby/presentation/bloc/nearby_event.dart';
import 'package:approachable/features/nearby/presentation/bloc/nearby_state.dart';
import 'package:approachable/shared/widgets/app_button.dart';
import 'package:approachable/shared/widgets/app_chip.dart';
import 'package:approachable/shared/widgets/responsive_container.dart';

class ActivitiesPage extends StatelessWidget {
  const ActivitiesPage({super.key});

  static const _cities = [
    'All cities',
    'Los Angeles',
    'Washington, DC',
    'New York',
    'Miami',
    'Houston',
    'Charlotte',
  ];

  static const _partnerCategories = ['Cafés', 'Med spas'];

  Future<void> _openAndRefresh(BuildContext context, String location) async {
    await context.push(location);
    if (context.mounted) {
      context.read<ActivitiesBloc>().add(const ActivitiesRequested());
      context.read<NearbyBloc>().add(const HomeDiscoveryRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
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
                          variant: AppButtonVariant.light,
                          expand: false,
                          onPressed: () => context
                              .read<ActivitiesBloc>()
                              .add(const ActivitiesRequested()),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (state is! ActivitiesLoaded) {
                return const SizedBox.shrink();
              }

              final popularCafes = state.filteredPopularCafes;
              final activities = state.upcomingActivities;
              final pastActivities = state.pastActivities;
              final partnerSections = [
                for (final cat in _partnerCategories)
                  (category: cat, spots: state.partnerSpotsForCategory(cat)),
              ].where((s) => s.spots.isNotEmpty).toList();

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Activities',
                        style: AppTypography.pageTitle(
                          color: AppColors.white,
                          fontSize: 34,
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        height: 44,
                        child: Material(
                          color: AppColors.cream,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => _openAndRefresh(
                              context,
                              AppRoutes.hostActivity,
                            ),
                            customBorder: const CircleBorder(),
                            child: const Icon(
                              CupertinoIcons.plus,
                              color: AppColors.ink,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: state.selectedCity,
                          dropdownColor: AppColors.inkSecondary,
                          icon: const Padding(
                            padding: EdgeInsets.only(left: 6),
                            child: Icon(
                              CupertinoIcons.chevron_down,
                              size: 14,
                              color: AppColors.white,
                            ),
                          ),
                          style: AppTypography.body(color: AppColors.white)
                              .copyWith(fontSize: 15),
                          items: <String>[
                            ...{
                              ..._cities,
                              for (final a in state.activities)
                                if (a.city.isNotEmpty) a.city,
                            },
                          ]
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              context
                                  .read<ActivitiesBloc>()
                                  .add(ActivitiesCityChanged(value));
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  if (popularCafes.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      state.selectedCity == 'All cities'
                          ? 'Popular cafés'
                          : 'Popular cafés in ${state.selectedCity}',
                      style: AppTypography.pageTitle(
                        color: AppColors.white,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Top-rated on Google Maps',
                      style: AppTypography.body(color: AppColors.mute)
                          .copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    for (final cafe in popularCafes) ...[
                      _PopularCafeCard(cafe: cafe),
                      const SizedBox(height: 12),
                    ],
                  ],
                  const SizedBox(height: 16),
                  Builder(
                    builder: (context) {
                      final nearbyState = context.watch<NearbyBloc>().state;
                      final homeCats = nearbyState is NearbyLoaded
                          ? (nearbyState.discovery?.categories
                                  .map((c) => c.name)
                                  .toList() ??
                              const <String>[])
                          : const <String>[];
                      final categories = <String>[
                        'All',
                        ...{
                          ...homeCats,
                          for (final a in state.activities)
                            if (a.category.isNotEmpty) a.category,
                        },
                      ];
                      return SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            return AppChip(
                              label: category,
                              darkSurface: true,
                              selected: state.selectedCategory == category,
                              onTap: () => context
                                  .read<ActivitiesBloc>()
                                  .add(ActivitiesCategoryChanged(category)),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  for (final section in partnerSections) ...[
                    const SizedBox(height: 22),
                    Text(
                      section.category,
                      style: AppTypography.pageTitle(
                        color: AppColors.white,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final spot in section.spots) ...[
                      _PartnerSpotCard(spot: spot),
                      const SizedBox(height: 12),
                    ],
                  ],
                  const SizedBox(height: 20),
                  if (activities.isEmpty && partnerSections.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          state.selectedCategory == 'Free activities'
                              ? 'No free activities posted yet.'
                              : 'No upcoming activities yet.',
                          style: AppTypography.body(color: AppColors.mute),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: activities.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.68,
                      ),
                      itemBuilder: (context, index) {
                        final activity = activities[index];
                        return _ActivityGridCard(
                          activity: activity,
                          onTap: () => _openAndRefresh(
                            context,
                            '/activities/${activity.id}',
                          ),
                        );
                      },
                    ),
                  if (pastActivities.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Text(
                      'Past events',
                      style: AppTypography.pageTitle(
                        color: AppColors.white,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 14),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: pastActivities.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.68,
                      ),
                      itemBuilder: (context, index) {
                        final activity = pastActivities[index];
                        return Opacity(
                          opacity: 0.72,
                          child: _ActivityGridCard(
                            activity: activity,
                            onTap: () => _openAndRefresh(
                              context,
                              '/activities/${activity.id}',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PopularCafeCard extends StatelessWidget {
  const _PopularCafeCard({required this.cafe});

  final PopularCafe cafe;

  String _formatCount(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inkSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 170,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.darkBackground, AppColors.inkSecondary],
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.local_cafe_outlined,
                color: AppColors.mute,
                size: 36,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cafe.name,
                  style: AppTypography.sectionTitle(color: AppColors.white)
                      .copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.star,
                      size: 14,
                      color: AppColors.cream,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${cafe.rating.toStringAsFixed(1)} · ${_formatCount(cafe.reviews)} reviews',
                      style: AppTypography.body(color: AppColors.cream)
                          .copyWith(fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.location_solid,
                      size: 14,
                      color: AppColors.mute,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        cafe.address,
                        style: AppTypography.body(color: AppColors.mute)
                            .copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Photo: ${cafe.photoCredit}',
                  style: AppTypography.body(color: AppColors.mute)
                      .copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PartnerSpotCard extends StatelessWidget {
  const _PartnerSpotCard({required this.spot});

  final PartnerSpot spot;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.inkSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 130,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.darkBackground, AppColors.inkSecondary],
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.local_cafe_outlined,
                color: AppColors.mute,
                size: 36,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.checkmark_shield,
                      size: 15,
                      color: AppColors.cream,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${spot.discountPercent}% off for Approach members',
                        style: AppTypography.body(color: AppColors.cream)
                            .copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  spot.name,
                  style: AppTypography.pageTitle(
                    color: AppColors.white,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.location_solid,
                      size: 14,
                      color: AppColors.mute,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${spot.address} · ${spot.city}',
                        style: AppTypography.body(color: AppColors.mute)
                            .copyWith(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityGridCard extends StatelessWidget {
  const _ActivityGridCard({
    required this.activity,
    required this.onTap,
  });

  final ActivityItem activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.inkSecondary,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.darkBackground, AppColors.inkSecondary],
                  ),
                ),
                child: const Center(
                  child: Icon(
                    CupertinoIcons.calendar,
                    color: AppColors.mute,
                    size: 32,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: AppTypography.sectionTitle(color: AppColors.white)
                        .copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (activity.isFree) ...[
                    const SizedBox(height: 3),
                    Text(
                      'Free',
                      style: AppTypography.body(color: AppColors.cream)
                          .copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    '${activity.startsAtLabel} · ${activity.area}, ${activity.city}',
                    style: AppTypography.body(color: AppColors.mute)
                        .copyWith(fontSize: 11),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

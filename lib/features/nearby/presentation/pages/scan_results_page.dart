import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/entities/nearby_member.dart';
import '../bloc/nearby_bloc.dart';
import '../bloc/nearby_event.dart';
import '../bloc/nearby_state.dart';

/// People nearby 2-column grid ported from `ScanScreen(results: true)`.
class ScanResultsPage extends StatefulWidget {
  const ScanResultsPage({super.key});

  @override
  State<ScanResultsPage> createState() => _ScanResultsPageState();
}

class _ScanResultsPageState extends State<ScanResultsPage> {
  double _selectedRadius = 1.0;
  String? _selectedReason;

  static const _radii = [0.5, 1.0, 2.0];
  static const _reasons = [
    (value: null, label: 'All'),
    (value: 'coffee', label: 'Coffee'),
    (value: 'drinks', label: 'Drinks'),
    (value: 'workout', label: 'Workout'),
    (value: 'work', label: 'Work'),
  ];

  void _applyFilters() {
    context.read<NearbyBloc>().add(
          NearbyMembersRequested(
            radiusMiles: _selectedRadius,
            reason: _selectedReason,
          ),
        );
  }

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
    return Scaffold(
      backgroundColor: AppColors.green,
      body: SafeArea(
        child: ResponsiveContainer(
          child: BlocConsumer<NearbyBloc, NearbyState>(
            listener: (context, state) {
              if (state is NearbyError && state.isNotLive && context.canPop()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Go live first to scan nearby members.'),
                  ),
                );
                context.pop();
              }
            },
            builder: (context, state) {
              final loaded =
                  state is NearbyLoaded ? state : const NearbyLoaded();
              final online = loaded.onlineMembers;
              final offline = loaded.offlineMembers;

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppIconButton(
                      icon: CupertinoIcons.back,
                      backgroundColor: AppColors.white.withValues(alpha: 0.14),
                      borderColor: AppColors.white.withValues(alpha: 0.2),
                      iconColor: AppColors.white,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'People nearby',
                    style: AppTypography.pageTitle(
                      fontSize: 36,
                      color: AppColors.cream,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final r in _radii) ...[
                          _FilterPill(
                            label: '${r == 1.0 ? '1' : r} mi',
                            selected: _selectedRadius == r,
                            onTap: () {
                              setState(() => _selectedRadius = r);
                              _applyFilters();
                            },
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          width: 1,
                          height: 20,
                          color: AppColors.white.withValues(alpha: 0.25),
                          margin: const EdgeInsets.only(right: 8),
                        ),
                        for (final item in _reasons) ...[
                          _FilterPill(
                            label: item.label,
                            selected: _selectedReason == item.value,
                            onTap: () {
                              setState(() => _selectedReason = item.value);
                              _applyFilters();
                            },
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (online.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'No members nearby right now.',
                          style: AppTypography.body(
                            color: AppColors.cream.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: online.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) => _MemberGridCard(
                        member: online[index],
                        gradient: _gradientFor(online[index].gradientIndex),
                      ),
                    ),
                  if (offline.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.cream.withValues(alpha: 0.2),
                          ),
                        ),
                        child: ExpansionTile(
                          iconColor: AppColors.cream,
                          collapsedIconColor: AppColors.cream,
                          title: Text(
                            'Offline in your area (${offline.length})',
                            style: AppTypography.body(color: AppColors.cream)
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(12, 0, 12, 12),
                          children: [
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: offline.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 0.72,
                              ),
                              itemBuilder: (context, index) => Opacity(
                                opacity: 0.8,
                                child: _MemberGridCard(
                                  member: offline[index],
                                  gradient: _gradientFor(
                                    offline[index].gradientIndex,
                                  ),
                                  subtitleOverride: 'Offline',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.cream
              : Colors.black.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.cream
                : AppColors.white.withValues(alpha: 0.22),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.green : AppColors.cream,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _MemberGridCard extends StatelessWidget {
  const _MemberGridCard({
    required this.member,
    required this.gradient,
    this.subtitleOverride,
  });

  final NearbyMember member;
  final LinearGradient gradient;
  final String? subtitleOverride;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/member/${member.id}'),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Text(
                member.initials,
                style: AppTypography.wordmark(
                  fontSize: 44,
                  color: AppColors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.4, 1.0],
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    member.age > 0
                        ? '${member.name.split(' ').first}, ${member.age}'
                        : member.name.split(' ').first,
                    style: AppTypography.body(color: AppColors.white).copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  if (subtitleOverride != null &&
                      subtitleOverride!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitleOverride!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.8),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

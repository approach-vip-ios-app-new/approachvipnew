import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/entities/nearby_member.dart';
import '../bloc/nearby_bloc.dart';
import '../bloc/nearby_event.dart';
import '../bloc/nearby_state.dart';

/// Privacy-first nearby map view ported from `NearbyScreen` in `RealScreens.tsx`.
class NearbyMapPage extends StatefulWidget {
  const NearbyMapPage({super.key});

  @override
  State<NearbyMapPage> createState() => _NearbyMapPageState();
}

class _NearbyMapPageState extends State<NearbyMapPage> {
  String? _selectedId;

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
    return BlocBuilder<NearbyBloc, NearbyState>(
      builder: (context, state) {
        final loaded = state is NearbyLoaded ? state : const NearbyLoaded();
        final members = loaded.onlineMembers;
        final selected = members.isEmpty
            ? null
            : members.firstWhere(
                (m) => m.id == _selectedId,
                orElse: () => members.first,
              );

        return Scaffold(
          backgroundColor: AppColors.creamSecondary,
          body: Stack(
            children: [
              // Stylized privacy-shifted map canvas (replaced by google_maps_flutter later)
              Positioned.fill(
                child: _StylizedAreaCanvas(
                  members: members,
                  selectedId: selected?.id,
                  onSelect: (id) => setState(() => _selectedId = id),
                ),
              ),

              // Top privacy header
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      color: AppColors.cream.withValues(alpha: 0.92),
                      padding: EdgeInsets.fromLTRB(
                        16,
                        MediaQuery.paddingOf(context).top + 10,
                        16,
                        12,
                      ),
                      child: ResponsiveContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 4),
                                  child: Icon(
                                    CupertinoIcons.location_solid,
                                    color: AppColors.green,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'People nearby',
                                        style: AppTypography.pageTitle(
                                          fontSize: 24,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(
                                            CupertinoIcons.shield_lefthalf_fill,
                                            size: 13,
                                            color: AppColors.mute,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            'Exact locations stay private',
                                            style: AppTypography.body(
                                              color: AppColors.mute,
                                            ).copyWith(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                AppIconButton(
                                  icon: CupertinoIcons.xmark,
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => context
                                      .read<NearbyBloc>()
                                      .add(const NearbyMembersRequested()),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppColors.white,
                                    foregroundColor: AppColors.ink,
                                    side: const BorderSide(
                                      color: AppColors.line,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  icon: const Icon(
                                    CupertinoIcons.location,
                                    size: 15,
                                  ),
                                  label: const Text('Refresh area'),
                                ),
                                const Spacer(),
                                AppIconButton(
                                  icon: CupertinoIcons.heart,
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    context.push(AppRoutes.incomingWaves);
                                  },
                                ),
                                const SizedBox(width: 10),
                                Switch.adaptive(
                                  value: loaded.ghostMode,
                                  activeTrackColor: AppColors.green,
                                  onChanged: (v) => context
                                      .read<NearbyBloc>()
                                      .add(NearbyGhostModeToggled(v)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom member selector sheet
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      color: AppColors.cream.withValues(alpha: 0.94),
                      padding: EdgeInsets.fromLTRB(
                        20,
                        16,
                        20,
                        MediaQuery.paddingOf(context).bottom + 16,
                      ),
                      child: ResponsiveContainer(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${members.length} members nearby',
                                      style: AppTypography.body(
                                        color: AppColors.ink,
                                      ).copyWith(fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      loaded.ghostMode
                                          ? 'You are hidden · Ghost Mode'
                                          : 'Within your nearby area',
                                      style: AppTypography.body(
                                        color: AppColors.mute,
                                      ).copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    context.push(AppRoutes.scanResults);
                                  },
                                  child: Text(
                                    'See all',
                                    style: AppTypography.body(
                                      color: AppColors.green,
                                    ).copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (members.isNotEmpty) ...[
                              SizedBox(
                                height: 104,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: members.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 10),
                                  itemBuilder: (context, index) {
                                    final m = members[index];
                                    final isSel = selected?.id == m.id;
                                    return GestureDetector(
                                      onTap: () =>
                                          setState(() => _selectedId = m.id),
                                      child: Container(
                                        width: 92,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSel
                                              ? AppColors.creamSecondary
                                              : AppColors.cream,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: isSel
                                                ? AppColors.green
                                                : AppColors.line,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            AppAvatar(
                                              initials: m.initials,
                                              size: 42,
                                              borderWidth: 2,
                                              gradient:
                                                  _gradientFor(m.gradientIndex),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              m.name.split(' ').first,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Text(
                                              '~${m.walkingMinutes} min walk',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: AppColors.mute,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              if (selected != null) ...[
                                const SizedBox(height: 12),
                                AppButton(
                                  label:
                                      'Request to Approach ${selected.name.split(' ').first}',
                                  variant: AppButtonVariant.green,
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    context.push('/member/${selected.id}');
                                  },
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StylizedAreaCanvas extends StatelessWidget {
  const _StylizedAreaCanvas({
    required this.members,
    required this.selectedId,
    required this.onSelect,
  });

  final List<NearbyMember> members;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  static const _pinOffsets = [
    Offset(0.32, 0.42),
    Offset(0.68, 0.38),
    Offset(0.72, 0.56),
    Offset(0.26, 0.58),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.green.withValues(alpha: 0.08),
                  border: Border.all(
                    color: AppColors.green.withValues(alpha: 0.25),
                  ),
                ),
              ),
            ),
            ...List.generate(
              members.length.clamp(0, _pinOffsets.length),
              (index) {
                final m = members[index];
                final rel = _pinOffsets[index];
                final isSelected = selectedId == m.id;
                return Positioned(
                  left: constraints.maxWidth * rel.dx - 28,
                  top: constraints.maxHeight * rel.dy - 28,
                  child: GestureDetector(
                    onTap: () => onSelect(m.id),
                    child: AppAvatar(
                      initials: m.initials,
                      size: isSelected ? 60 : 50,
                      borderColor:
                          isSelected ? AppColors.green : AppColors.white,
                      gradient: AppColors.avatarG1,
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

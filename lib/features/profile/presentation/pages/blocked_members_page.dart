import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

/// Blocked members management screen (M10).
class BlockedMembersPage extends StatefulWidget {
  const BlockedMembersPage({super.key});

  @override
  State<BlockedMembersPage> createState() => _BlockedMembersPageState();
}

class _BlockedMembersPageState extends State<BlockedMembersPage> {
  @override
  void initState() {
    super.initState();
    final isMock = !sl.isRegistered<AppConfig>() || sl<AppConfig>().useMockData;
    if (!isMock) {
      context.read<ProfileBloc>().add(const ProfileLoadedRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: ResponsiveContainer(
          child: BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              final blocked = state is ProfileLoaded
                  ? state.profile.blockedMembers
                  : const [];

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppIconButton(
                      icon: CupertinoIcons.back,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Blocked members',
                    style: AppTypography.pageTitle(
                      fontSize: 32,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (blocked.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'No blocked members',
                          style: AppTypography.body(color: AppColors.mute),
                        ),
                      ),
                    )
                  else
                    ...blocked.map(
                      (member) => Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  member.name,
                                  style: AppTypography.body(color: AppColors.ink),
                                ),
                                AppButton(
                                  label: 'Unblock',
                                  variant: AppButtonVariant.ghost,
                                  size: AppButtonSize.small,
                                  expand: false,
                                  onPressed: () => context
                                      .read<ProfileBloc>()
                                      .add(MemberUnblocked(member.id)),
                                ),
                              ],
                            ),
                          ),
                          const Divider(color: AppColors.line, height: 1),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

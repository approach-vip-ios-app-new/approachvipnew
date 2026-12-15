import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/shared_widgets.dart';
import '../../domain/entities/member_profile.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/notification_settings_sheet.dart';

/// Member Profile, Referral, Invites, and Settings screen (M3, M2, M10).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileSignedOut) {
          context.go(AppRoutes.welcome);
        } else if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.cream,
          body: SafeArea(
            bottom: false,
            child: ResponsiveContainer(
              child: switch (state) {
                ProfileInitial() || ProfileLoading() => const Center(
                    child: CircularProgressIndicator.adaptive(),
                  ),
                ProfileSignedOut() => const SizedBox.shrink(),
                ProfileError(:final message) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: AppTypography.body(color: AppColors.ink),
                          ),
                          const SizedBox(height: 16),
                          AppButton(
                            label: 'Try again',
                            expand: false,
                            onPressed: () => context
                                .read<ProfileBloc>()
                                .add(const ProfileLoadedRequested()),
                          ),
                        ],
                      ),
                    ),
                  ),
                ProfileLoaded(:final profile) => _ProfileContent(
                    profile: profile,
                  ),
              },
            ),
          ),
        );
      },
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.profile});

  final MemberProfile profile;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 110),
      children: [
        // Avatar & Name Header
        Center(
          child: Column(
            children: [
              AppAvatar(
                initials: profile.initials,
                imageUrl: profile.imageUrl,
                size: 112,
                gradient: AppColors.avatarG1,
              ),
              const SizedBox(height: 18),
              Text(
                '${profile.name}, ${profile.age}',
                textAlign: TextAlign.center,
                style: AppTypography.pageTitle(
                  fontSize: 36,
                  color: AppColors.ink,
                ),
              ),
              if (profile.vibes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  profile.vibes.join(' · '),
                  textAlign: TextAlign.center,
                  style: AppTypography.body(color: AppColors.mute)
                      .copyWith(fontSize: 14),
                ),
              ],
              const SizedBox(height: 18),
              AppButton(
                label: 'Edit Profile',
                variant: AppButtonVariant.ghost,
                size: AppButtonSize.small,
                expand: false,
                onPressed: () async {
                  final bloc = context.read<ProfileBloc>();
                  final saved = await EditProfileSheet.show(context, profile);
                  if (saved == true) {
                    bloc.add(const ProfileLoadedRequested());
                  }
                },
              ),
            ],
          ),
        ),

        // Referral Code Section
        const SizedBox(height: 28),
        const Divider(color: AppColors.line, height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your referral code',
                style: AppTypography.body(color: AppColors.ink)
                    .copyWith(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 6),
              Text(
                'Invite friends to enjoy member discounts together.',
                style: AppTypography.body(color: AppColors.mute)
                    .copyWith(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      profile.referralCode,
                      style: AppTypography.inviteCode(
                        fontSize: 15,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy referral code',
                    onPressed: () => _copyText(
                      context,
                      profile.referralCode,
                      'Referral code copied',
                    ),
                    icon: const Icon(
                      CupertinoIcons.doc_on_doc,
                      size: 18,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                width: double.infinity,
                child: Material(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _copyText(
                      context,
                      'Join me on Approachable. Referral code: ${profile.referralCode}',
                      'Referral invite copied',
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.share_outlined,
                          size: 16,
                          color: AppColors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Invite friends',
                          style: AppTypography.button(
                            color: AppColors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(color: AppColors.line, height: 1),

        // Your Invites Section
        const SizedBox(height: 24),
        Text(
          'Your invites',
          style: AppTypography.body(color: AppColors.ink)
              .copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ...profile.invites.map(
          (invite) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invite.code,
                            style: AppTypography.inviteCode(
                              fontSize: 15,
                              color: invite.used
                                  ? AppColors.mute
                                  : AppColors.ink,
                            ).copyWith(
                              decoration: invite.used
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (invite.used)
                            Text(
                              'Used',
                              style: AppTypography.body(color: AppColors.mute)
                                  .copyWith(fontSize: 12),
                            ),
                        ],
                      ),
                    ),
                    if (!invite.used)
                      AppIconButton(
                        icon: CupertinoIcons.share,
                        size: 42,
                        backgroundColor: AppColors.ink,
                        borderColor: AppColors.ink,
                        iconColor: AppColors.white,
                        onPressed: () => _copyText(
                          context,
                          'Join me on Approachable. Invite code: ${invite.code}',
                          'Invite copied',
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(color: AppColors.line, height: 1),
            ],
          ),
        ),

        // Settings Section
        const SizedBox(height: 28),
        Text(
          'Settings',
          style: AppTypography.body(color: AppColors.ink)
              .copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Show I'm online all day",
                    style: AppTypography.body(color: AppColors.ink),
                  ),
                  Text(
                    profile.onlineAllDay
                        ? 'Visible nearby until 11:59 PM'
                        : 'Stay visible nearby even when the app is closed',
                    style: AppTypography.body(color: AppColors.mute)
                        .copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch.adaptive(
              value: profile.onlineAllDay,
              activeTrackColor: AppColors.green,
              onChanged: (value) => context
                  .read<ProfileBloc>()
                  .add(OnlineAllDayToggled(value)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ghost Mode',
              style: AppTypography.body(color: AppColors.ink),
            ),
            Switch.adaptive(
              value: profile.ghostMode,
              activeTrackColor: AppColors.green,
              onChanged: (value) =>
                  context.read<ProfileBloc>().add(GhostModeToggled(value)),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Who can approach me',
          style: AppTypography.body(color: AppColors.ink)
              .copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Age range',
              style: AppTypography.body(color: AppColors.ink),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AgeDropdownPill(
                  value: profile.minAge,
                  items: const [18, 21, 25, 30, 35, 40],
                  labelBuilder: (v) => '$v',
                  onChanged: (v) {
                    if (v != null) {
                      context
                          .read<ProfileBloc>()
                          .add(ApproachFiltersUpdated(minAge: v));
                    }
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('–', style: TextStyle(color: AppColors.ink)),
                ),
                _AgeDropdownPill<int?>(
                  value: profile.maxAge,
                  items: const [null, 25, 30, 35, 40, 50, 60],
                  labelBuilder: (v) => v == null ? 'Any' : '$v',
                  onChanged: (v) => context.read<ProfileBloc>().add(
                        ApproachFiltersUpdated(
                          maxAge: v,
                          clearMaxAge: v == null,
                        ),
                      ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shared vibes only',
                    style: AppTypography.body(color: AppColors.ink),
                  ),
                  Text(
                    'Only people with at least one vibe in common',
                    style: AppTypography.body(color: AppColors.mute)
                        .copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch.adaptive(
              value: profile.sharedVibesOnly,
              activeTrackColor: AppColors.green,
              onChanged: (value) => context
                  .read<ProfileBloc>()
                  .add(ApproachFiltersUpdated(sharedVibesOnly: value)),
            ),
          ],
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: () => context.go(AppRoutes.activities),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Host an activity',
              style: AppTypography.body(color: AppColors.ink)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => NotificationSettingsSheet.show(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Notifications',
              style: AppTypography.body(color: AppColors.ink)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => context.push(
            AppRoutes.blockedMembers,
            extra: context.read<ProfileBloc>(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Blocked members',
              style: AppTypography.body(color: AppColors.ink)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),

        // Your Activities Section
        const SizedBox(height: 22),
        Text(
          'Your activities',
          style: AppTypography.body(color: AppColors.ink)
              .copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        if (profile.hostedActivities.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...profile.hostedActivities.map(
            (a) => Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('${a.title} · ${a.status}'),
                  onTap: () => context.push('/activities/${a.id}'),
                ),
                const Divider(color: AppColors.line, height: 1),
              ],
            ),
          ),
        ],

        // Account Actions
        const SizedBox(height: 28),
        AppButton(
          label: 'Sign out',
          variant: AppButtonVariant.ghost,
          onPressed: () =>
              context.read<ProfileBloc>().add(const SignOutRequested()),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          width: double.infinity,
          child: TextButton(
            onPressed: () => _showDeleteSheet(context),
            child: Text(
              'Delete account',
              style: AppTypography.button(
                color: const Color(0xFFDC2626),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _copyText(
    BuildContext context,
    String text,
    String message,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _showDeleteSheet(BuildContext context) {
    final bloc = context.read<ProfileBloc>();
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.5 +
            MediaQuery.viewInsetsOf(context).bottom,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DeleteAccountSheet(bloc: bloc),
    );
  }
}

class _AgeDropdownPill<T> extends StatelessWidget {
  const _AgeDropdownPill({
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
  });

  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          icon: const Icon(
            CupertinoIcons.chevron_down,
            size: 14,
            color: AppColors.ink,
          ),
          style: AppTypography.body(color: AppColors.ink).copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(labelBuilder(item)),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _DeleteAccountSheet extends StatefulWidget {
  const _DeleteAccountSheet({required this.bloc});

  final ProfileBloc bloc;

  @override
  State<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<_DeleteAccountSheet> {
  final _controller = TextEditingController();
  bool _canDelete = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + bottomInset),
      child: ResponsiveContainer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delete account?',
              style: AppTypography.pageTitle(
                fontSize: 30,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Your profile, conversations and hosted activities will be permanently removed. Type DELETE to confirm.',
              style: AppTypography.body(color: AppColors.mute)
                  .copyWith(fontSize: 14),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _controller,
              hintText: 'Type DELETE',
              textCapitalization: TextCapitalization.characters,
              onChanged: (v) =>
                  setState(() => _canDelete = v.trim() == 'DELETE'),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Permanently delete',
              onPressed: _canDelete
                  ? () {
                      Navigator.of(context).pop();
                      widget.bloc
                          .add(DeleteAccountConfirmed(_controller.text));
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/activities/presentation/bloc/activities_bloc.dart';
import '../../features/activities/presentation/bloc/activities_event.dart';
import '../../features/activities/presentation/pages/activities_page.dart';
import '../../features/activities/presentation/pages/activity_detail_page.dart';
import '../../features/activities/presentation/pages/activity_guests_page.dart';
import '../../features/activities/presentation/pages/host_activity_page.dart';
import '../../features/auth_onboarding/presentation/bloc/auth_onboarding_bloc.dart';
import '../../features/auth_onboarding/presentation/pages/blocked_account_page.dart';
import '../../features/auth_onboarding/presentation/pages/invite_code_page.dart';
import '../../features/auth_onboarding/presentation/pages/location_permission_page.dart';
import '../../features/auth_onboarding/presentation/pages/profile_setup_page.dart';
import '../../features/auth_onboarding/presentation/pages/sign_in_page.dart';
import '../../features/auth_onboarding/presentation/pages/splash_page.dart';
import '../../features/auth_onboarding/presentation/pages/welcome_page.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';
import '../../features/chat/presentation/bloc/chat_event.dart';
import '../../features/chat/presentation/pages/chat_detail_page.dart';
import '../../features/chat/presentation/pages/chats_page.dart';
import '../../features/nearby/presentation/pages/home_page.dart';
import '../../features/nearby/presentation/pages/member_mini_profile_page.dart';
import '../../features/nearby/presentation/pages/scan_page.dart';
import '../../features/nearby/presentation/pages/scan_results_page.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/bloc/profile_event.dart';
import '../../features/profile/presentation/pages/blocked_members_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/safety_report_page.dart';
import '../../features/waves/presentation/bloc/waves_bloc.dart';
import '../../features/waves/presentation/bloc/waves_event.dart';
import '../../features/waves/presentation/pages/connection_status_page.dart';
import '../../features/waves/presentation/pages/incoming_waves_page.dart';
import '../../shared/widgets/app_bottom_nav_shell.dart';
import '../di/injection_container.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_routes.dart';

/// Central GoRouter configuration with 5-tab StatefulShellRoute and feature routes.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static GoRouter createRouter({
    String initialLocation = AppRoutes.splash,
  }) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: initialLocation,
      routes: [
        // Auth & Onboarding flow sharing one AuthOnboardingBloc
        ShellRoute(
          builder: (context, state, child) => BlocProvider<AuthOnboardingBloc>(
            create: (_) => sl<AuthOnboardingBloc>(),
            child: child,
          ),
          routes: [
            GoRoute(
              path: AppRoutes.splash,
              name: 'splash',
              builder: (context, state) => const SplashPage(),
            ),
            GoRoute(
              path: AppRoutes.welcome,
              name: 'welcome',
              builder: (context, state) => const WelcomePage(),
            ),
            GoRoute(
              path: AppRoutes.signIn,
              name: 'signIn',
              builder: (context, state) => const SignInPage(),
            ),
            GoRoute(
              path: AppRoutes.inviteCode,
              name: 'inviteCode',
              builder: (context, state) => const InviteCodePage(),
            ),
            GoRoute(
              path: AppRoutes.signUp,
              name: 'signUp',
              builder: (context, state) => const SignInPage(isSignUp: true),
            ),
            GoRoute(
              path: AppRoutes.profileSetup,
              name: 'profileSetup',
              builder: (context, state) => const ProfileSetupPage(),
            ),
            GoRoute(
              path: AppRoutes.locationPermission,
              name: 'locationPermission',
              builder: (context, state) => const LocationPermissionPage(),
            ),
            GoRoute(
              path: AppRoutes.accountBlocked,
              name: 'accountBlocked',
              builder: (context, state) => BlockedAccountPage(
                message: state.extra as String?,
              ),
            ),
          ],
        ),

        // Main 5-Tab Shell
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppBottomNavShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.nearby,
                  name: 'nearby',
                  builder: (context, state) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.scan,
                  name: 'scan',
                  builder: (context, state) => const ScanPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.activities,
                  name: 'activities',
                  builder: (context, state) => BlocProvider<ActivitiesBloc>(
                    create: (_) =>
                        sl<ActivitiesBloc>()..add(const ActivitiesRequested()),
                    child: const ActivitiesPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.chats,
                  name: 'chats',
                  builder: (context, state) => BlocProvider<ChatBloc>(
                    create: (_) =>
                        sl<ChatBloc>()..add(const ChatsRequested()),
                    child: const ChatsPage(),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profile,
                  name: 'profile',
                  builder: (context, state) => BlocProvider<ProfileBloc>(
                    create: (_) =>
                        sl<ProfileBloc>()..add(const ProfileLoadedRequested()),
                    child: const ProfilePage(),
                  ),
                ),
              ],
            ),
          ],
        ),

        // Full-screen / detail routes outside bottom tabs
        GoRoute(
          path: AppRoutes.scanResults,
          name: 'scanResults',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const ScanResultsPage(),
        ),
        GoRoute(
          path: AppRoutes.memberProfile,
          name: 'memberProfile',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => MemberMiniProfilePage(
            memberId: state.pathParameters['id'] ?? 'm1',
          ),
        ),
        GoRoute(
          path: AppRoutes.waveSent,
          name: 'waveSent',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            return ConnectionStatusPage(
              isSent: true,
              memberName: extra?['memberName'] as String?,
              initials: extra?['initials'] as String?,
              gradientIndex: (extra?['gradientIndex'] as int?) ?? 0,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.incomingWaves,
          name: 'incomingWaves',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => BlocProvider<WavesBloc>(
            create: (_) =>
                sl<WavesBloc>()..add(const IncomingWavesRequested()),
            child: const IncomingWavesPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.connected,
          name: 'connected',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            return ConnectionStatusPage(
              isSent: false,
              memberName: extra?['memberName'] as String?,
              chatId: extra?['chatId'] as String?,
              initials: extra?['initials'] as String?,
              gradientIndex: (extra?['gradientIndex'] as int?) ?? 0,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.chatDetail,
          name: 'chatDetail',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final chatId = state.pathParameters['id'] ?? 'c1';
            return BlocProvider<ChatBloc>(
              create: (_) =>
                  sl<ChatBloc>()..add(ChatThreadRequested(chatId)),
              child: ChatDetailPage(chatId: chatId),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.hostActivity,
          name: 'hostActivity',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => BlocProvider<ActivitiesBloc>(
            create: (_) => sl<ActivitiesBloc>(),
            child: const HostActivityPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.activityDetail,
          name: 'activityDetail',
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'] ?? 'a1';
            return CustomTransitionPage(
              key: state.pageKey,
              barrierColor: AppColors.darkBackground,
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) =>
                      FadeTransition(opacity: animation, child: child),
              child: BlocProvider<ActivitiesBloc>(
                create: (_) =>
                    sl<ActivitiesBloc>()..add(ActivityDetailRequested(id)),
                child: ActivityDetailPage(activityId: id),
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.editActivity,
          name: 'editActivity',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? 'a1';
            return BlocProvider<ActivitiesBloc>(
              create: (_) =>
                  sl<ActivitiesBloc>()..add(ActivityDetailRequested(id)),
              child: HostActivityPage(existingActivityId: id),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.activityGuests,
          name: 'activityGuests',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? 'a1';
            return BlocProvider<ActivitiesBloc>(
              create: (_) =>
                  sl<ActivitiesBloc>()..add(ActivityDetailRequested(id)),
              child: ActivityGuestsPage(activityId: id),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: 'settings',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const _RoutePlaceholder(
            title: 'Settings',
            subtitle: 'Notifications, privacy & account',
          ),
        ),
        GoRoute(
          path: AppRoutes.blockedMembers,
          name: 'blockedMembers',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final existingBloc = state.extra as ProfileBloc?;
            if (existingBloc != null) {
              return BlocProvider<ProfileBloc>.value(
                value: existingBloc,
                child: const BlockedMembersPage(),
              );
            }
            return BlocProvider<ProfileBloc>(
              create: (_) =>
                  sl<ProfileBloc>()..add(const ProfileLoadedRequested()),
              child: const BlockedMembersPage(),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.safetyReport,
          name: 'safetyReport',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>?;
            return SafetyReportPage(
              memberId: extra?['memberId'] as String?,
              memberName: (extra?['memberName'] as String?) ?? 'this member',
            );
          },
        ),
      ],
    );
  }
}

class _RoutePlaceholder extends StatelessWidget {
  const _RoutePlaceholder({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTypography.pageTitle(color: AppColors.ink)),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(color: AppColors.mute),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../../features/activities/data/datasources/activities_mock_datasource.dart';
import '../../features/activities/data/datasources/activities_remote_datasource.dart';
import '../../features/activities/data/repositories/activities_repository_impl.dart';
import '../../features/activities/domain/repositories/activities_repository.dart';
import '../../features/activities/domain/usecases/cancel_activity_usecase.dart';
import '../../features/activities/domain/usecases/get_activities_usecase.dart';
import '../../features/activities/domain/usecases/get_activity_detail_usecase.dart';
import '../../features/activities/domain/usecases/host_activity_usecase.dart';
import '../../features/activities/domain/usecases/respond_to_guest_usecase.dart';
import '../../features/activities/domain/usecases/toggle_rsvp_usecase.dart';
import '../../features/activities/presentation/bloc/activities_bloc.dart';
import '../../features/auth_onboarding/data/datasources/auth_onboarding_mock_datasource.dart';
import '../../features/auth_onboarding/data/datasources/auth_onboarding_remote_datasource.dart';
import '../../features/auth_onboarding/data/datasources/firebase_auth_gateway.dart';
import '../../features/auth_onboarding/data/repositories/auth_onboarding_repository_impl.dart';
import '../../features/auth_onboarding/domain/repositories/auth_onboarding_repository.dart';
import '../../features/auth_onboarding/domain/usecases/redeem_invite_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/request_location_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/restore_session_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/save_profile_setup_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/send_email_code_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/sign_in_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/sign_up_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/upload_profile_photo_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/verify_email_code_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/verify_email_link_usecase.dart';
import '../../features/auth_onboarding/presentation/bloc/auth_onboarding_bloc.dart';
import '../../features/chat/data/datasources/chat_mock_datasource.dart';
import '../../features/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/get_chat_thread_usecase.dart';
import '../../features/chat/domain/usecases/get_chats_usecase.dart';
import '../../features/chat/domain/usecases/send_chat_message_usecase.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';
import '../../features/nearby/data/datasources/live_remote_datasource.dart';
import '../../features/nearby/data/datasources/nearby_mock_datasource.dart';
import '../../features/nearby/data/repositories/nearby_repository_impl.dart';
import '../../features/nearby/domain/repositories/nearby_repository.dart';
import '../../features/nearby/domain/usecases/get_home_discovery_usecase.dart';
import '../../features/nearby/domain/usecases/get_member_profile_usecase.dart';
import '../../features/nearby/domain/usecases/get_nearby_members_usecase.dart';
import '../../features/nearby/domain/usecases/send_approach_usecase.dart';
import '../../features/nearby/presentation/bloc/nearby_bloc.dart';
import '../../features/profile/data/datasources/notifications_remote_datasource.dart';
import '../../features/profile/data/datasources/profile_mock_datasource.dart';
import '../../features/profile/data/datasources/profile_remote_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/delete_account_usecase.dart';
import '../../features/profile/domain/usecases/get_profile_usecase.dart';
import '../../features/profile/domain/usecases/sign_out_usecase.dart';
import '../../features/profile/domain/usecases/toggle_ghost_mode_usecase.dart';
import '../../features/profile/domain/usecases/toggle_online_all_day_usecase.dart';
import '../../features/profile/domain/usecases/unblock_member_usecase.dart';
import '../../features/profile/domain/usecases/update_approach_filters_usecase.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/waves/data/datasources/waves_mock_datasource.dart';
import '../../features/waves/data/datasources/waves_remote_datasource.dart';
import '../../features/waves/data/repositories/waves_repository_impl.dart';
import '../../features/waves/domain/repositories/waves_repository.dart';
import '../../features/waves/domain/usecases/get_incoming_waves_usecase.dart';
import '../../features/waves/domain/usecases/respond_to_wave_usecase.dart';
import '../../features/waves/presentation/bloc/waves_bloc.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../network/app_config_remote_datasource.dart';
import '../network/badge_counts_service.dart';
import '../network/live_location_tracker.dart';
import '../network/realtime_events_service.dart';
import '../network/token_provider.dart';

final sl = GetIt.instance;

/// Registers core services, repositories, use cases, and BLoCs.
Future<void> initDependencies({required AppConfig config}) async {
  if (!sl.isRegistered<AppConfig>()) {
    sl.registerSingleton<AppConfig>(config);
  }

  _registerNetwork(config);
  _registerAuthOnboarding(config);
  _registerNearby(config);
  _registerProfile(config);
  _registerWaves(config);
  _registerChat(config);
  _registerActivities(config);
}

void _registerNetwork(AppConfig config) {
  if (sl.isRegistered<ApiClient>()) return;

  sl
    ..registerLazySingleton<Dio>(
      () => Dio(
        BaseOptions(
          baseUrl: config.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      ),
    )
    ..registerLazySingleton<TokenProvider>(
      () => config.isLocalAuth ? LocalTokenProvider() : FirebaseTokenProvider(),
    )
    ..registerLazySingleton<RealtimeEventsService>(
      () => RealtimeEventsService(config: config, tokenProvider: sl()),
    )
    ..registerLazySingleton<BadgeCountsService>(
      () => BadgeCountsService(
        config: config,
        chatRemoteDataSource: sl(),
        wavesRemoteDataSource: sl(),
        realtimeEventsService: sl(),
      ),
    )
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(dio: sl(), tokenProvider: sl()),
    )
    ..registerLazySingleton<AppConfigRemoteDataSource>(
      () => AppConfigRemoteDataSource(sl()),
    )
    ..registerLazySingleton<LiveRemoteDataSource>(
      () => LiveRemoteDataSource(sl()),
    )
    ..registerLazySingleton<LiveLocationTracker>(
      () => LiveLocationTracker(
        config: config,
        liveRemoteDataSource: sl(),
      ),
    )
    ..registerLazySingleton<WavesRemoteDataSource>(
      () => WavesRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ChatRemoteDataSource>(
      () => ChatRemoteDataSource(sl()),
    )
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => NotificationsRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ActivitiesRemoteDataSource>(
      () => ActivitiesRemoteDataSource(sl()),
    )
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSource(sl()),
    );
}

void _registerAuthOnboarding(AppConfig config) {
  if (sl.isRegistered<AuthOnboardingBloc>()) return;

  sl
    ..registerLazySingleton<AuthOnboardingMockDataSource>(
      AuthOnboardingMockDataSource.new,
    )
    ..registerLazySingleton<FirebaseAuthGateway>(FirebaseAuthGatewayImpl.new)
    ..registerLazySingleton<AuthOnboardingRemoteDataSource>(
      () => AuthOnboardingRemoteDataSource(
        apiClient: sl(),
        authGateway: sl(),
        isLocalAuth: config.isLocalAuth,
        onLocalTokenReceived: (token) {
          final provider = sl<TokenProvider>();
          if (provider is LocalTokenProvider) {
            provider.setToken(token);
          }
        },
      ),
    )
    ..registerLazySingleton<AuthOnboardingRepository>(
      () => AuthOnboardingRepositoryImpl(
        sl(),
        remoteDataSource: sl(),
        useMockData: config.useMockData,
      ),
    )
    ..registerLazySingleton(() => SignInUseCase(sl()))
    ..registerLazySingleton(() => SendEmailCodeUseCase(sl()))
    ..registerLazySingleton(() => VerifyEmailCodeUseCase(sl()))
    ..registerLazySingleton(() => VerifyEmailLinkUseCase(sl()))
    ..registerLazySingleton(() => RestoreSessionUseCase(sl()))
    ..registerLazySingleton(() => SignUpUseCase(sl()))
    ..registerLazySingleton(() => RedeemInviteUseCase(sl()))
    ..registerLazySingleton(() => SaveProfileSetupUseCase(sl()))
    ..registerLazySingleton(() => UploadProfilePhotoUseCase(sl()))
    ..registerLazySingleton(() => RequestLocationUseCase(sl()))
    ..registerFactory(
      () => AuthOnboardingBloc(
        signInUseCase: sl(),
        sendEmailCodeUseCase: sl(),
        verifyEmailCodeUseCase: sl(),
        verifyEmailLinkUseCase: sl(),
        restoreSessionUseCase: sl(),
        signUpUseCase: sl(),
        redeemInviteUseCase: sl(),
        saveProfileSetupUseCase: sl(),
        uploadProfilePhotoUseCase: sl(),
        requestLocationUseCase: sl(),
        repository: sl(),
      ),
    );
}

void _registerNearby(AppConfig config) {
  if (sl.isRegistered<NearbyBloc>()) return;

  sl
    ..registerLazySingleton<NearbyMockDataSource>(NearbyMockDataSource.new)
    ..registerLazySingleton<NearbyRepository>(
      () => NearbyRepositoryImpl(
        sl(),
        liveRemoteDataSource: sl(),
        wavesRemoteDataSource: sl(),
        activitiesRemoteDataSource: sl(),
        useMockData: config.useMockData,
      ),
    )
    ..registerLazySingleton(() => GetHomeDiscoveryUseCase(sl()))
    ..registerLazySingleton(() => GetNearbyMembersUseCase(sl()))
    ..registerLazySingleton(() => GetMemberProfileUseCase(sl()))
    ..registerLazySingleton(() => SendApproachUseCase(sl()))
    ..registerFactory(
      () => NearbyBloc(
        getHomeDiscoveryUseCase: sl(),
        getNearbyMembersUseCase: sl(),
        sendApproachUseCase: sl(),
      ),
    );
}

void _registerProfile(AppConfig config) {
  if (sl.isRegistered<ProfileBloc>()) return;

  sl
    ..registerLazySingleton<ProfileMockDataSource>(
      ProfileMockDataSource.new,
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(
        sl(),
        remoteDataSource: sl(),
        profileRemoteDataSource: sl(),
        tokenProvider: sl(),
        useMockData: config.useMockData,
      ),
    )
    ..registerLazySingleton(() => GetProfileUseCase(sl()))
    ..registerLazySingleton(() => ToggleOnlineAllDayUseCase(sl()))
    ..registerLazySingleton(() => ToggleGhostModeUseCase(sl()))
    ..registerLazySingleton(() => UpdateApproachFiltersUseCase(sl()))
    ..registerLazySingleton(() => UnblockMemberUseCase(sl()))
    ..registerLazySingleton(() => SignOutUseCase(sl()))
    ..registerLazySingleton(() => DeleteAccountUseCase(sl()))
    ..registerFactory(
      () => ProfileBloc(
        getProfileUseCase: sl(),
        toggleOnlineAllDayUseCase: sl(),
        toggleGhostModeUseCase: sl(),
        updateApproachFiltersUseCase: sl(),
        unblockMemberUseCase: sl(),
        signOutUseCase: sl(),
        deleteAccountUseCase: sl(),
      ),
    );
}

void _registerWaves(AppConfig config) {
  if (sl.isRegistered<WavesBloc>()) return;

  sl
    ..registerLazySingleton<WavesMockDataSource>(WavesMockDataSource.new)
    ..registerLazySingleton<WavesRepository>(
      () => WavesRepositoryImpl(
        sl(),
        remoteDataSource: sl(),
        useMockData: config.useMockData,
      ),
    )
    ..registerLazySingleton(() => GetIncomingWavesUseCase(sl()))
    ..registerLazySingleton(() => RespondToWaveUseCase(sl()))
    ..registerFactory(
      () => WavesBloc(
        getIncomingWaves: sl(),
        respondToWave: sl(),
      ),
    );
}

void _registerChat(AppConfig config) {
  if (sl.isRegistered<ChatBloc>()) return;

  sl
    ..registerLazySingleton<ChatMockDataSource>(ChatMockDataSource.new)
    ..registerLazySingleton<ChatRepository>(
      () => ChatRepositoryImpl(
        sl(),
        remoteDataSource: sl(),
        authRemoteDataSource: sl(),
        useMockData: config.useMockData,
      ),
    )
    ..registerLazySingleton(() => GetChatsUseCase(sl()))
    ..registerLazySingleton(() => GetChatThreadUseCase(sl()))
    ..registerLazySingleton(() => SendChatMessageUseCase(sl()))
    ..registerFactory(
      () => ChatBloc(
        getChats: sl(),
        getChatThread: sl(),
        sendMessage: sl(),
      ),
    );
}

void _registerActivities(AppConfig config) {
  if (sl.isRegistered<ActivitiesBloc>()) return;

  sl
    ..registerLazySingleton<ActivitiesMockDataSource>(
      ActivitiesMockDataSource.new,
    )
    ..registerLazySingleton<ActivitiesRepository>(
      () => ActivitiesRepositoryImpl(
        sl(),
        remoteDataSource: sl(),
        useMockData: config.useMockData,
      ),
    )
    ..registerLazySingleton(() => GetActivitiesUseCase(sl()))
    ..registerLazySingleton(() => GetActivityDetailUseCase(sl()))
    ..registerLazySingleton(() => ToggleRsvpUseCase(sl()))
    ..registerLazySingleton(() => HostActivityUseCase(sl()))
    ..registerLazySingleton(() => CancelActivityUseCase(sl()))
    ..registerLazySingleton(() => RespondToGuestUseCase(sl()))
    ..registerFactory(
      () => ActivitiesBloc(
        getActivities: sl(),
        getActivityDetail: sl(),
        toggleRsvp: sl(),
        hostActivity: sl(),
        cancelActivity: sl(),
        respondToGuest: sl(),
      ),
    );
}

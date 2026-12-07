import 'package:get_it/get_it.dart';

import '../../features/auth_onboarding/data/datasources/auth_onboarding_mock_datasource.dart';
import '../../features/auth_onboarding/data/repositories/auth_onboarding_repository_impl.dart';
import '../../features/auth_onboarding/domain/repositories/auth_onboarding_repository.dart';
import '../../features/auth_onboarding/domain/usecases/redeem_invite_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/request_location_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/save_profile_setup_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/send_email_code_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/sign_in_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/sign_up_usecase.dart';
import '../../features/auth_onboarding/domain/usecases/verify_email_code_usecase.dart';
import '../../features/auth_onboarding/presentation/bloc/auth_onboarding_bloc.dart';
import '../config/app_config.dart';

final sl = GetIt.instance;

/// Registers core services, repositories, use cases, and BLoCs.
Future<void> initDependencies({required AppConfig config}) async {
  if (!sl.isRegistered<AppConfig>()) {
    sl.registerSingleton<AppConfig>(config);
  }

  _registerAuthOnboarding();
}

void _registerAuthOnboarding() {
  if (sl.isRegistered<AuthOnboardingBloc>()) return;

  sl
    ..registerLazySingleton<AuthOnboardingMockDataSource>(
      AuthOnboardingMockDataSource.new,
    )
    ..registerLazySingleton<AuthOnboardingRepository>(
      () => AuthOnboardingRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => SignInUseCase(sl()))
    ..registerLazySingleton(() => SendEmailCodeUseCase(sl()))
    ..registerLazySingleton(() => VerifyEmailCodeUseCase(sl()))
    ..registerLazySingleton(() => SignUpUseCase(sl()))
    ..registerLazySingleton(() => RedeemInviteUseCase(sl()))
    ..registerLazySingleton(() => SaveProfileSetupUseCase(sl()))
    ..registerLazySingleton(() => RequestLocationUseCase(sl()))
    ..registerFactory(
      () => AuthOnboardingBloc(
        signInUseCase: sl(),
        sendEmailCodeUseCase: sl(),
        verifyEmailCodeUseCase: sl(),
        signUpUseCase: sl(),
        redeemInviteUseCase: sl(),
        saveProfileSetupUseCase: sl(),
        requestLocationUseCase: sl(),
      ),
    );
}

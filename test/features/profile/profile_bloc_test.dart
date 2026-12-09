import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/features/profile/data/datasources/profile_mock_datasource.dart';
import 'package:approachable/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:approachable/features/profile/domain/usecases/delete_account_usecase.dart';
import 'package:approachable/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:approachable/features/profile/domain/usecases/sign_out_usecase.dart';
import 'package:approachable/features/profile/domain/usecases/toggle_ghost_mode_usecase.dart';
import 'package:approachable/features/profile/domain/usecases/toggle_online_all_day_usecase.dart';
import 'package:approachable/features/profile/domain/usecases/unblock_member_usecase.dart';
import 'package:approachable/features/profile/domain/usecases/update_approach_filters_usecase.dart';
import 'package:approachable/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:approachable/features/profile/presentation/bloc/profile_event.dart';
import 'package:approachable/features/profile/presentation/bloc/profile_state.dart';

void main() {
  late ProfileBloc bloc;

  setUp(() {
    final repo = ProfileRepositoryImpl(ProfileMockDataSource());
    bloc = ProfileBloc(
      getProfileUseCase: GetProfileUseCase(repo),
      toggleOnlineAllDayUseCase: ToggleOnlineAllDayUseCase(repo),
      toggleGhostModeUseCase: ToggleGhostModeUseCase(repo),
      updateApproachFiltersUseCase: UpdateApproachFiltersUseCase(repo),
      unblockMemberUseCase: UnblockMemberUseCase(repo),
      signOutUseCase: SignOutUseCase(repo),
      deleteAccountUseCase: DeleteAccountUseCase(repo),
    );
  });

  tearDown(() => bloc.close());

  blocTest<ProfileBloc, ProfileState>(
    'emits [ProfileLoading, ProfileLoaded] when ProfileLoadedRequested is added',
    build: () => bloc,
    act: (b) => b.add(const ProfileLoadedRequested()),
    wait: const Duration(milliseconds: 250),
    expect: () => [
      const ProfileLoading(),
      isA<ProfileLoaded>().having((s) => s.profile.name, 'name', 'Emily'),
    ],
  );

  blocTest<ProfileBloc, ProfileState>(
    'toggles Ghost Mode cleanly',
    build: () => bloc,
    act: (b) => b.add(const GhostModeToggled(true)),
    expect: () => [
      isA<ProfileLoaded>().having((s) => s.profile.ghostMode, 'ghostMode', isTrue),
    ],
  );

  blocTest<ProfileBloc, ProfileState>(
    'emits ProfileError when DeleteAccountConfirmed is not DELETE',
    build: () => bloc,
    act: (b) => b.add(const DeleteAccountConfirmed('wrong')),
    expect: () => [
      const ProfileError('Type DELETE to permanently remove your account.'),
    ],
  );
}

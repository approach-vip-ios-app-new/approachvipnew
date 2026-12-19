import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/delete_account_usecase.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import '../../domain/usecases/toggle_ghost_mode_usecase.dart';
import '../../domain/usecases/toggle_online_all_day_usecase.dart';
import '../../domain/usecases/unblock_member_usecase.dart';
import '../../domain/usecases/update_approach_filters_usecase.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({
    required this._getProfileUseCase,
    required this._toggleOnlineAllDayUseCase,
    required this._toggleGhostModeUseCase,
    required this._updateApproachFiltersUseCase,
    required this._unblockMemberUseCase,
    required this._signOutUseCase,
    required this._deleteAccountUseCase,
  }) : super(const ProfileInitial()) {
    on<ProfileLoadedRequested>(_onLoaded);
    on<OnlineAllDayToggled>(_onOnlineAllDayToggled);
    on<GhostModeToggled>(_onGhostModeToggled);
    on<ApproachFiltersUpdated>(_onApproachFiltersUpdated);
    on<MemberUnblocked>(_onMemberUnblocked);
    on<SignOutRequested>(_onSignOutRequested);
    on<DeleteAccountConfirmed>(_onDeleteAccountConfirmed);
  }

  final GetProfileUseCase _getProfileUseCase;
  final ToggleOnlineAllDayUseCase _toggleOnlineAllDayUseCase;
  final ToggleGhostModeUseCase _toggleGhostModeUseCase;
  final UpdateApproachFiltersUseCase _updateApproachFiltersUseCase;
  final UnblockMemberUseCase _unblockMemberUseCase;
  final SignOutUseCase _signOutUseCase;
  final DeleteAccountUseCase _deleteAccountUseCase;

  Future<void> _onLoaded(
    ProfileLoadedRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());
    final result = await _getProfileUseCase(const NoParams());
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileLoaded(profile)),
    );
  }

  Future<void> _onOnlineAllDayToggled(
    OnlineAllDayToggled event,
    Emitter<ProfileState> emit,
  ) async {
    final prev = state;
    final result = await _toggleOnlineAllDayUseCase(event.enabled);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) {
        if (prev is ProfileLoaded) {
          emit(ProfileLoaded(prev.profile.copyWith(onlineAllDay: event.enabled)));
        } else {
          emit(ProfileLoaded(profile));
        }
      },
    );
  }

  Future<void> _onGhostModeToggled(
    GhostModeToggled event,
    Emitter<ProfileState> emit,
  ) async {
    final prev = state;
    final result = await _toggleGhostModeUseCase(event.enabled);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) {
        if (prev is ProfileLoaded) {
          emit(ProfileLoaded(prev.profile.copyWith(ghostMode: event.enabled)));
        } else {
          emit(ProfileLoaded(profile));
        }
      },
    );
  }

  Future<void> _onApproachFiltersUpdated(
    ApproachFiltersUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    final prev = state;
    final result = await _updateApproachFiltersUseCase(
      UpdateApproachFiltersParams(
        minAge: event.minAge,
        maxAge: event.maxAge,
        clearMaxAge: event.clearMaxAge,
        sharedVibesOnly: event.sharedVibesOnly,
      ),
    );
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) {
        if (prev is ProfileLoaded) {
          emit(
            ProfileLoaded(
              prev.profile.copyWith(
                minAge: event.minAge,
                maxAge: event.maxAge,
                clearMaxAge: event.clearMaxAge,
                sharedVibesOnly: event.sharedVibesOnly,
              ),
            ),
          );
        } else {
          emit(ProfileLoaded(profile));
        }
      },
    );
  }

  Future<void> _onMemberUnblocked(
    MemberUnblocked event,
    Emitter<ProfileState> emit,
  ) async {
    final result = await _unblockMemberUseCase(event.userId);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (profile) => emit(ProfileLoaded(profile)),
    );
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final result = await _signOutUseCase(const NoParams());
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (_) => emit(const ProfileSignedOut()),
    );
  }

  Future<void> _onDeleteAccountConfirmed(
    DeleteAccountConfirmed event,
    Emitter<ProfileState> emit,
  ) async {
    final result = await _deleteAccountUseCase(event.confirmation);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (_) => emit(const ProfileSignedOut()),
    );
  }
}

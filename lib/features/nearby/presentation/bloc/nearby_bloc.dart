import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_home_discovery_usecase.dart';
import '../../domain/usecases/get_nearby_members_usecase.dart';
import '../../domain/usecases/send_approach_usecase.dart';
import 'nearby_event.dart';
import 'nearby_state.dart';

class NearbyBloc extends Bloc<NearbyEvent, NearbyState> {
  NearbyBloc({
    required this._getHomeDiscoveryUseCase,
    required this._getNearbyMembersUseCase,
    required this._sendApproachUseCase,
  }) : super(const NearbyInitial()) {
    on<HomeDiscoveryRequested>(_onHomeDiscoveryRequested);
    on<HomeCitySelected>(_onCitySelected);
    on<HomeCategorySelected>(_onCategorySelected);
    on<HomeDateSelected>(_onDateSelected);
    on<HomeSearchChanged>(_onSearchChanged);
    on<NearbyMembersRequested>(_onNearbyMembersRequested);
    on<NearbyGhostModeToggled>(_onGhostModeToggled);
    on<ApproachSent>(_onApproachSent);
  }

  final GetHomeDiscoveryUseCase _getHomeDiscoveryUseCase;
  final GetNearbyMembersUseCase _getNearbyMembersUseCase;
  final SendApproachUseCase _sendApproachUseCase;

  NearbyLoaded get _currentLoaded => switch (state) {
        NearbyLoaded s => s,
        _ => const NearbyLoaded(),
      };

  Future<void> _onHomeDiscoveryRequested(
    HomeDiscoveryRequested event,
    Emitter<NearbyState> emit,
  ) async {
    final prev = _currentLoaded;
    if (prev.discovery == null) emit(const NearbyLoading());

    final discoveryRes = await _getHomeDiscoveryUseCase(const NoParams());
    final membersRes =
        await _getNearbyMembersUseCase(const GetNearbyMembersParams());

    discoveryRes.fold(
      (f) => emit(NearbyError(f.message)),
      (discovery) {
        final members = membersRes.fold(
          (_) => prev.members,
          (list) => list,
        );
        emit(
          prev.copyWith(discovery: discovery, members: members),
        );
      },
    );
  }

  void _onCitySelected(HomeCitySelected event, Emitter<NearbyState> emit) {
    emit(_currentLoaded.copyWith(selectedCity: event.city));
  }

  void _onCategorySelected(
    HomeCategorySelected event,
    Emitter<NearbyState> emit,
  ) {
    final current = _currentLoaded;
    final toggleOff =
        event.category == null || current.selectedCategory == event.category;
    emit(
      current.copyWith(
        selectedCategory: toggleOff ? null : event.category,
        clearCategory: toggleOff,
      ),
    );
  }

  void _onSearchChanged(HomeSearchChanged event, Emitter<NearbyState> emit) {
    emit(_currentLoaded.copyWith(searchQuery: event.query));
  }

  void _onDateSelected(HomeDateSelected event, Emitter<NearbyState> emit) {
    emit(
      _currentLoaded.copyWith(
        selectedDate: event.date,
        clearDate: event.date == null,
      ),
    );
  }

  Future<void> _onNearbyMembersRequested(
    NearbyMembersRequested event,
    Emitter<NearbyState> emit,
  ) async {
    final prev = _currentLoaded;
    final res = await _getNearbyMembersUseCase(
      GetNearbyMembersParams(
        radiusMiles: event.radiusMiles,
        reason: event.reason,
      ),
    );
    res.fold(
      (f) => emit(
        NearbyError(
          f.message,
          reason: f is ValidationFailure ? f.reason : null,
        ),
      ),
      (members) => emit(prev.copyWith(members: members)),
    );
  }

  void _onGhostModeToggled(
    NearbyGhostModeToggled event,
    Emitter<NearbyState> emit,
  ) {
    emit(_currentLoaded.copyWith(ghostMode: event.enabled));
  }

  Future<void> _onApproachSent(
    ApproachSent event,
    Emitter<NearbyState> emit,
  ) async {
    final prev = _currentLoaded;
    final res = await _sendApproachUseCase(
      SendApproachParams(memberId: event.memberId, note: event.note),
    );
    res.fold(
      (f) {
        emit(NearbyError(f.message));
        if (prev.members.isNotEmpty || prev.discovery != null) {
          emit(prev);
        }
      },
      (updated) {
        final updatedList = prev.members
            .map((m) => m.id == updated.id ? updated : m)
            .toList();
        emit(ApproachSentSuccess(updated));
        emit(prev.copyWith(members: updatedList));
      },
    );
  }
}

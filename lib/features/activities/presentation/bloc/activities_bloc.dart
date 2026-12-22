import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:approachable/core/usecases/usecase.dart';
import 'package:approachable/features/activities/domain/usecases/cancel_activity_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/get_activities_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/get_activity_detail_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/host_activity_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/respond_to_guest_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/toggle_rsvp_usecase.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_event.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_state.dart';

class ActivitiesBloc extends Bloc<ActivitiesEvent, ActivitiesState> {
  ActivitiesBloc({
    required this._getActivities,
    required this._getActivityDetail,
    required this._toggleRsvp,
    required this._hostActivity,
    required this._cancelActivity,
    required this._respondToGuest,
  }) : super(const ActivitiesInitial()) {
    on<ActivitiesRequested>(_onActivitiesRequested);
    on<ActivitiesCategoryChanged>(_onCategoryChanged);
    on<ActivitiesCityChanged>(_onCityChanged);
    on<ActivityDetailRequested>(_onActivityDetailRequested);
    on<ActivityRsvpToggled>(_onRsvpToggled);
    on<ActivityCancelled>(_onActivityCancelled);
    on<ActivityHosted>(_onActivityHosted);
    on<ActivityGuestResponded>(_onGuestResponded);
  }

  final GetActivitiesUseCase _getActivities;
  final GetActivityDetailUseCase _getActivityDetail;
  final ToggleRsvpUseCase _toggleRsvp;
  final HostActivityUseCase _hostActivity;
  final CancelActivityUseCase _cancelActivity;
  final RespondToGuestUseCase _respondToGuest;

  Future<void> _onActivitiesRequested(
    ActivitiesRequested event,
    Emitter<ActivitiesState> emit,
  ) async {
    final prev = state;
    if (prev is! ActivitiesLoaded) {
      emit(const ActivitiesLoading());
    }
    final result = await _getActivities(NoParams());
    result.fold(
      (failure) => emit(ActivitiesError(failure.message)),
      (bundle) => emit(
        ActivitiesLoaded(
          activities: bundle.activities,
          partnerSpots: bundle.partnerSpots,
          popularCafes: bundle.popularCafes,
          selectedCategory:
              prev is ActivitiesLoaded ? prev.selectedCategory : 'All',
          selectedCity:
              prev is ActivitiesLoaded ? prev.selectedCity : 'All cities',
        ),
      ),
    );
  }

  void _onCategoryChanged(
    ActivitiesCategoryChanged event,
    Emitter<ActivitiesState> emit,
  ) {
    final current = state;
    if (current is ActivitiesLoaded) {
      emit(current.copyWith(selectedCategory: event.category));
    }
  }

  void _onCityChanged(
    ActivitiesCityChanged event,
    Emitter<ActivitiesState> emit,
  ) {
    final current = state;
    if (current is ActivitiesLoaded) {
      emit(current.copyWith(selectedCity: event.city));
    }
  }

  Future<void> _onActivityDetailRequested(
    ActivityDetailRequested event,
    Emitter<ActivitiesState> emit,
  ) async {
    emit(const ActivitiesLoading());
    final result = await _getActivityDetail(event.activityId);
    result.fold(
      (failure) => emit(ActivitiesError(failure.message)),
      (activity) => emit(ActivityDetailLoaded(activity)),
    );
  }

  Future<void> _onRsvpToggled(
    ActivityRsvpToggled event,
    Emitter<ActivitiesState> emit,
  ) async {
    final result = await _toggleRsvp(
      ToggleRsvpParams(activityId: event.activityId, cancel: event.cancel),
    );
    result.fold(
      (failure) => emit(ActivitiesError(failure.message)),
      (activity) => emit(ActivityDetailLoaded(activity)),
    );
  }

  Future<void> _onActivityCancelled(
    ActivityCancelled event,
    Emitter<ActivitiesState> emit,
  ) async {
    final result = await _cancelActivity(event.activityId);
    result.fold(
      (failure) => emit(ActivitiesError(failure.message)),
      (activity) => emit(ActivityDetailLoaded(activity)),
    );
  }

  Future<void> _onActivityHosted(
    ActivityHosted event,
    Emitter<ActivitiesState> emit,
  ) async {
    emit(const ActivitiesLoading());
    final result = await _hostActivity(
      HostActivityParams(
        existingId: event.existingId,
        title: event.title,
        category: event.category,
        city: event.city,
        area: event.area,
        startsAt: event.startsAt,
        description: event.description,
        capacity: event.capacity,
        requiresApproval: event.requiresApproval,
        secretAddress: event.secretAddress,
        hostNotes: event.hostNotes,
        lat: event.lat,
        lng: event.lng,
        endsAt: event.endsAt,
        priceAmount: event.priceAmount,
        priceCurrency: event.priceCurrency,
        priceNote: event.priceNote,
        imagePath: event.imagePath,
        categoryId: event.categoryId,
      ),
    );
    result.fold(
      (failure) => emit(ActivitiesError(failure.message)),
      (activity) => emit(ActivityHostSaved(activity)),
    );
  }

  Future<void> _onGuestResponded(
    ActivityGuestResponded event,
    Emitter<ActivitiesState> emit,
  ) async {
    final result = await _respondToGuest(
      RespondToGuestParams(
        activityId: event.activityId,
        guestId: event.guestId,
        approve: event.approve,
      ),
    );
    result.fold(
      (failure) => emit(ActivitiesError(failure.message)),
      (activity) => emit(ActivityDetailLoaded(activity)),
    );
  }
}

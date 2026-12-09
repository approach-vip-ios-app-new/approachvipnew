import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/features/activities/data/datasources/activities_mock_datasource.dart';
import 'package:approachable/features/activities/data/repositories/activities_repository_impl.dart';
import 'package:approachable/features/activities/domain/entities/activity_item.dart';
import 'package:approachable/features/activities/domain/usecases/cancel_activity_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/get_activities_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/get_activity_detail_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/host_activity_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/respond_to_guest_usecase.dart';
import 'package:approachable/features/activities/domain/usecases/toggle_rsvp_usecase.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_bloc.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_event.dart';
import 'package:approachable/features/activities/presentation/bloc/activities_state.dart';

void main() {
  late ActivitiesBloc bloc;

  setUp(() {
    final dataSource = ActivitiesMockDataSource();
    final repo = ActivitiesRepositoryImpl(dataSource);
    bloc = ActivitiesBloc(
      getActivities: GetActivitiesUseCase(repo),
      getActivityDetail: GetActivityDetailUseCase(repo),
      toggleRsvp: ToggleRsvpUseCase(repo),
      hostActivity: HostActivityUseCase(repo),
      cancelActivity: CancelActivityUseCase(repo),
      respondToGuest: RespondToGuestUseCase(repo),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('loads activities and filters by city and category', () async {
    bloc.add(const ActivitiesRequested());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<ActivitiesLoading>(),
        isA<ActivitiesLoaded>()
            .having((s) => s.activities.isNotEmpty, 'has activities', true),
      ]),
    );

    bloc.add(const ActivitiesCityChanged('Los Angeles'));
    await expectLater(
      bloc.stream,
      emits(
        isA<ActivitiesLoaded>()
            .having((s) => s.selectedCity, 'city', 'Los Angeles')
            .having(
              (s) => s.filteredActivities.every((a) => a.city == 'Los Angeles'),
              'all in LA',
              true,
            ),
      ),
    );
  });

  test('toggles RSVP on an activity detail', () async {
    bloc.add(const ActivityDetailRequested('a1'));
    await bloc.stream.firstWhere((s) => s is ActivityDetailLoaded);

    bloc.add(const ActivityRsvpToggled(activityId: 'a1', cancel: false));
    await expectLater(
      bloc.stream,
      emits(
        isA<ActivityDetailLoaded>().having(
          (s) => s.activity.rsvpStatus,
          'rsvp requested',
          RsvpStatus.requested,
        ),
      ),
    );
  });

  test('hosts a new activity and emits ActivityHostSaved', () async {
    bloc.add(
      ActivityHosted(
        title: 'Rooftop Coffee',
        category: 'Free activities',
        city: 'Los Angeles',
        area: 'Downtown',
        startsAt: DateTime(2026, 12, 20, 10, 0),
        description: 'Morning coffee',
        capacity: 8,
        requiresApproval: true,
        secretAddress: '500 S Main St',
      ),
    );

    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<ActivitiesLoading>(),
        isA<ActivityHostSaved>()
            .having((s) => s.activity.title, 'title', 'Rooftop Coffee'),
      ]),
    );
  });
}

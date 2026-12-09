import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/features/nearby/data/datasources/nearby_mock_datasource.dart';
import 'package:approachable/features/nearby/data/repositories/nearby_repository_impl.dart';
import 'package:approachable/features/nearby/domain/usecases/get_home_discovery_usecase.dart';
import 'package:approachable/features/nearby/domain/usecases/get_nearby_members_usecase.dart';
import 'package:approachable/features/nearby/domain/usecases/send_approach_usecase.dart';
import 'package:approachable/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:approachable/features/nearby/presentation/bloc/nearby_event.dart';
import 'package:approachable/features/nearby/presentation/bloc/nearby_state.dart';

void main() {
  late NearbyBloc bloc;

  setUp(() {
    final repo = NearbyRepositoryImpl(NearbyMockDataSource());
    bloc = NearbyBloc(
      getHomeDiscoveryUseCase: GetHomeDiscoveryUseCase(repo),
      getNearbyMembersUseCase: GetNearbyMembersUseCase(repo),
      sendApproachUseCase: SendApproachUseCase(repo),
    );
  });

  tearDown(() => bloc.close());

  blocTest<NearbyBloc, NearbyState>(
    'emits [NearbyLoading, NearbyLoaded] when HomeDiscoveryRequested is added',
    build: () => bloc,
    act: (b) => b.add(const HomeDiscoveryRequested()),
    wait: const Duration(milliseconds: 400),
    expect: () => [
      const NearbyLoading(),
      isA<NearbyLoaded>()
          .having((s) => s.members.length, 'members', 5)
          .having((s) => s.discovery?.cities.length, 'cities', 7),
    ],
  );

  blocTest<NearbyBloc, NearbyState>(
    'updates selectedCity when HomeCitySelected is added',
    build: () => bloc,
    act: (b) => b.add(const HomeCitySelected('Miami')),
    expect: () => [
      isA<NearbyLoaded>().having((s) => s.selectedCity, 'city', 'Miami'),
    ],
  );

  blocTest<NearbyBloc, NearbyState>(
    'toggles ghostMode when NearbyGhostModeToggled is added',
    build: () => bloc,
    act: (b) => b.add(const NearbyGhostModeToggled(true)),
    expect: () => [
      isA<NearbyLoaded>().having((s) => s.ghostMode, 'ghostMode', isTrue),
    ],
  );
}

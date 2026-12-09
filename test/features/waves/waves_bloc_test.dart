import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/features/waves/data/datasources/waves_mock_datasource.dart';
import 'package:approachable/features/waves/data/repositories/waves_repository_impl.dart';
import 'package:approachable/features/waves/domain/usecases/get_incoming_waves_usecase.dart';
import 'package:approachable/features/waves/domain/usecases/respond_to_wave_usecase.dart';
import 'package:approachable/features/waves/presentation/bloc/waves_bloc.dart';
import 'package:approachable/features/waves/presentation/bloc/waves_event.dart';
import 'package:approachable/features/waves/presentation/bloc/waves_state.dart';

void main() {
  late WavesBloc bloc;
  late WavesMockDataSource dataSource;

  setUp(() {
    dataSource = WavesMockDataSource();
    final repo = WavesRepositoryImpl(dataSource);
    bloc = WavesBloc(
      getIncomingWaves: GetIncomingWavesUseCase(repo),
      respondToWave: RespondToWaveUseCase(repo),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('loads incoming waves on IncomingWavesRequested', () async {
    bloc.add(const IncomingWavesRequested());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<WavesLoading>(),
        isA<WavesLoaded>().having((s) => s.waves.isNotEmpty, 'has waves', true),
      ]),
    );
  });

  test('accepting a wave emits WaveAcceptedState and removes it from remaining',
      () async {
    bloc.add(const IncomingWavesRequested());
    await bloc.stream.firstWhere((s) => s is WavesLoaded);
    final firstWave = (bloc.state as WavesLoaded).waves.first;
    final initialCount = (bloc.state as WavesLoaded).waves.length;

    bloc.add(WaveResponded(waveId: firstWave.id, accept: true));
    await expectLater(
      bloc.stream,
      emits(
        isA<WaveAcceptedState>()
            .having((s) => s.wave.id, 'accepted wave id', firstWave.id)
            .having(
              (s) => s.remainingWaves.length,
              'remaining count',
              initialCount - 1,
            ),
      ),
    );
  });

  test('declining a wave emits WavesLoaded without declined wave', () async {
    bloc.add(const IncomingWavesRequested());
    await bloc.stream.firstWhere((s) => s is WavesLoaded);
    final firstWave = (bloc.state as WavesLoaded).waves.first;
    final initialCount = (bloc.state as WavesLoaded).waves.length;

    bloc.add(WaveResponded(waveId: firstWave.id, accept: false));
    await expectLater(
      bloc.stream,
      emits(
        isA<WavesLoaded>().having(
          (s) => s.waves.length,
          'remaining count',
          initialCount - 1,
        ),
      ),
    );
  });
}

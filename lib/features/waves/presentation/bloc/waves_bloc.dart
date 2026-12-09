import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:approachable/core/usecases/usecase.dart';
import 'package:approachable/features/waves/domain/entities/wave_request.dart';
import 'package:approachable/features/waves/domain/usecases/get_incoming_waves_usecase.dart';
import 'package:approachable/features/waves/domain/usecases/respond_to_wave_usecase.dart';
import 'package:approachable/features/waves/presentation/bloc/waves_event.dart';
import 'package:approachable/features/waves/presentation/bloc/waves_state.dart';

class WavesBloc extends Bloc<WavesEvent, WavesState> {
  WavesBloc({
    required this._getIncomingWaves,
    required this._respondToWave,
  }) : super(const WavesInitial()) {
    on<IncomingWavesRequested>(_onIncomingWavesRequested);
    on<WaveResponded>(_onWaveResponded);
  }

  final GetIncomingWavesUseCase _getIncomingWaves;
  final RespondToWaveUseCase _respondToWave;

  List<WaveRequest> get _currentWaves {
    final current = state;
    if (current is WavesLoaded) return current.waves;
    if (current is WaveAcceptedState) return current.remainingWaves;
    return const [];
  }

  Future<void> _onIncomingWavesRequested(
    IncomingWavesRequested event,
    Emitter<WavesState> emit,
  ) async {
    emit(const WavesLoading());
    final result = await _getIncomingWaves(NoParams());
    result.fold(
      (failure) => emit(WavesError(failure.message)),
      (waves) => emit(WavesLoaded(waves)),
    );
  }

  Future<void> _onWaveResponded(
    WaveResponded event,
    Emitter<WavesState> emit,
  ) async {
    final existing = _currentWaves;
    final result = await _respondToWave(
      RespondToWaveParams(waveId: event.waveId, accept: event.accept),
    );
    result.fold(
      (failure) => emit(WavesError(failure.message)),
      (updatedWave) {
        final remaining =
            existing.where((w) => w.id != event.waveId).toList();
        if (event.accept) {
          emit(WaveAcceptedState(
            wave: updatedWave,
            remainingWaves: remaining,
          ));
        } else {
          emit(WavesLoaded(remaining));
        }
      },
    );
  }
}

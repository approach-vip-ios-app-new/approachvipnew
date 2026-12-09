import 'package:equatable/equatable.dart';

import 'package:approachable/features/waves/domain/entities/wave_request.dart';

sealed class WavesState extends Equatable {
  const WavesState();

  @override
  List<Object?> get props => [];
}

final class WavesInitial extends WavesState {
  const WavesInitial();
}

final class WavesLoading extends WavesState {
  const WavesLoading();
}

final class WavesLoaded extends WavesState {
  const WavesLoaded(this.waves);

  final List<WaveRequest> waves;

  @override
  List<Object?> get props => [waves];
}

final class WaveAcceptedState extends WavesState {
  const WaveAcceptedState({
    required this.wave,
    required this.remainingWaves,
  });

  final WaveRequest wave;
  final List<WaveRequest> remainingWaves;

  @override
  List<Object?> get props => [wave, remainingWaves];
}

final class WavesError extends WavesState {
  const WavesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

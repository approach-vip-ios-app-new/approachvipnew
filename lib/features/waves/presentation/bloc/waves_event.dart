import 'package:equatable/equatable.dart';

sealed class WavesEvent extends Equatable {
  const WavesEvent();

  @override
  List<Object?> get props => [];
}

final class IncomingWavesRequested extends WavesEvent {
  const IncomingWavesRequested();
}

final class WaveResponded extends WavesEvent {
  const WaveResponded({
    required this.waveId,
    required this.accept,
  });

  final String waveId;
  final bool accept;

  @override
  List<Object?> get props => [waveId, accept];
}

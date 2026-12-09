import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/wave_request.dart';
import '../repositories/waves_repository.dart';

class RespondToWaveUseCase implements UseCase<WaveRequest, RespondToWaveParams> {
  const RespondToWaveUseCase(this._repository);

  final WavesRepository _repository;

  @override
  Future<Either<Failure, WaveRequest>> call(RespondToWaveParams params) {
    return _repository.respondToWave(
      waveId: params.waveId,
      accept: params.accept,
    );
  }
}

class RespondToWaveParams extends Equatable {
  const RespondToWaveParams({
    required this.waveId,
    required this.accept,
  });

  final String waveId;
  final bool accept;

  @override
  List<Object?> get props => [waveId, accept];
}

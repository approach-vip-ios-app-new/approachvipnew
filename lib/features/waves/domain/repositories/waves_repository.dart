import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/wave_request.dart';

abstract interface class WavesRepository {
  Future<Either<Failure, List<WaveRequest>>> getIncomingWaves();
  Future<Either<Failure, List<WaveRequest>>> getSentWaves();
  Future<Either<Failure, WaveRequest>> respondToWave({
    required String waveId,
    required bool accept,
  });
}

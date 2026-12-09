import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/wave_request.dart';
import '../repositories/waves_repository.dart';

class GetIncomingWavesUseCase implements UseCase<List<WaveRequest>, NoParams> {
  const GetIncomingWavesUseCase(this._repository);

  final WavesRepository _repository;

  @override
  Future<Either<Failure, List<WaveRequest>>> call(NoParams params) {
    return _repository.getIncomingWaves();
  }
}

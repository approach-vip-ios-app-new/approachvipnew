import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/wave_request.dart';
import '../../domain/repositories/waves_repository.dart';
import '../datasources/waves_mock_datasource.dart';

class WavesRepositoryImpl implements WavesRepository {
  const WavesRepositoryImpl(this._dataSource);

  final WavesMockDataSource _dataSource;

  @override
  Future<Either<Failure, List<WaveRequest>>> getIncomingWaves() async {
    final waves = await _dataSource.getIncomingWaves();
    return Right(waves);
  }

  @override
  Future<Either<Failure, WaveRequest>> respondToWave({
    required String waveId,
    required bool accept,
  }) async {
    final wave = await _dataSource.respondToWave(
      waveId: waveId,
      accept: accept,
    );
    return Right(wave);
  }
}

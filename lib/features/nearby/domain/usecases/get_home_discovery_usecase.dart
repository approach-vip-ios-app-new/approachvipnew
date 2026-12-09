import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/nearby_repository.dart';

class GetHomeDiscoveryUseCase implements UseCase<HomeDiscoveryData, NoParams> {
  const GetHomeDiscoveryUseCase(this._repository);

  final NearbyRepository _repository;

  @override
  Future<Either<Failure, HomeDiscoveryData>> call(NoParams params) {
    return _repository.getHomeDiscovery();
  }
}

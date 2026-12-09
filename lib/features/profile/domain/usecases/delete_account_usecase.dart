import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/profile_repository.dart';

class DeleteAccountUseCase implements UseCase<void, String> {
  const DeleteAccountUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, void>> call(String confirmation) {
    return _repository.deleteAccount(confirmation);
  }
}

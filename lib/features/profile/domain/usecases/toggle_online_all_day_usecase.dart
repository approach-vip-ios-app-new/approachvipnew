import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/member_profile.dart';
import '../repositories/profile_repository.dart';

class ToggleOnlineAllDayUseCase implements UseCase<MemberProfile, bool> {
  const ToggleOnlineAllDayUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, MemberProfile>> call(bool enabled) {
    return _repository.toggleOnlineAllDay(enabled);
  }
}

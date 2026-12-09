import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/nearby_member.dart';
import '../repositories/nearby_repository.dart';

class SendApproachUseCase implements UseCase<NearbyMember, SendApproachParams> {
  const SendApproachUseCase(this._repository);

  final NearbyRepository _repository;

  @override
  Future<Either<Failure, NearbyMember>> call(SendApproachParams params) {
    return _repository.sendApproach(
      memberId: params.memberId,
      note: params.note,
    );
  }
}

class SendApproachParams extends Equatable {
  const SendApproachParams({
    required this.memberId,
    required this.note,
  });

  final String memberId;
  final String note;

  @override
  List<Object?> get props => [memberId, note];
}

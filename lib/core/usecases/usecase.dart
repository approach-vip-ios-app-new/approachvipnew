import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../error/failures.dart';

/// Base contract for all domain use cases.
abstract interface class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// Marker parameter for use cases that take no arguments.
final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_onboarding_repository.dart';

class UploadProfilePhotoUseCase
    implements UseCase<String, UploadProfilePhotoParams> {
  const UploadProfilePhotoUseCase(this._repository);

  final AuthOnboardingRepository _repository;

  @override
  Future<Either<Failure, String>> call(UploadProfilePhotoParams params) {
    return _repository.uploadProfilePhoto(
      filePath: params.filePath,
      fileName: params.fileName,
    );
  }
}

class UploadProfilePhotoParams extends Equatable {
  const UploadProfilePhotoParams({
    required this.filePath,
    this.fileName,
  });

  final String filePath;
  final String? fileName;

  @override
  List<Object?> get props => [filePath, fileName];
}

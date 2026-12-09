import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/nearby_member.dart';
import '../../domain/repositories/nearby_repository.dart';
import '../datasources/nearby_mock_datasource.dart';

class NearbyRepositoryImpl implements NearbyRepository {
  const NearbyRepositoryImpl(this._dataSource);

  final NearbyMockDataSource _dataSource;

  @override
  Future<Either<Failure, HomeDiscoveryData>> getHomeDiscovery() async {
    final data = await _dataSource.getHomeDiscovery();
    return Right(data);
  }

  @override
  Future<Either<Failure, List<NearbyMember>>> getNearbyMembers() async {
    final members = await _dataSource.getNearbyMembers();
    return Right(members);
  }

  @override
  Future<Either<Failure, NearbyMember>> getMemberById(String id) async {
    final member = await _dataSource.getMemberById(id);
    return Right(member);
  }

  @override
  Future<Either<Failure, NearbyMember>> sendApproach({
    required String memberId,
    required String note,
  }) async {
    final updated = await _dataSource.sendApproach(
      memberId: memberId,
      note: note,
    );
    return Right(updated);
  }
}

import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/wave_request.dart';
import '../../domain/repositories/waves_repository.dart';
import '../datasources/waves_mock_datasource.dart';
import '../datasources/waves_remote_datasource.dart';

class WavesRepositoryImpl implements WavesRepository {
  const WavesRepositoryImpl(
    this._dataSource, {
    this._remoteDataSource,
    this._useMockData = true,
  });

  final WavesMockDataSource _dataSource;
  final WavesRemoteDataSource? _remoteDataSource;
  final bool _useMockData;

  String _initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'AP';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  WaveRequest _mapWave(Map<String, dynamic> json, [int index = 0]) {
    final sender = json['sender'] as Map<String, dynamic>? ??
        json['from'] as Map<String, dynamic>? ??
        json['recipient'] as Map<String, dynamic>? ??
        json['to'] as Map<String, dynamic>? ??
        json['toMember'] as Map<String, dynamic>? ??
        json['member'] as Map<String, dynamic>? ??
        const {};
    final name = (sender['name'] ?? json['memberName'] ?? 'Member').toString();
    final memberId =
        (sender['publicId'] ?? json['memberId'] ?? json['senderId'] ?? '')
            .toString();
    final statusStr = (json['status'] as String?) ?? 'pending';
    final status = switch (statusStr) {
      'accepted' => WaveStatus.accepted,
      'declined' => WaveStatus.declined,
      _ => WaveStatus.pending,
    };
    final conn = json['connection'] as Map<String, dynamic>?;
    final rawConnId = (conn?['id'] ??
            json['connectionId'] ??
            json['connection_id'])
        ?.toString();
    final connectionId =
        rawConnId != null && rawConnId.isNotEmpty ? rawConnId : null;
    return WaveRequest(
      id: (json['id'] ?? json['waveId'] ?? '').toString(),
      memberId: memberId,
      memberName: name,
      memberInitials: _initialsFor(name),
      note: (json['note'] as String?) ?? '',
      connectionId: connectionId,
      gradientIndex: index % 6,
      status: status,
      isIncoming: true,
    );
  }

  @override
  Future<Either<Failure, List<WaveRequest>>> getIncomingWaves() async {
    if (!_useMockData && _remoteDataSource != null) {
      final res = await _remoteDataSource.getReceivedWaves();
      return res.map((json) {
        final raw = json['waves'];
        if (raw is! List) return const <WaveRequest>[];
        return [
          for (var i = 0; i < raw.length; i++)
            if (raw[i] is Map<String, dynamic>)
              _mapWave(raw[i] as Map<String, dynamic>, i),
        ];
      });
    }
    final waves = await _dataSource.getIncomingWaves();
    return Right(waves);
  }

  @override
  Future<Either<Failure, List<WaveRequest>>> getSentWaves() async {
    if (!_useMockData && _remoteDataSource != null) {
      final res = await _remoteDataSource.getSentWaves();
      return res.map((json) {
        final raw = json['waves'];
        if (raw is! List) return const <WaveRequest>[];
        return [
          for (var i = 0; i < raw.length; i++)
            if (raw[i] is Map<String, dynamic>)
              _mapWave(raw[i] as Map<String, dynamic>, i),
        ];
      });
    }
    return const Right(<WaveRequest>[]);
  }

  @override
  Future<Either<Failure, WaveRequest>> respondToWave({
    required String waveId,
    required bool accept,
  }) async {
    if (!_useMockData && _remoteDataSource != null) {
      final res = accept
          ? await _remoteDataSource.acceptWave(waveId)
          : await _remoteDataSource.declineWave(waveId);
      return res.map((json) {
        final mapped = _mapWave(json);
        return mapped.copyWith(
          status: accept ? WaveStatus.accepted : WaveStatus.declined,
        );
      });
    }
    final wave = await _dataSource.respondToWave(
      waveId: waveId,
      accept: accept,
    );
    return Right(wave);
  }
}

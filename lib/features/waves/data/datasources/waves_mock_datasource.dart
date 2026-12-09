import '../../domain/entities/wave_request.dart';

class WavesMockDataSource {
  final List<WaveRequest> _waves = [
    const WaveRequest(
      id: 'w1',
      memberId: 'm2',
      memberName: 'Sarah Reyes',
      memberInitials: 'SR',
      note: "Saw we're both near Silver Lake — grab a pour-over?",
      gradientIndex: 2,
    ),
    const WaveRequest(
      id: 'w2',
      memberId: 'm3',
      memberName: 'Marcus Lee',
      memberInitials: 'ML',
      note: 'Heading to the run club if you want to join!',
      gradientIndex: 3,
    ),
  ];

  Future<List<WaveRequest>> getIncomingWaves() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return _waves
        .where((w) => w.isIncoming && w.status == WaveStatus.pending)
        .toList();
  }

  Future<WaveRequest> respondToWave({
    required String waveId,
    required bool accept,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final idx = _waves.indexWhere((w) => w.id == waveId);
    if (idx == -1) return _waves.first;
    final updated = _waves[idx].copyWith(
      status: accept ? WaveStatus.accepted : WaveStatus.declined,
    );
    _waves[idx] = updated;
    return updated;
  }
}

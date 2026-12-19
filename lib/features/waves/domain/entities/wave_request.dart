import 'package:equatable/equatable.dart';

enum WaveStatus { pending, accepted, declined }

/// Domain entity for an incoming or sent approach request (wave).
class WaveRequest extends Equatable {
  const WaveRequest({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.memberInitials,
    required this.note,
    this.connectionId,
    this.gradientIndex = 0,
    this.status = WaveStatus.pending,
    this.isIncoming = true,
  });

  final String id;
  final String memberId;
  final String memberName;
  final String memberInitials;
  final String note;
  final String? connectionId;
  final int gradientIndex;
  final WaveStatus status;
  final bool isIncoming;

  WaveRequest copyWith({WaveStatus? status, String? connectionId}) {
    return WaveRequest(
      id: id,
      memberId: memberId,
      memberName: memberName,
      memberInitials: memberInitials,
      note: note,
      connectionId: connectionId ?? this.connectionId,
      gradientIndex: gradientIndex,
      status: status ?? this.status,
      isIncoming: isIncoming,
    );
  }

  @override
  List<Object?> get props => [
        id,
        memberId,
        memberName,
        memberInitials,
        note,
        connectionId,
        gradientIndex,
        status,
        isIncoming,
      ];
}

import 'package:equatable/equatable.dart';

import '../../../../core/utils/distance_bands.dart';

enum ApproachStatus { none, pending, accepted }

/// Domain entity for a nearby member (uses approximate distance bands, never exact coords).
class NearbyMember extends Equatable {
  const NearbyMember({
    required this.id,
    required this.name,
    required this.age,
    required this.initials,
    required this.vibes,
    required this.hereFor,
    required this.bio,
    required this.distanceBand,
    this.gradientIndex = 0,
    this.isOnline = true,
    this.walkingMinutes = 4,
    this.approachStatus = ApproachStatus.none,
  });

  final String id;
  final String name;
  final int age;
  final String initials;
  final List<String> vibes;
  final List<String> hereFor;
  final String bio;
  final DistanceBand distanceBand;
  final int gradientIndex;
  final bool isOnline;
  final int walkingMinutes;
  final ApproachStatus approachStatus;

  NearbyMember copyWith({
    ApproachStatus? approachStatus,
  }) {
    return NearbyMember(
      id: id,
      name: name,
      age: age,
      initials: initials,
      vibes: vibes,
      hereFor: hereFor,
      bio: bio,
      distanceBand: distanceBand,
      gradientIndex: gradientIndex,
      isOnline: isOnline,
      walkingMinutes: walkingMinutes,
      approachStatus: approachStatus ?? this.approachStatus,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        age,
        initials,
        vibes,
        hereFor,
        bio,
        distanceBand,
        gradientIndex,
        isOnline,
        walkingMinutes,
        approachStatus,
      ];
}

class HomeCategoryItem extends Equatable {
  const HomeCategoryItem({
    required this.name,
    required this.count,
  });

  final String name;
  final int count;

  @override
  List<Object?> get props => [name, count];
}

class HomeActivityPreview extends Equatable {
  const HomeActivityPreview({
    required this.id,
    required this.title,
    required this.city,
    required this.area,
    required this.dayNumber,
    required this.monthShort,
    required this.dateTimeLabel,
    required this.category,
  });

  final String id;
  final String title;
  final String city;
  final String area;
  final String dayNumber;
  final String monthShort;
  final String dateTimeLabel;
  final String category;

  @override
  List<Object?> get props => [
        id,
        title,
        city,
        area,
        dayNumber,
        monthShort,
        dateTimeLabel,
        category,
      ];
}

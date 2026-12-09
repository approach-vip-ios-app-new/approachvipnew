import '../../../../core/utils/distance_bands.dart';
import '../../domain/entities/nearby_member.dart';
import '../../domain/repositories/nearby_repository.dart';

class NearbyMockDataSource {
  final List<NearbyMember> _members = [
    const NearbyMember(
      id: 'm1',
      name: 'Emily Carter',
      age: 26,
      initials: 'EC',
      vibes: ['Founder', 'Creative'],
      hereFor: ['Coffee', 'Work'],
      bio: 'Entrepreneur and creative thinker with a love for travel and meeting new people.',
      distanceBand: DistanceBand.underPointOne,
      gradientIndex: 0,
      walkingMinutes: 2,
    ),
    const NearbyMember(
      id: 'm2',
      name: 'Sarah Reyes',
      age: 30,
      initials: 'SR',
      vibes: ['Creative', 'Healer'],
      hereFor: ['Coffee', 'Drinks'],
      bio: 'Coffee enthusiast and nature lover. Sound baths on Sundays.',
      distanceBand: DistanceBand.pointTwo,
      gradientIndex: 2,
      walkingMinutes: 4,
    ),
    const NearbyMember(
      id: 'm3',
      name: 'Marcus Lee',
      age: 29,
      initials: 'ML',
      vibes: ['Founder', 'Tech'],
      hereFor: ['Workout', 'Coffee'],
      bio: 'Building something in climate. Looking for running buddies.',
      distanceBand: DistanceBand.pointFive,
      gradientIndex: 3,
      walkingMinutes: 7,
    ),
    const NearbyMember(
      id: 'm4',
      name: 'Lisa Tran',
      age: 27,
      initials: 'LT',
      vibes: ['Wellness', 'Fashion'],
      hereFor: ['Drinks', 'Coffee'],
      bio: 'Down to earth and adventurous. Pilates + pho.',
      distanceBand: DistanceBand.pointFive,
      gradientIndex: 4,
      walkingMinutes: 9,
    ),
    const NearbyMember(
      id: 'm5',
      name: 'Dev Patel',
      age: 31,
      initials: 'DP',
      vibes: ['Investor'],
      hereFor: ['Coffee'],
      bio: 'Angel investor. Always up for a good debate over tacos.',
      distanceBand: DistanceBand.oneMile,
      gradientIndex: 1,
      isOnline: false,
      walkingMinutes: 12,
    ),
  ];

  Future<HomeDiscoveryData> getHomeDiscovery() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return const HomeDiscoveryData(
      cities: [
        'All cities',
        'Los Angeles',
        'Washington, DC',
        'New York City',
        'Miami',
        'Charlotte',
        'Houston',
      ],
      categories: [
        HomeCategoryItem(name: 'Coffee Meetup', count: 4),
        HomeCategoryItem(name: 'Live Music', count: 3),
        HomeCategoryItem(name: 'Fitness Class', count: 5),
        HomeCategoryItem(name: 'Art & Culture', count: 2),
        HomeCategoryItem(name: 'Dinner Club', count: 3),
      ],
      activities: [
        HomeActivityPreview(
          id: 'a1',
          title: 'Sunset Jazz at the Courtyard',
          city: 'Los Angeles',
          area: 'Silver Lake',
          dayNumber: '12',
          monthShort: 'DEC',
          dateTimeLabel: 'Fri, Dec 12 · 7:00 PM',
          category: 'Live Music',
        ),
        HomeActivityPreview(
          id: 'a2',
          title: 'Morning Pour-Over & Founders Chat',
          city: 'Washington, DC',
          area: 'Georgetown',
          dayNumber: '14',
          monthShort: 'DEC',
          dateTimeLabel: 'Sun, Dec 14 · 10:00 AM',
          category: 'Coffee Meetup',
        ),
        HomeActivityPreview(
          id: 'a3',
          title: 'Brooklyn Bridge Run Club',
          city: 'New York City',
          area: 'DUMBO',
          dayNumber: '15',
          monthShort: 'DEC',
          dateTimeLabel: 'Mon, Dec 15 · 6:30 PM',
          category: 'Fitness Class',
        ),
      ],
      pendingRequestCount: 2,
    );
  }

  Future<List<NearbyMember>> getNearbyMembers() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_members);
  }

  Future<NearbyMember> getMemberById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _members.firstWhere(
      (m) => m.id == id,
      orElse: () => _members.first,
    );
  }

  Future<NearbyMember> sendApproach({
    required String memberId,
    required String note,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final idx = _members.indexWhere((m) => m.id == memberId);
    if (idx == -1) return _members.first;
    final updated = _members[idx].copyWith(
      approachStatus: ApproachStatus.pending,
    );
    _members[idx] = updated;
    return updated;
  }
}

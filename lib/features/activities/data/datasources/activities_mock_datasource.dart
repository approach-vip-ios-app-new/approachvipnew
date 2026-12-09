import '../../domain/entities/activity_item.dart';
import '../../domain/repositories/activities_repository.dart';

class ActivitiesMockDataSource {
  final List<PopularCafe> _popularCafes = const [
    PopularCafe(
      id: 'pc1',
      name: 'Le Diplomate',
      city: 'Washington, DC',
      rating: 4.6,
      reviews: 8357,
      address: '1601 14th St NW, Washington, DC 20009, USA',
      photoCredit: 'Le Diplomate',
    ),
    PopularCafe(
      id: 'pc2',
      name: 'Maru Coffee',
      city: 'Los Angeles',
      rating: 4.7,
      reviews: 1240,
      address: '1936 Hillhurst Ave, Los Angeles, CA 90027, USA',
      photoCredit: 'Maru Coffee',
    ),
    PopularCafe(
      id: 'pc3',
      name: 'La Cabra',
      city: 'New York',
      rating: 4.6,
      reviews: 980,
      address: '284 Lafayette St, New York, NY 10012, USA',
      photoCredit: 'La Cabra',
    ),
  ];

  final List<PartnerSpot> _partnerSpots = const [
    PartnerSpot(
      id: 'p1',
      name: 'Grounded: Plant Shop, Cafe, & Wellness Studio',
      category: 'Cafés',
      city: 'Washington, DC',
      address: '1913 Martin Luther King Jr Ave SE, Washington, DC 20020',
      discountPercent: 50,
    ),
    PartnerSpot(
      id: 'p2',
      name: 'DC Drip',
      category: 'Med spas',
      city: 'Washington, DC',
      address: '600 Pennsylvania Ave SE, Washington, DC 20003',
      discountPercent: 15,
    ),
    PartnerSpot(
      id: 'p3',
      name: 'Drip & Co.',
      category: 'Cafés',
      city: 'Los Angeles',
      address: '3814 Sunset Blvd',
      discountPercent: 15,
    ),
    PartnerSpot(
      id: 'p4',
      name: 'Soho Grind',
      category: 'Cafés',
      city: 'New York',
      address: '118 Mercer St',
      discountPercent: 15,
    ),
  ];

  final List<ActivityItem> _activities = [
    ActivityItem(
      id: 'a1',
      title: 'Sunset Jazz at the Courtyard',
      category: 'Live Music',
      city: 'Los Angeles',
      area: 'Silver Lake',
      startsAt: DateTime(2026, 12, 12, 19, 0),
      startsAtLabel: 'Fri, Dec 12 · 7:00 PM',
      hostId: 'm1',
      hostName: 'Emily Carter',
      hostInitials: 'EC',
      description:
          'Open-air vinyl jazz set in a hidden courtyard. Grab a drink, say hi, and meet creative folks nearby.',
      capacity: 20,
      requiresApproval: true,
      secretAddress: '3612 Sunset Blvd, Rear Courtyard',
      hostNotes: 'Enter through the side alley next to the florist.',
      guests: const [
        ActivityGuest(
          id: 'g1',
          name: 'Marcus Chen',
          initials: 'MC',
          gradientIndex: 1,
          status: RsvpStatus.going,
        ),
      ],
    ),
    ActivityItem(
      id: 'a2',
      title: 'Morning Pour-Over & Founders Chat',
      category: 'Free activities',
      city: 'Washington, DC',
      area: 'Georgetown',
      startsAt: DateTime(2026, 12, 14, 10, 0),
      startsAtLabel: 'Sun, Dec 14 · 10:00 AM',
      hostId: 'm2',
      hostName: 'Marcus Chen',
      hostInitials: 'MC',
      description:
          'Casual Sunday coffee with builders, designers, and newcomers in DC. No pitch decks, just good conversation.',
      capacity: 12,
      requiresApproval: false,
      secretAddress: '1240 Wisconsin Ave NW',
      guests: const [],
    ),
    ActivityItem(
      id: 'a3',
      title: 'Free Run Club · 5K Along the River',
      category: 'Free activities',
      city: 'New York',
      area: 'SoHo',
      startsAt: DateTime(2026, 12, 15, 18, 30),
      startsAtLabel: 'Mon, Dec 15 · 6:30 PM',
      hostId: 'm3',
      hostName: 'Claire Novak',
      hostInitials: 'CN',
      description:
          'Conversational 5K pace along Hudson River Park followed by optional matcha nearby.',
      capacity: 25,
      requiresApproval: false,
      secretAddress: 'Pier 40 Entrance',
      guests: const [],
    ),
    ActivityItem(
      id: 'a4',
      title: 'Late-Night Espresso Social',
      category: 'Social',
      city: 'Los Angeles',
      area: 'Arts District',
      startsAt: DateTime(2026, 12, 16, 20, 0),
      startsAtLabel: 'Tue, Dec 16 · 8:00 PM',
      hostId: 'me',
      hostName: 'Emily',
      hostInitials: 'EM',
      description:
          'Small-group table for conversation, espresso tonics, and meeting new friends in the Arts District.',
      capacity: 8,
      requiresApproval: true,
      secretAddress: '712 Mateo St',
      hostNotes: 'Ask the host stand for Emily’s table.',
      guests: const [
        ActivityGuest(
          id: 'g2',
          name: 'Dev Patel',
          initials: 'DP',
          gradientIndex: 2,
          status: RsvpStatus.requested,
        ),
        ActivityGuest(
          id: 'g3',
          name: 'Natalia Vega',
          initials: 'NV',
          gradientIndex: 3,
          status: RsvpStatus.going,
        ),
      ],
    ),
  ];

  Future<ActivitiesBundle> getActivities() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return (
      activities: List<ActivityItem>.unmodifiable(_activities),
      partnerSpots: List<PartnerSpot>.unmodifiable(_partnerSpots),
      popularCafes: List<PopularCafe>.unmodifiable(_popularCafes),
    );
  }

  Future<ActivityItem> getActivityDetail(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return _activities.firstWhere(
      (a) => a.id == id,
      orElse: () => throw StateError('Activity unavailable'),
    );
  }

  Future<ActivityItem> toggleRsvp({
    required String activityId,
    required bool cancel,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final idx = _activities.indexWhere((a) => a.id == activityId);
    if (idx == -1) throw StateError('Activity unavailable');
    final current = _activities[idx];
    final nextStatus = cancel
        ? RsvpStatus.none
        : (current.requiresApproval ? RsvpStatus.requested : RsvpStatus.going);
    final updated = current.copyWith(rsvpStatus: nextStatus);
    _activities[idx] = updated;
    return updated;
  }

  Future<ActivityItem> hostActivity({
    String? existingId,
    required String title,
    required String category,
    required String city,
    required String area,
    required DateTime startsAt,
    required String description,
    required int capacity,
    required bool requiresApproval,
    required String secretAddress,
    required String hostNotes,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 140));
    final label = _formatDateLabel(startsAt);
    if (existingId != null) {
      final idx = _activities.indexWhere((a) => a.id == existingId);
      if (idx == -1) throw StateError('Activity unavailable');
      final updated = _activities[idx].copyWith(
        title: title,
        category: category,
        city: city,
        area: area,
        startsAt: startsAt,
        startsAtLabel: label,
        description: description,
        capacity: capacity,
        requiresApproval: requiresApproval,
        secretAddress: secretAddress,
        hostNotes: hostNotes,
      );
      _activities[idx] = updated;
      return updated;
    }

    final created = ActivityItem(
      id: 'a${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      category: category,
      city: city,
      area: area,
      startsAt: startsAt,
      startsAtLabel: label,
      hostId: 'me',
      hostName: 'Emily',
      hostInitials: 'EM',
      description: description,
      capacity: capacity,
      requiresApproval: requiresApproval,
      secretAddress: secretAddress,
      hostNotes: hostNotes,
    );
    _activities.insert(0, created);
    return created;
  }

  Future<ActivityItem> cancelActivity(String activityId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final idx = _activities.indexWhere((a) => a.id == activityId);
    if (idx == -1) throw StateError('Activity unavailable');
    final updated = _activities[idx].copyWith(isCancelled: true);
    _activities[idx] = updated;
    return updated;
  }

  Future<ActivityItem> respondToGuest({
    required String activityId,
    required String guestId,
    required bool approve,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final idx = _activities.indexWhere((a) => a.id == activityId);
    if (idx == -1) throw StateError('Activity unavailable');
    final current = _activities[idx];
    final nextGuests = current.guests
        .map(
          (g) => g.id == guestId
              ? g.copyWith(
                  status: approve ? RsvpStatus.going : RsvpStatus.declined,
                )
              : g,
        )
        .toList();
    final updated = current.copyWith(guests: nextGuests);
    _activities[idx] = updated;
    return updated;
  }

  String _formatDateLabel(DateTime dt) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final wd = weekdays[(dt.weekday - 1).clamp(0, 6)];
    final mo = months[(dt.month - 1).clamp(0, 11)];
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$wd, $mo ${dt.day} · $hour12:$minute $ampm';
  }
}

import 'package:equatable/equatable.dart';

enum RsvpStatus { none, requested, going, declined }

class ActivityGuest extends Equatable {
  const ActivityGuest({
    required this.id,
    required this.name,
    required this.initials,
    this.gradientIndex = 0,
    this.status = RsvpStatus.requested,
  });

  final String id;
  final String name;
  final String initials;
  final int gradientIndex;
  final RsvpStatus status;

  ActivityGuest copyWith({RsvpStatus? status}) {
    return ActivityGuest(
      id: id,
      name: name,
      initials: initials,
      gradientIndex: gradientIndex,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, name, initials, gradientIndex, status];
}

class PopularCafe extends Equatable {
  const PopularCafe({
    required this.id,
    required this.name,
    required this.city,
    required this.rating,
    required this.reviews,
    required this.address,
    required this.photoCredit,
  });

  final String id;
  final String name;
  final String city;
  final double rating;
  final int reviews;
  final String address;
  final String photoCredit;

  @override
  List<Object?> get props => [
        id,
        name,
        city,
        rating,
        reviews,
        address,
        photoCredit,
      ];
}

class PartnerSpot extends Equatable {
  const PartnerSpot({
    required this.id,
    required this.name,
    required this.category,
    required this.city,
    required this.address,
    this.discountPercent = 15,
  });

  final String id;
  final String name;
  final String category;
  final String city;
  final String address;
  final int discountPercent;

  @override
  List<Object?> get props => [id, name, category, city, address, discountPercent];
}

class ActivityItem extends Equatable {
  const ActivityItem({
    required this.id,
    required this.title,
    required this.category,
    required this.city,
    required this.area,
    required this.startsAt,
    required this.startsAtLabel,
    required this.hostId,
    required this.hostName,
    required this.hostInitials,
    required this.description,
    this.capacity = 12,
    this.requiresApproval = true,
    this.isCancelled = false,
    this.rsvpStatus = RsvpStatus.none,
    this.secretAddress = '',
    this.hostNotes = '',
    this.mapsUrl = '',
    this.isPast = false,
    this.isMine = false,
    this.hostType = 'organiser',
    this.hostPhotoUrl,
    this.guests = const [],
  });

  final String id;
  final String title;
  final String category;
  final String city;
  final String area;
  final DateTime startsAt;
  final String startsAtLabel;
  final String hostId;
  final String hostName;
  final String hostInitials;
  final String description;
  final int capacity;
  final bool requiresApproval;
  final bool isCancelled;
  final RsvpStatus rsvpStatus;
  final String secretAddress;
  final String hostNotes;
  final String mapsUrl;
  final bool isPast;
  final bool isMine;
  final String hostType;
  final String? hostPhotoUrl;
  final List<ActivityGuest> guests;

  bool get isFree => category == 'Free activities';
  bool get isHostedByMe => isMine || hostId == 'me';

  ActivityItem copyWith({
    String? title,
    String? category,
    String? city,
    String? area,
    DateTime? startsAt,
    String? startsAtLabel,
    String? description,
    int? capacity,
    bool? requiresApproval,
    bool? isCancelled,
    RsvpStatus? rsvpStatus,
    String? secretAddress,
    String? hostNotes,
    String? mapsUrl,
    bool? isPast,
    bool? isMine,
    String? hostType,
    String? hostPhotoUrl,
    List<ActivityGuest>? guests,
  }) {
    return ActivityItem(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      city: city ?? this.city,
      area: area ?? this.area,
      startsAt: startsAt ?? this.startsAt,
      startsAtLabel: startsAtLabel ?? this.startsAtLabel,
      hostId: hostId,
      hostName: hostName,
      hostInitials: hostInitials,
      description: description ?? this.description,
      capacity: capacity ?? this.capacity,
      requiresApproval: requiresApproval ?? this.requiresApproval,
      isCancelled: isCancelled ?? this.isCancelled,
      rsvpStatus: rsvpStatus ?? this.rsvpStatus,
      secretAddress: secretAddress ?? this.secretAddress,
      hostNotes: hostNotes ?? this.hostNotes,
      mapsUrl: mapsUrl ?? this.mapsUrl,
      isPast: isPast ?? this.isPast,
      isMine: isMine ?? this.isMine,
      hostType: hostType ?? this.hostType,
      hostPhotoUrl: hostPhotoUrl ?? this.hostPhotoUrl,
      guests: guests ?? this.guests,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        category,
        city,
        area,
        startsAt,
        startsAtLabel,
        hostId,
        hostName,
        hostInitials,
        description,
        capacity,
        requiresApproval,
        isCancelled,
        rsvpStatus,
        secretAddress,
        hostNotes,
        mapsUrl,
        isPast,
        isMine,
        hostType,
        hostPhotoUrl,
        guests,
      ];
}

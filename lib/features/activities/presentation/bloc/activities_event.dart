import 'package:equatable/equatable.dart';

sealed class ActivitiesEvent extends Equatable {
  const ActivitiesEvent();

  @override
  List<Object?> get props => [];
}

final class ActivitiesRequested extends ActivitiesEvent {
  const ActivitiesRequested();
}

final class ActivitiesCategoryChanged extends ActivitiesEvent {
  const ActivitiesCategoryChanged(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}

final class ActivitiesCityChanged extends ActivitiesEvent {
  const ActivitiesCityChanged(this.city);

  final String city;

  @override
  List<Object?> get props => [city];
}

final class ActivityDetailRequested extends ActivitiesEvent {
  const ActivityDetailRequested(this.activityId);

  final String activityId;

  @override
  List<Object?> get props => [activityId];
}

final class ActivityRsvpToggled extends ActivitiesEvent {
  const ActivityRsvpToggled({
    required this.activityId,
    required this.cancel,
  });

  final String activityId;
  final bool cancel;

  @override
  List<Object?> get props => [activityId, cancel];
}

final class ActivityCancelled extends ActivitiesEvent {
  const ActivityCancelled(this.activityId);

  final String activityId;

  @override
  List<Object?> get props => [activityId];
}

final class ActivityHosted extends ActivitiesEvent {
  const ActivityHosted({
    this.existingId,
    required this.title,
    required this.category,
    required this.city,
    required this.area,
    required this.startsAt,
    required this.description,
    required this.capacity,
    required this.requiresApproval,
    required this.secretAddress,
    this.hostNotes = '',
    this.lat,
    this.lng,
    this.endsAt,
    this.priceAmount,
    this.priceCurrency,
    this.priceNote,
    this.imagePath,
    this.categoryId,
  });

  final String? existingId;
  final String title;
  final String category;
  final String city;
  final String area;
  final DateTime startsAt;
  final String description;
  final int capacity;
  final bool requiresApproval;
  final String secretAddress;
  final String hostNotes;
  final double? lat;
  final double? lng;
  final DateTime? endsAt;
  final String? priceAmount;
  final String? priceCurrency;
  final String? priceNote;
  final String? imagePath;
  final int? categoryId;

  @override
  List<Object?> get props => [
        existingId,
        title,
        category,
        city,
        area,
        startsAt,
        description,
        capacity,
        requiresApproval,
        secretAddress,
        hostNotes,
      ];
}

final class ActivityGuestResponded extends ActivitiesEvent {
  const ActivityGuestResponded({
    required this.activityId,
    required this.guestId,
    required this.approve,
  });

  final String activityId;
  final String guestId;
  final bool approve;

  @override
  List<Object?> get props => [activityId, guestId, approve];
}

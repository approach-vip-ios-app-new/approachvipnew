import 'package:equatable/equatable.dart';

sealed class NearbyEvent extends Equatable {
  const NearbyEvent();

  @override
  List<Object?> get props => [];
}

final class HomeDiscoveryRequested extends NearbyEvent {
  const HomeDiscoveryRequested();
}

final class HomeCitySelected extends NearbyEvent {
  const HomeCitySelected(this.city);

  final String city;

  @override
  List<Object?> get props => [city];
}

final class HomeCategorySelected extends NearbyEvent {
  const HomeCategorySelected(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

final class HomeSearchChanged extends NearbyEvent {
  const HomeSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class HomeDateSelected extends NearbyEvent {
  const HomeDateSelected(this.date);

  final DateTime? date;

  @override
  List<Object?> get props => [date];
}

final class NearbyMembersRequested extends NearbyEvent {
  const NearbyMembersRequested({this.radiusMiles, this.reason});

  final double? radiusMiles;
  final String? reason;

  @override
  List<Object?> get props => [radiusMiles, reason];
}

final class NearbyGhostModeToggled extends NearbyEvent {
  const NearbyGhostModeToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class ApproachSent extends NearbyEvent {
  const ApproachSent({required this.memberId, required this.note});

  final String memberId;
  final String note;

  @override
  List<Object?> get props => [memberId, note];
}

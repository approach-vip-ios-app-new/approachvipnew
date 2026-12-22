import 'package:equatable/equatable.dart';

import 'package:approachable/features/activities/domain/entities/activity_item.dart';

sealed class ActivitiesState extends Equatable {
  const ActivitiesState();

  @override
  List<Object?> get props => [];
}

final class ActivitiesInitial extends ActivitiesState {
  const ActivitiesInitial();
}

final class ActivitiesLoading extends ActivitiesState {
  const ActivitiesLoading();
}

final class ActivitiesLoaded extends ActivitiesState {
  const ActivitiesLoaded({
    required this.activities,
    required this.partnerSpots,
    this.popularCafes = const [],
    this.selectedCategory = 'All',
    this.selectedCity = 'All cities',
  });

  final List<ActivityItem> activities;
  final List<PartnerSpot> partnerSpots;
  final List<PopularCafe> popularCafes;
  final String selectedCategory;
  final String selectedCity;

  List<ActivityItem> get filteredActivities {
    return activities.where((a) {
      final matchesCity =
          selectedCity == 'All cities' || a.city == selectedCity;
      final matchesCategory =
          selectedCategory == 'All' || a.category == selectedCategory;
      return !a.isCancelled && matchesCity && matchesCategory;
    }).toList();
  }

  List<ActivityItem> get upcomingActivities =>
      filteredActivities.where((a) => !a.isPast).toList();

  List<ActivityItem> get pastActivities =>
      filteredActivities.where((a) => a.isPast).toList();

  List<PopularCafe> get filteredPopularCafes {
    if (selectedCategory != 'All' && selectedCategory != 'Cafés') {
      return const [];
    }
    return popularCafes
        .where((c) => selectedCity == 'All cities' || c.city == selectedCity)
        .toList();
  }

  List<PartnerSpot> partnerSpotsForCategory(String category) {
    if (selectedCategory != 'All' && selectedCategory != category) {
      return const [];
    }
    return partnerSpots
        .where(
          (p) =>
              p.category == category &&
              (selectedCity == 'All cities' || p.city == selectedCity),
        )
        .toList();
  }

  ActivitiesLoaded copyWith({
    List<ActivityItem>? activities,
    List<PartnerSpot>? partnerSpots,
    List<PopularCafe>? popularCafes,
    String? selectedCategory,
    String? selectedCity,
  }) {
    return ActivitiesLoaded(
      activities: activities ?? this.activities,
      partnerSpots: partnerSpots ?? this.partnerSpots,
      popularCafes: popularCafes ?? this.popularCafes,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedCity: selectedCity ?? this.selectedCity,
    );
  }

  @override
  List<Object?> get props => [
        activities,
        partnerSpots,
        popularCafes,
        selectedCategory,
        selectedCity,
      ];
}

final class ActivityDetailLoaded extends ActivitiesState {
  const ActivityDetailLoaded(this.activity);

  final ActivityItem activity;

  @override
  List<Object?> get props => [activity];
}

final class ActivityHostSaved extends ActivitiesState {
  const ActivityHostSaved(this.activity);

  final ActivityItem activity;

  @override
  List<Object?> get props => [activity];
}

final class ActivitiesError extends ActivitiesState {
  const ActivitiesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

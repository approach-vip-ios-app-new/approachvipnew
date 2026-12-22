import 'package:equatable/equatable.dart';

import '../../domain/entities/nearby_member.dart';
import '../../domain/repositories/nearby_repository.dart';

sealed class NearbyState extends Equatable {
  const NearbyState();

  @override
  List<Object?> get props => [];
}

final class NearbyInitial extends NearbyState {
  const NearbyInitial();
}

final class NearbyLoading extends NearbyState {
  const NearbyLoading();
}

final class NearbyLoaded extends NearbyState {
  const NearbyLoaded({
    this.discovery,
    this.members = const [],
    this.selectedCity = 'All cities',
    this.selectedCategory,
    this.selectedDate,
    this.searchQuery = '',
    this.ghostMode = false,
  });

  final HomeDiscoveryData? discovery;
  final List<NearbyMember> members;
  final String selectedCity;
  final String? selectedCategory;
  final DateTime? selectedDate;
  final String searchQuery;
  final bool ghostMode;

  List<NearbyMember> get onlineMembers =>
      members.where((m) => m.isOnline).toList();

  List<NearbyMember> get offlineMembers =>
      members.where((m) => !m.isOnline).toList();

  List<HomeActivityPreview> get filteredActivities {
    final list = discovery?.activities ?? const [];
    return list.where((a) {
      final cityMatch =
          selectedCity == 'All cities' || a.city == selectedCity;
      final catMatch =
          selectedCategory == null || a.category == selectedCategory;
      final queryMatch = searchQuery.isEmpty ||
          a.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          a.area.toLowerCase().contains(searchQuery.toLowerCase());
      return cityMatch && catMatch && queryMatch;
    }).toList();
  }

  NearbyLoaded copyWith({
    HomeDiscoveryData? discovery,
    List<NearbyMember>? members,
    String? selectedCity,
    String? selectedCategory,
    bool clearCategory = false,
    DateTime? selectedDate,
    bool clearDate = false,
    String? searchQuery,
    bool? ghostMode,
  }) {
    return NearbyLoaded(
      discovery: discovery ?? this.discovery,
      members: members ?? this.members,
      selectedCity: selectedCity ?? this.selectedCity,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      selectedDate: clearDate ? null : (selectedDate ?? this.selectedDate),
      searchQuery: searchQuery ?? this.searchQuery,
      ghostMode: ghostMode ?? this.ghostMode,
    );
  }

  @override
  List<Object?> get props => [
        discovery,
        members,
        selectedCity,
        selectedCategory,
        selectedDate,
        searchQuery,
        ghostMode,
      ];
}

final class ApproachSentSuccess extends NearbyState {
  const ApproachSentSuccess(this.member);

  final NearbyMember member;

  @override
  List<Object?> get props => [member];
}

final class NearbyError extends NearbyState {
  const NearbyError(this.message, {this.reason});

  final String message;
  final String? reason;

  bool get isNotLive => reason == 'not-live';

  @override
  List<Object?> get props => [message, reason];
}

part of 'people_bloc.dart';

abstract class PeopleEvent extends Equatable {
  const PeopleEvent();

  @override
  List<Object?> get props => [];
}

/// Fired on page init — triggers the initial DB fetch + realtime subscription.
/// Carries [currentUserId] so we can exclude self from the list.
class LoadPeople extends PeopleEvent {
  final String currentUserId;

  const LoadPeople(this.currentUserId);

  @override
  List<Object?> get props => [currentUserId];
}

/// Fired by the search input — filters the in-memory list (no DB call).
class SearchPeople extends PeopleEvent {
  final String query;

  const SearchPeople(this.query);

  @override
  List<Object?> get props => [query];
}

/// Internal event — fired automatically by the Realtime stream listener.
/// Not triggered by the UI directly.
class PresenceUpdated extends PeopleEvent {
  final List<PeopleUser> users;

  const PresenceUpdated(this.users);

  @override
  List<Object?> get props => [users];
}

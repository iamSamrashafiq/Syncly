part of 'people_bloc.dart';

abstract class PeopleState extends Equatable {
  const PeopleState();

  @override
  List<Object?> get props => [];
}

class PeopleInitial extends PeopleState {}

class PeopleLoading extends PeopleState {}

class PeopleLoaded extends PeopleState {
  final List<PeopleUser> users;
  final String searchQuery;

  const PeopleLoaded(this.users, {this.searchQuery = ''});

  @override
  List<Object?> get props => [users, searchQuery];
}

class PeopleError extends PeopleState {
  final String message;

  const PeopleError(this.message);

  @override
  List<Object?> get props => [message];
}

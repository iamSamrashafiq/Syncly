import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/people_user_entity.dart';
import '../../domain/repositories/people_repository.dart';

part 'people_event.dart';
part 'people_state.dart';

// ─────────────────────────────────────────────────────────────────────────────
// BLOC FLOW EXPLANATION
// ─────────────────────────────────────────────────────────────────────────────
//
//  UI fires LoadPeople(currentUserId)
//       ↓
//  BLoC calls repository.fetchUsers()  →  Supabase SELECT + LEFT JOIN
//       ↓
//  BLoC emits PeopleLoaded(users)
//       ↓
//  BLoC subscribes to repository.watchPresence() stream
//       ↓
//  Supabase Realtime fires whenever user_presence changes
//       ↓
//  Stream emits new user list  →  BLoC emits PeopleLoaded(updatedUsers)
//       ↓
//  UI rebuilds automatically — green/grey dot updates live
//
// The StreamSubscription is stored so we can cancel it in close()
// to prevent memory leaks when the BLoC is disposed.
// ─────────────────────────────────────────────────────────────────────────────

class PeopleBloc extends Bloc<PeopleEvent, PeopleState> {
  final PeopleRepository _repository;

  // Keeps the full list for in-memory search filtering
  List<PeopleUser> _allUsers = [];

  // Holds the realtime stream subscription so we can cancel it on close
  StreamSubscription<List<PeopleUser>>? _presenceSubscription;

  PeopleBloc(this._repository) : super(PeopleInitial()) {
    on<LoadPeople>(_onLoadPeople);
    on<SearchPeople>(_onSearchPeople);
    on<PresenceUpdated>(_onPresenceUpdated); // fired by realtime stream
  }

  // ─── Task 9: Load users from Supabase ──────────────────────────────────────
  Future<void> _onLoadPeople(
    LoadPeople event,
    Emitter<PeopleState> emit,
  ) async {
    emit(PeopleLoading());
    try {
      // One-time fetch: gets all users with presence joined
      _allUsers = await _repository.fetchUsers(
        currentUserId: event.currentUserId,
      );
      emit(PeopleLoaded(List.from(_allUsers)));

      // Cancel any existing subscription before creating a new one
      await _presenceSubscription?.cancel();

      // Task 8: Subscribe to live presence changes
      // Every time someone's online status changes in the DB,
      // this stream emits → we fire a PresenceUpdated event → UI rebuilds
      _presenceSubscription = _repository
          .watchPresence(currentUserId: event.currentUserId)
          .listen(
            (updatedUsers) => add(PresenceUpdated(updatedUsers)),
            onError: (_) {}, // silently ignore stream errors
          );
    } catch (e) {
      emit(PeopleError(e.toString()));
    }
  }

  // ─── In-memory search (no extra DB call needed) ────────────────────────────
  void _onSearchPeople(
    SearchPeople event,
    Emitter<PeopleState> emit,
  ) {
    final query = event.query.toLowerCase().trim();
    if (query.isEmpty) {
      emit(PeopleLoaded(List.from(_allUsers)));
      return;
    }

    final filtered = _allUsers.where((user) {
      return user.name.toLowerCase().contains(query) ||
          user.status.toLowerCase().contains(query);
    }).toList();

    emit(PeopleLoaded(filtered, searchQuery: event.query));
  }

  // ─── Realtime presence update ──────────────────────────────────────────────
  void _onPresenceUpdated(
    PresenceUpdated event,
    Emitter<PeopleState> emit,
  ) {
    _allUsers = event.users; // keep master list fresh
    // Preserve active search filter if user is mid-search
    final currentState = state;
    if (currentState is PeopleLoaded && currentState.searchQuery.isNotEmpty) {
      final query = currentState.searchQuery.toLowerCase();
      final filtered = _allUsers
          .where((u) =>
              u.name.toLowerCase().contains(query) ||
              u.status.toLowerCase().contains(query))
          .toList();
      emit(PeopleLoaded(filtered, searchQuery: currentState.searchQuery));
    } else {
      emit(PeopleLoaded(List.from(_allUsers)));
    }
  }

  // ─── Cleanup ───────────────────────────────────────────────────────────────
  @override
  Future<void> close() async {
    // IMPORTANT: Always cancel stream subscriptions to avoid memory leaks.
    // This fires when the BLoC is removed from the widget tree.
    await _presenceSubscription?.cancel();
    return super.close();
  }
}

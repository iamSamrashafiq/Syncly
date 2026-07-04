import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/supabase_constants.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PHASE 6 — PRESENCE SERVICE (Tasks 23, 24, 25)
//
// This service listens to the app's lifecycle to automatically set
// is_online = true/false in the user_presence table.
//
// HOW WIDGETSbindingobserver WORKS:
//   Flutter exposes app lifecycle events through WidgetsBindingObserver.
//   By mixing it in and calling WidgetsBinding.instance.addObserver(this),
//   we get a callback (didChangeAppLifecycleState) whenever the app:
//     - AppLifecycleState.resumed   → app is in foreground (online)
//     - AppLifecycleState.paused    → app is backgrounded (offline)
//     - AppLifecycleState.detached  → app is closing (offline)
//
// Why a service instead of inside a BLoC?
//   Presence needs to stay alive across all pages. A singleton service
//   registered at the app root is the right pattern for cross-cutting concerns.
// ─────────────────────────────────────────────────────────────────────────────

class PresenceService with WidgetsBindingObserver {
  final SupabaseClient _client;
  String? _userId;

  PresenceService(this._client);

  /// Task 23 — Call after successful login/signup.
  /// Registers the lifecycle observer and sets user online.
  Future<void> initialize(String userId) async {
    _userId = userId;
    WidgetsBinding.instance.addObserver(this);
    await _setOnline(true);
  }

  /// Task 24 — Call on logout. Removes observer and sets offline.
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _setOnline(false);
    _userId = null;
  }

  /// Task 25 — Lifecycle callback.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _setOnline(true);
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        _setOnline(false);
        break;
      case AppLifecycleState.hidden:
        _setOnline(false);
        break;
    }
  }

  Future<void> _setOnline(bool isOnline) async {
    if (_userId == null) return;
    try {
      await _client
          .from(SupabaseConstants.userPresenceTable)
          .upsert({
            'user_id': _userId,
            'is_online': isOnline,
            'last_seen': DateTime.now().toIso8601String(),
          });
    } catch (_) {
      // Presence is non-critical — never crash the app over it
    }
  }
}

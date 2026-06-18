import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../features/auth/auth_controller.dart';
import '../../../features/habits/data/habit_repository.dart';
import '../../firebase/firebase_bootstrap.dart';
import '../../services/connectivity_service.dart';

/// Mirrors local data to Firestore under `users/{uid}/...` subcollections.
///
/// The local just_database is always the source of truth; this service pushes
/// rows flagged `synced = false` when Firebase is configured and the device is
/// online. It is a no-op otherwise, so callers can fire it unconditionally.
class SyncService {
  SyncService({
    required HabitRepository habitRepository,
    required AuthController auth,
    required ConnectivityService connectivity,
  }) : _habits = habitRepository,
       _auth = auth,
       _connectivity = connectivity;

  final HabitRepository _habits;
  final AuthController _auth;
  final ConnectivityService _connectivity;

  bool _busy = false;

  bool get _canSync =>
      FirebaseBootstrap.isReady && _connectivity.isOnline.value;

  CollectionReference<Map<String, dynamic>> _userCollection(String name) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(_auth.uid)
          .collection(name);

  /// Pushes any unsynced habits and logs to Firestore.
  Future<void> pushHabits() async {
    if (!_canSync || _busy) return;
    _busy = true;
    try {
      final habits = await _habits.unsyncedHabits();
      for (final habit in habits) {
        if (habit.id == null) continue;
        await _userCollection(
          'habits',
        ).doc(habit.id.toString()).set(habit.toMap(), SetOptions(merge: true));
        await _habits.markHabitSynced(habit.id!);
      }

      final logs = await _habits.unsyncedLogs();
      for (final log in logs) {
        if (log.id == null) continue;
        await _userCollection(
          'habit_logs',
        ).doc(log.id.toString()).set(log.toMap(), SetOptions(merge: true));
        await _habits.markLogSynced(log.id!);
      }
    } catch (e) {
      debugPrint('SyncService.pushHabits failed (will retry later): $e');
    } finally {
      _busy = false;
    }
  }

  /// Hook for connectivity changes — flush pending writes when back online.
  void start() {
    _connectivity.isOnline.addListener(() {
      if (_connectivity.isOnline.value) pushHabits();
    });
  }
}

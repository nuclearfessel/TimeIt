import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout_timer.dart';

class TimerStore extends ChangeNotifier {
  static const _key = 'timeit.workout_timers.v1';

  /// Set once the saved list has been put in the user's own order. Before
  /// this, the home screen sorted by last-edited, so the first load after
  /// the update keeps that order and saves it.
  static const _manualOrderKey = 'timeit.workout_timers.manual_order.v1';

  final List<WorkoutTimer> _timers = [];
  bool loaded = false;

  /// Timers in the user's order (top of the home screen first).
  List<WorkoutTimer> get timers => List.unmodifiable(_timers);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    _timers.clear();
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List<dynamic>;
      for (final item in list) {
        _timers.add(WorkoutTimer.fromJson(item as Map<String, dynamic>));
      }
    }
    if (prefs.getBool(_manualOrderKey) != true) {
      _timers.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      await _persist();
      await prefs.setBool(_manualOrderKey, true);
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_timers.map((t) => t.toJson()).toList());
    await prefs.setString(_key, encoded);
  }

  WorkoutTimer? byId(String id) {
    try {
      return _timers.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Saves a timer. An existing timer keeps its place in the list; a new one
  /// goes to the top.
  Future<void> upsert(WorkoutTimer timer) async {
    timer.updatedAt = DateTime.now();
    final index = _timers.indexWhere((t) => t.id == timer.id);
    if (index >= 0) {
      _timers[index] = timer;
    } else {
      _timers.insert(0, timer);
    }
    await _persist();
    notifyListeners();
  }

  /// Adds [timer] directly below the timer with [afterId] (used by Duplicate).
  Future<void> insertAfter(String afterId, WorkoutTimer timer) async {
    timer.updatedAt = DateTime.now();
    final index = _timers.indexWhere((t) => t.id == afterId);
    _timers.insert(index >= 0 ? index + 1 : 0, timer);
    await _persist();
    notifyListeners();
  }

  /// Moves a timer. [newIndex] is the final position (already adjusted for
  /// the removal), as given by `ReorderableListView.onReorderItem`.
  Future<void> reorder(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= _timers.length) return;
    final target = newIndex.clamp(0, _timers.length - 1);
    if (target == oldIndex) return;
    final item = _timers.removeAt(oldIndex);
    _timers.insert(target, item);
    notifyListeners();
    await _persist();
  }

  Future<void> delete(String id) async {
    _timers.removeWhere((t) => t.id == id);
    await _persist();
    notifyListeners();
  }
}

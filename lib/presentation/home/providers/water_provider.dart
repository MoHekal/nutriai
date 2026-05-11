import 'package:flutter_riverpod/flutter_riverpod.dart';

class WaterEntry {
  final DateTime time;
  final int ml;

  const WaterEntry({required this.time, required this.ml});
}

class WaterState {
  final int currentMl;
  final int targetMl;
  final List<WaterEntry> entries;
  final bool remindersEnabled;
  final int reminderIntervalMin;

  const WaterState({
    this.currentMl = 0,
    this.targetMl = 2500,
    this.entries = const [],
    this.remindersEnabled = false,
    this.reminderIntervalMin = 60,
  });

  /// Progress percentage clamped between 0.0 and 1.0.
  double get percentage => (currentMl / targetMl).clamp(0.0, 1.0);

  /// Number of glasses consumed (1 glass = 250 ml).
  int get glassesConsumed => (currentMl / 250).round();

  WaterState copyWith({
    int? currentMl,
    int? targetMl,
    List<WaterEntry>? entries,
    bool? remindersEnabled,
    int? reminderIntervalMin,
  }) {
    return WaterState(
      currentMl: currentMl ?? this.currentMl,
      targetMl: targetMl ?? this.targetMl,
      entries: entries ?? this.entries,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderIntervalMin: reminderIntervalMin ?? this.reminderIntervalMin,
    );
  }
}

class WaterNotifier extends StateNotifier<WaterState> {
  WaterNotifier() : super(const WaterState());

  void addWater(int ml) {
    final entry = WaterEntry(time: DateTime.now(), ml: ml);
    state = state.copyWith(
      currentMl: state.currentMl + ml,
      entries: [...state.entries, entry],
    );
  }

  void removeLastEntry() {
    if (state.entries.isEmpty) return;
    final lastEntry = state.entries.last;
    state = state.copyWith(
      currentMl: (state.currentMl - lastEntry.ml).clamp(0, 999999),
      entries: List.of(state.entries)..removeLast(),
    );
  }

  void setTarget(int ml) {
    state = state.copyWith(targetMl: ml);
  }

  void toggleReminders() {
    state = state.copyWith(remindersEnabled: !state.remindersEnabled);
  }

  void resetDay() {
    state = state.copyWith(currentMl: 0, entries: []);
  }
}

final waterProvider = StateNotifierProvider<WaterNotifier, WaterState>(
  (ref) => WaterNotifier(),
);

import 'package:equatable/equatable.dart';

class BodyMetric extends Equatable {
  final String id;
  final String userId;
  final DateTime recordedAt;
  final double? weightKg;
  final double? bodyFatPercentage;
  final double? waistCm;
  final double? sleepHours;
  final int? energyScore;
  final int? moodScore;
  final String? notes;

  const BodyMetric({
    required this.id,
    required this.userId,
    required this.recordedAt,
    this.weightKg,
    this.bodyFatPercentage,
    this.waistCm,
    this.sleepHours,
    this.energyScore,
    this.moodScore,
    this.notes,
  });

  /// Whether at least one measurable value is present.
  bool get hasData =>
      weightKg != null ||
      bodyFatPercentage != null ||
      waistCm != null ||
      sleepHours != null ||
      energyScore != null ||
      moodScore != null;

  /// Whether weight data is present.
  bool get hasWeight => weightKg != null;

  /// Whether body composition data (weight + body fat) is present.
  bool get hasComposition => weightKg != null && bodyFatPercentage != null;

  /// Estimated lean mass in kg, or null if composition data is incomplete.
  double? get leanMassKg {
    if (weightKg == null || bodyFatPercentage == null) return null;
    return weightKg! * (1 - bodyFatPercentage! / 100);
  }

  /// Estimated fat mass in kg, or null if composition data is incomplete.
  double? get fatMassKg {
    if (weightKg == null || bodyFatPercentage == null) return null;
    return weightKg! * (bodyFatPercentage! / 100);
  }

  BodyMetric copyWith({
    String? id,
    String? userId,
    DateTime? recordedAt,
    double? weightKg,
    double? bodyFatPercentage,
    double? waistCm,
    double? sleepHours,
    int? energyScore,
    int? moodScore,
    String? notes,
  }) {
    return BodyMetric(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      recordedAt: recordedAt ?? this.recordedAt,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPercentage: bodyFatPercentage ?? this.bodyFatPercentage,
      waistCm: waistCm ?? this.waistCm,
      sleepHours: sleepHours ?? this.sleepHours,
      energyScore: energyScore ?? this.energyScore,
      moodScore: moodScore ?? this.moodScore,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        recordedAt,
        weightKg,
        bodyFatPercentage,
        waistCm,
        sleepHours,
        energyScore,
        moodScore,
        notes,
      ];
}

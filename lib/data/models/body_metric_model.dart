import '../../domain/entities/body_metric.dart';

/// Data model for the Supabase `body_metrics` table.
class BodyMetricModel {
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
  final DateTime createdAt;

  const BodyMetricModel({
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
    required this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory BodyMetricModel.fromJson(Map<String, dynamic> json) {
    return BodyMetricModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      recordedAt: DateTime.parse(json['recorded_at'] as String),
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      bodyFatPercentage: (json['body_fat_percentage'] as num?)?.toDouble(),
      waistCm: (json['waist_cm'] as num?)?.toDouble(),
      sleepHours: (json['sleep_hours'] as num?)?.toDouble(),
      energyScore: json['energy_score'] as int?,
      moodScore: json['mood_score'] as int?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'recorded_at': recordedAt.toIso8601String(),
      'weight_kg': weightKg,
      'body_fat_percentage': bodyFatPercentage,
      'waist_cm': waistCm,
      'sleep_hours': sleepHours,
      'energy_score': energyScore,
      'mood_score': moodScore,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  BodyMetric toEntity() {
    return BodyMetric(
      id: id,
      userId: userId,
      recordedAt: recordedAt,
      weightKg: weightKg,
      bodyFatPercentage: bodyFatPercentage,
      waistCm: waistCm,
      sleepHours: sleepHours,
      energyScore: energyScore,
      moodScore: moodScore,
      notes: notes,
    );
  }

  static BodyMetricModel fromEntity(BodyMetric entity) {
    return BodyMetricModel(
      id: entity.id,
      userId: entity.userId,
      recordedAt: entity.recordedAt,
      weightKg: entity.weightKg,
      bodyFatPercentage: entity.bodyFatPercentage,
      waistCm: entity.waistCm,
      sleepHours: entity.sleepHours,
      energyScore: entity.energyScore,
      moodScore: entity.moodScore,
      notes: entity.notes,
      createdAt: DateTime.now(),
    );
  }
}

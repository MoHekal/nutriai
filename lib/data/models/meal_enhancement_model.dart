import '../../domain/entities/meal_enhancement.dart';

/// Data model for the Supabase `meal_enhancements` table.
class MealEnhancementModel {
  final String id;
  final String userId;
  final String mealId;
  final String suggestionText;
  final String reasonText;
  final String? expectedBenefit;
  final String? swapFrom;
  final String? swapTo;
  final double? calorieDelta;
  final double? proteinDelta;
  final bool? accepted;
  final DateTime? respondedAt;
  final DateTime createdAt;

  const MealEnhancementModel({
    required this.id,
    required this.userId,
    required this.mealId,
    required this.suggestionText,
    required this.reasonText,
    this.expectedBenefit,
    this.swapFrom,
    this.swapTo,
    this.calorieDelta,
    this.proteinDelta,
    this.accepted,
    this.respondedAt,
    required this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // JSON
  // ---------------------------------------------------------------------------

  factory MealEnhancementModel.fromJson(Map<String, dynamic> json) {
    return MealEnhancementModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      mealId: json['meal_id'] as String,
      suggestionText: json['suggestion_text'] as String? ?? '',
      reasonText: json['reason_text'] as String? ?? '',
      expectedBenefit: json['expected_benefit'] as String?,
      swapFrom: json['swap_from'] as String?,
      swapTo: json['swap_to'] as String?,
      calorieDelta: (json['calorie_delta'] as num?)?.toDouble(),
      proteinDelta: (json['protein_delta'] as num?)?.toDouble(),
      accepted: json['accepted'] as bool?,
      respondedAt: json['responded_at'] != null
          ? DateTime.parse(json['responded_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'meal_id': mealId,
      'suggestion_text': suggestionText,
      'reason_text': reasonText,
      'expected_benefit': expectedBenefit,
      'swap_from': swapFrom,
      'swap_to': swapTo,
      'calorie_delta': calorieDelta,
      'protein_delta': proteinDelta,
      'accepted': accepted,
      'responded_at': respondedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // Entity conversion
  // ---------------------------------------------------------------------------

  MealEnhancement toEntity() {
    return MealEnhancement(
      id: id,
      userId: userId,
      mealId: mealId,
      suggestionText: suggestionText,
      reasonText: reasonText,
      expectedBenefit: expectedBenefit,
      swapFrom: swapFrom,
      swapTo: swapTo,
      calorieDelta: calorieDelta,
      proteinDelta: proteinDelta,
      accepted: accepted,
      respondedAt: respondedAt,
      createdAt: createdAt,
    );
  }

  static MealEnhancementModel fromEntity(MealEnhancement entity) {
    return MealEnhancementModel(
      id: entity.id,
      userId: entity.userId,
      mealId: entity.mealId,
      suggestionText: entity.suggestionText,
      reasonText: entity.reasonText,
      expectedBenefit: entity.expectedBenefit,
      swapFrom: entity.swapFrom,
      swapTo: entity.swapTo,
      calorieDelta: entity.calorieDelta,
      proteinDelta: entity.proteinDelta,
      accepted: entity.accepted,
      respondedAt: entity.respondedAt,
      createdAt: entity.createdAt,
    );
  }
}

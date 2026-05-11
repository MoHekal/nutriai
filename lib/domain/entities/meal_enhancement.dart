import 'package:equatable/equatable.dart';

class MealEnhancement extends Equatable {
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

  const MealEnhancement({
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

  /// Whether the user has responded to this enhancement suggestion.
  bool get hasResponse => accepted != null;

  /// Whether the suggestion was accepted by the user.
  bool get isAccepted => accepted == true;

  /// Whether the suggestion was rejected by the user.
  bool get isRejected => accepted == false;

  /// Whether this is a pending (unanswered) suggestion.
  bool get isPending => accepted == null;

  /// Whether this enhancement suggests swapping one ingredient for another.
  bool get isSwapSuggestion =>
      swapFrom != null &&
      swapFrom!.isNotEmpty &&
      swapTo != null &&
      swapTo!.isNotEmpty;

  /// Returns a copy marked as accepted with the given timestamp.
  MealEnhancement accept(DateTime now) {
    return copyWith(accepted: true, respondedAt: now);
  }

  /// Returns a copy marked as rejected with the given timestamp.
  MealEnhancement reject(DateTime now) {
    return copyWith(accepted: false, respondedAt: now);
  }

  MealEnhancement copyWith({
    String? id,
    String? userId,
    String? mealId,
    String? suggestionText,
    String? reasonText,
    String? expectedBenefit,
    String? swapFrom,
    String? swapTo,
    double? calorieDelta,
    double? proteinDelta,
    bool? accepted,
    DateTime? respondedAt,
    DateTime? createdAt,
  }) {
    return MealEnhancement(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      mealId: mealId ?? this.mealId,
      suggestionText: suggestionText ?? this.suggestionText,
      reasonText: reasonText ?? this.reasonText,
      expectedBenefit: expectedBenefit ?? this.expectedBenefit,
      swapFrom: swapFrom ?? this.swapFrom,
      swapTo: swapTo ?? this.swapTo,
      calorieDelta: calorieDelta ?? this.calorieDelta,
      proteinDelta: proteinDelta ?? this.proteinDelta,
      accepted: accepted ?? this.accepted,
      respondedAt: respondedAt ?? this.respondedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        mealId,
        suggestionText,
        reasonText,
        expectedBenefit,
        swapFrom,
        swapTo,
        calorieDelta,
        proteinDelta,
        accepted,
        respondedAt,
        createdAt,
      ];
}

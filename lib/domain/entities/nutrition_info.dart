import 'package:equatable/equatable.dart';

class NutritionInfo extends Equatable {
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double? fiberG;
  final double? sugarG;

  const NutritionInfo({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG,
    this.sugarG,
  });

  /// A zeroed-out nutrition info, useful as an identity element for addition.
  static const empty = NutritionInfo(
    calories: 0,
    proteinG: 0,
    carbsG: 0,
    fatG: 0,
    fiberG: 0,
    sugarG: 0,
  );

  /// Whether every macro value is zero.
  bool get isEmpty =>
      calories == 0 &&
      proteinG == 0 &&
      carbsG == 0 &&
      fatG == 0 &&
      (fiberG ?? 0) == 0 &&
      (sugarG ?? 0) == 0;

  bool get isNotEmpty => !isEmpty;

  /// Total macronutrient grams (protein + carbs + fat).
  double get totalMacrosG => proteinG + carbsG + fatG;

  /// Adds two [NutritionInfo] instances together, summing each field.
  /// Nullable fields are added when at least one side is non-null.
  NutritionInfo operator +(NutritionInfo other) {
    return NutritionInfo(
      calories: calories + other.calories,
      proteinG: proteinG + other.proteinG,
      carbsG: carbsG + other.carbsG,
      fatG: fatG + other.fatG,
      fiberG: _addNullable(fiberG, other.fiberG),
      sugarG: _addNullable(sugarG, other.sugarG),
    );
  }

  /// Scales every field by the given [factor].
  NutritionInfo operator *(double factor) {
    return NutritionInfo(
      calories: calories * factor,
      proteinG: proteinG * factor,
      carbsG: carbsG * factor,
      fatG: fatG * factor,
      fiberG: fiberG != null ? fiberG! * factor : null,
      sugarG: sugarG != null ? sugarG! * factor : null,
    );
  }

  /// Returns a copy with the given fields replaced.
  NutritionInfo copyWith({
    double? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    double? sugarG,
  }) {
    return NutritionInfo(
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: fiberG ?? this.fiberG,
      sugarG: sugarG ?? this.sugarG,
    );
  }

  static double? _addNullable(double? a, double? b) {
    if (a == null && b == null) return null;
    return (a ?? 0) + (b ?? 0);
  }

  @override
  List<Object?> get props => [calories, proteinG, carbsG, fatG, fiberG, sugarG];
}

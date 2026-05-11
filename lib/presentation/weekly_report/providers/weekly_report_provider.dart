import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/weekly_report.dart';

final weeklyReportProvider = Provider<WeeklyReport>((ref) {
  final now = DateTime.now();
  final weekStart = now.subtract(Duration(days: now.weekday - 1));
  final weekEnd = weekStart.add(const Duration(days: 6));

  return WeeklyReport(
    id: 'report-1',
    userId: 'mock-user',
    weekStart: weekStart,
    weekEnd: weekEnd,
    adherenceScore: 82,
    mainFocus: 'Increase protein intake consistency',
    reportText:
        'Great week overall! You maintained consistent meal logging with 3+ meals tracked '
        'on 6 out of 7 days. Your calorie adherence averaged 94% this week, which is excellent. '
        'Protein intake was strong on training days but dropped on rest days - try keeping a '
        'protein shake or Greek yogurt as a daily staple. Your workout frequency of 4 sessions '
        'this week aligns perfectly with your muscle gain goal. The combination of strength '
        'training and proper nutrition is showing results in your body composition.',
    highlights: [
      'Hit protein target 5 out of 7 days',
      'Logged meals consistently every day',
      'Completed all 4 planned workout sessions',
      'Average calorie adherence at 94%',
      'Maintained 12-day tracking streak',
    ],
    improvements: [
      'Protein intake dropped below target on rest days',
      'Weekend dinner portions were 20% above target',
      'Only 1.5L water average on non-training days',
      'Late-night snacking on Thursday and Saturday',
    ],
    reportJson: {
      'avg_calories': 2000,
      'avg_protein': 132,
      'avg_carbs': 210,
      'avg_fat': 65,
      'total_workouts': 4,
      'total_workout_minutes': 180,
      'total_calories_burned': 1240,
      'days_on_target': 5,
      'protein_hit_days': 5,
      'meal_log_rate': 0.95,
      'focus_suggestions': [
        'Keep protein shakes stocked for rest days',
        'Pre-portion weekend dinner ingredients',
        'Set water intake reminders for non-training days',
        'Prepare healthy late-night snack options in advance',
      ],
    },
    createdAt: now,
  );
});

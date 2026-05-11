abstract class AppConstants {
  static const String appName = 'NutriAI';
  static const String appVersion = '1.0.0';

  // API
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration aiTimeout = Duration(seconds: 60);

  // Limits
  static const int maxMealPhotosPerDay = 50;
  static const int maxInsightsPerDay = 3;
  static const int weeklyReportDays = 7;

  // Defaults
  static const int defaultCalorieTarget = 2000;
  static const int defaultProteinTarget = 120;
  static const int defaultCarbTarget = 250;
  static const int defaultFatTarget = 65;
  static const int defaultWorkoutTarget = 3;

  // AI Models
  static const String claudeModel = 'claude-sonnet-4-20250514';
  static const String openaiModel = 'gpt-4o';
  static const String openaiVisionModel = 'gpt-4o';
  static const String deepseekModel = 'deepseek-reasoner';
  static const String deepseekChatModel = 'deepseek-chat';

  // Storage
  static const String mealPhotosBucket = 'meal-photos';
  static const String avatarsBucket = 'avatars';
}

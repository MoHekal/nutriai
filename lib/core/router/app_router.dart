import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../presentation/auth/screens/login_screen.dart';
import '../../presentation/auth/screens/register_screen.dart';
import '../../presentation/chat/screens/chat_screen.dart';
import '../../presentation/home/screens/home_screen.dart';
import '../../presentation/meals/screens/meal_detail_screen.dart';
import '../../presentation/meals/screens/meal_enhancement_screen.dart';
import '../../presentation/meals/screens/meal_log_screen.dart';
import '../../presentation/meals/screens/photo_analysis_screen.dart';
import '../../presentation/meals/screens/text_meal_input_screen.dart';
import '../../presentation/onboarding/screens/onboarding_screen.dart';
import '../../presentation/progress/screens/progress_screen.dart';
import '../../presentation/settings/screens/settings_screen.dart';
import '../../presentation/shell/main_shell.dart';
import '../../presentation/weekly_report/screens/weekly_report_screen.dart';
import '../../presentation/workouts/screens/workout_log_screen.dart';
import '../../presentation/workouts/screens/workout_templates_screen.dart';
import 'route_names.dart';

bool _isSupabaseInitialized() {
  try {
    Supabase.instance.client;
    return true;
  } catch (_) {
    return false;
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.home,
    redirect: (context, state) {
      // Skip auth redirect if Supabase is not configured (demo mode)
      final isSupabaseConfigured = _isSupabaseInitialized();
      if (!isSupabaseConfigured) return null;

      final session = Supabase.instance.client.auth.currentSession;
      final isAuth = session != null;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');
      if (!isAuth && !isAuthRoute) {
        return RouteNames.login;
      }
      if (isAuth && isAuthRoute) {
        return RouteNames.home;
      }
      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Onboarding
      GoRoute(
        path: RouteNames.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: RouteNames.home,
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: RouteNames.meals,
            name: 'meals',
            builder: (context, state) => const MealLogScreen(),
            routes: [
              GoRoute(
                path: 'photo',
                name: 'meal-photo',
                builder: (context, state) => const PhotoAnalysisScreen(),
              ),
              GoRoute(
                path: 'text',
                name: 'meal-text',
                builder: (context, state) => const TextMealInputScreen(),
              ),
              GoRoute(
                path: ':id',
                name: 'meal-detail',
                builder: (context, state) => MealDetailScreen(
                  mealId: state.pathParameters['id']!,
                ),
              ),
              GoRoute(
                path: ':id/enhance',
                name: 'meal-enhance',
                builder: (context, state) => MealEnhancementScreen(
                  mealId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: RouteNames.workouts,
            name: 'workouts',
            builder: (context, state) => const WorkoutLogScreen(),
            routes: [
              GoRoute(
                path: 'templates',
                name: 'workout-templates',
                builder: (context, state) =>
                    const WorkoutTemplatesScreen(),
              ),
            ],
          ),
          GoRoute(
            path: RouteNames.progress,
            name: 'progress',
            builder: (context, state) => const ProgressScreen(),
          ),
          GoRoute(
            path: RouteNames.chat,
            name: 'chat',
            builder: (context, state) => const ChatScreen(),
          ),
          GoRoute(
            path: RouteNames.settings,
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),

      // Weekly report (accessible via button, outside the shell)
      GoRoute(
        path: RouteNames.report,
        name: 'report',
        builder: (context, state) => const WeeklyReportScreen(),
      ),
    ],
  );
});

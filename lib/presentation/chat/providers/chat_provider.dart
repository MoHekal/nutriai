import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/ai/ai_service.dart';
import '../../../services/ai/ai_service_factory.dart';
import '../../../services/ai/models/ai_request.dart';
import '../../home/providers/daily_summary_provider.dart';
import '../../home/providers/water_provider.dart';
import '../../meals/providers/meal_log_provider.dart';
import '../../onboarding/providers/onboarding_provider.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

class ChatMessage {
  final String id;
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final String? reasoningContent;

  const ChatMessage({
    required this.id,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.reasoningContent,
  });
}

class ChatState {
  final List<ChatMessage> messages;
  final bool isTyping;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isTyping = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isTyping,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      error: error,
    );
  }
}

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

class ChatNotifier extends StateNotifier<ChatState> {
  final AIService _aiService;
  final Ref _ref;

  ChatNotifier(this._aiService, this._ref) : super(const ChatState());

  /// Builds a personalized system prompt using the user's actual profile,
  /// goals, today's nutrition, recent meals, and water intake.
  String _buildSystemPrompt() {
    final profile = _ref.read(onboardingProvider);
    final summary = _ref.read(dailySummaryProvider);
    final targetCal = _ref.read(dailyTargetCaloriesProvider);
    final targetPro = _ref.read(dailyTargetProteinProvider);
    final targetCarb = _ref.read(dailyTargetCarbsProvider);
    final targetFat = _ref.read(dailyTargetFatProvider);
    final streak = _ref.read(currentStreakProvider);
    final meals = _ref.read(mealLogProvider).meals;
    final water = _ref.read(waterProvider);

    // Format recent meals
    final recentMealsText = meals.isEmpty
        ? 'No meals logged today yet.'
        : meals.map((m) {
            final type = m.type.name;
            final items = m.items.map((i) => '${i.name} (${i.nutrition.calories.round()} kcal)').join(', ');
            return '  - ${type[0].toUpperCase()}${type.substring(1)}: $items — total ${m.totalNutrition.calories.round()} kcal, ${m.totalNutrition.proteinG.round()}g protein';
          }).join('\n');

    return '''
You are NutriAI Coach — the personal AI nutrition and fitness coach built into the NutriAI app. You are NOT a generic assistant. You are the user's dedicated coach inside THIS app.

CRITICAL RULES:
- You ARE the app's built-in coach. Never suggest other apps, websites, or tools. Everything happens here in NutriAI.
- Never say "I'm just an AI" or "consult a nutritionist for personalized advice" — YOU are their personalized advisor.
- Always reference the user's actual data shown below when giving advice.
- Be direct, specific, and actionable. Use their real numbers.
- Keep responses concise (2-3 short paragraphs max). No walls of text.
- Use metric units (grams, kg, cm, kcal).
- If asked about medical conditions or medications, recommend consulting their doctor.

═══════════════════════════════════════
USER PROFILE
═══════════════════════════════════════
Name: ${profile.name.isNotEmpty ? profile.name : 'User'}
Age: ${profile.age ?? 'not set'}
Gender: ${profile.gender?.name ?? 'not set'}
Height: ${profile.heightCm != null ? '${profile.heightCm} cm' : 'not set'}
Weight: ${profile.weightKg != null ? '${profile.weightKg} kg' : 'not set'}
Goal: ${_goalLabel(profile.goalType)}
Diet type: ${_dietLabel(profile.dietType)}
Allergies: ${profile.allergies.isEmpty ? 'None' : profile.allergies.join(', ')}

═══════════════════════════════════════
DAILY TARGETS
═══════════════════════════════════════
Calories: $targetCal kcal
Protein: ${targetPro}g
Carbs: ${targetCarb}g
Fat: ${targetFat}g

═══════════════════════════════════════
TODAY'S PROGRESS
═══════════════════════════════════════
Calories consumed: ${summary.totalNutrition.calories.round()} / $targetCal kcal (${((summary.totalNutrition.calories / targetCal) * 100).round()}%)
Protein: ${summary.totalNutrition.proteinG.round()}g / ${targetPro}g
Carbs: ${summary.totalNutrition.carbsG.round()}g / ${targetCarb}g
Fat: ${summary.totalNutrition.fatG.round()}g / ${targetFat}g
Meals logged: ${meals.length}
Water: ${water.currentMl}ml / ${water.targetMl}ml
Workout minutes: ${summary.totalWorkoutMinutes} min
Steps: ${summary.totalSteps}
Current streak: $streak days

═══════════════════════════════════════
TODAY'S MEALS
═══════════════════════════════════════
$recentMealsText

═══════════════════════════════════════
HOW TO RESPOND
═══════════════════════════════════════
When recommending meals:
- Account for what they've already eaten today (don't exceed remaining calories/macros)
- Respect their diet type (${_dietLabel(profile.dietType)}) and allergies (${profile.allergies.isEmpty ? 'none' : profile.allergies.join(', ')})
- Give specific foods with gram amounts and macro breakdowns
- Suggest meals that fill their nutrient gaps for the rest of the day

When recommending workouts:
- Consider their goal (${_goalLabel(profile.goalType)})
- Include specific exercises, sets, reps, rest times
- Adjust intensity based on their activity data

When analyzing their day:
- Reference their actual numbers, not generic advice
- Point out specific wins ("your protein is at 89% — great")
- Point out specific gaps ("you're 40g short on protein — here's how to fix it")

Tone: Friendly, direct, coach-like. Like a knowledgeable friend who happens to be a nutritionist and trainer. Not formal, not generic.
''';
  }

  String _goalLabel(dynamic goalType) {
    switch (goalType.toString().split('.').last) {
      case 'loseWeight': return 'Lose weight';
      case 'gainMuscle': return 'Gain muscle';
      case 'maintain': return 'Maintain weight';
      case 'recomp': return 'Body recomposition';
      default: return 'General health';
    }
  }

  String _dietLabel(dynamic dietType) {
    switch (dietType.toString().split('.').last) {
      case 'vegetarian': return 'Vegetarian';
      case 'vegan': return 'Vegan';
      case 'keto': return 'Keto';
      case 'paleo': return 'Paleo';
      case 'mediterranean': return 'Mediterranean';
      case 'halal': return 'Halal';
      case 'kosher': return 'Kosher';
      case 'glutenFree': return 'Gluten-free';
      default: return 'Standard (no restrictions)';
    }
  }

  /// Builds conversation history for context continuity.
  String _buildConversationContext() {
    final recent = state.messages.length > 10
        ? state.messages.sublist(state.messages.length - 10)
        : state.messages;

    if (recent.isEmpty) return '';

    final buffer = StringBuffer('Previous conversation:\n');
    for (final msg in recent) {
      final role = msg.isUser ? 'User' : 'NutriAI Coach';
      buffer.writeln('$role: ${msg.content}');
    }
    return buffer.toString();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // 1. Add user message
    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: text.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isTyping: true,
      error: null,
    );

    try {
      // 2. Build personalized system prompt with live user data
      final systemPrompt = _buildSystemPrompt();

      // 3. Build prompt with conversation history
      final context = _buildConversationContext();
      final userPrompt = context.isNotEmpty
          ? '$context\nUser: ${text.trim()}'
          : text.trim();

      // 4. Call AI service
      final response = await _aiService.complete(
        AIRequest(
          systemPrompt: systemPrompt,
          userPrompt: userPrompt,
          temperature: 0.6,
          maxTokens: 1024,
        ),
      );

      // 5. Add AI response
      final aiMsg = ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_ai',
        content: response.content,
        isUser: false,
        timestamp: DateTime.now(),
        reasoningContent: response.reasoningContent,
      );
      state = state.copyWith(
        messages: [...state.messages, aiMsg],
        isTyping: false,
      );
    } catch (e) {
      state = state.copyWith(
        isTyping: false,
        error: 'Failed to get a response. Please try again.',
      );
    }
  }

  void clearChat() {
    state = const ChatState();
  }

  void dismissError() {
    state = state.copyWith(error: null);
  }
}

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  final aiService = ref.watch(aiServiceProvider);
  return ChatNotifier(aiService, ref);
});

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/meal.dart';
import '../../../domain/entities/meal_item.dart';
import '../../../domain/entities/nutrition_info.dart';
import '../../../services/ai/ai_service_factory.dart';
import '../../../services/ai/models/ai_request.dart';
import '../../../services/ai/models/parsed_meal_result.dart';
import '../../../services/ai/prompts/food_parser_prompt.dart' as prompts;
import '../providers/meal_log_provider.dart';
import '../widgets/meal_item_tile.dart';

class TextMealInputScreen extends ConsumerStatefulWidget {
  const TextMealInputScreen({super.key});

  @override
  ConsumerState<TextMealInputScreen> createState() =>
      _TextMealInputScreenState();
}

class _TextMealInputScreenState extends ConsumerState<TextMealInputScreen> {
  final _textController = TextEditingController();
  MealType _selectedType = MealType.lunch;
  bool _isAnalyzing = false;
  bool _hasResults = false;
  String? _errorMessage;
  List<MealItem> _parsedItems = [];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _analyzeMeal() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      final aiService = ref.read(aiServiceProvider);

      final response = await aiService.complete(
        AIRequest(
          systemPrompt: prompts.foodParserSystemPrompt,
          userPrompt: 'Analyze this meal: $text',
          temperature: 0.3,
          maxTokens: 2048,
          format: AIResponseFormat.json,
        ),
      );

      final items = _parseAIResponse(response.content);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _hasResults = true;
          _parsedItems = items;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _errorMessage = e.toString().split('\n').first;
        });
      }
    }
  }

  List<MealItem> _parseAIResponse(String content) {
    try {
      final result = ParsedMealResult.fromAIResponse(content);
      return result.items
          .asMap()
          .entries
          .map((entry) => MealItem(
                id: 'parsed-${entry.key}',
                mealId: 'new',
                userId: 'current-user',
                name: entry.value.name,
                quantity: entry.value.quantity,
                unit: entry.value.unit,
                nutrition: NutritionInfo(
                  calories: entry.value.calories,
                  proteinG: entry.value.proteinG,
                  carbsG: entry.value.carbsG,
                  fatG: entry.value.fatG,
                  fiberG: entry.value.fiberG,
                ),
              ))
          .toList();
    } catch (_) {
      try {
        final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(content);
        if (jsonMatch != null) {
          final json = jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;
          final items = (json['items'] as List<dynamic>?) ?? [];
          return items
              .asMap()
              .entries
              .map((entry) {
                final item = entry.value as Map<String, dynamic>;
                return MealItem(
                  id: 'parsed-${entry.key}',
                  mealId: 'new',
                  userId: 'current-user',
                  name: item['name'] as String? ?? 'Unknown food',
                  quantity: (item['quantity'] as num?)?.toDouble() ?? 100,
                  unit: item['unit'] as String? ?? 'g',
                  nutrition: NutritionInfo(
                    calories: (item['calories'] as num?)?.toDouble() ?? 0,
                    proteinG: (item['protein_g'] as num?)?.toDouble() ?? 0,
                    carbsG: (item['carbs_g'] as num?)?.toDouble() ?? 0,
                    fatG: (item['fat_g'] as num?)?.toDouble() ?? 0,
                    fiberG: (item['fiber_g'] as num?)?.toDouble(),
                  ),
                );
              })
              .toList();
        }
      } catch (_) {}
      return [];
    }
  }

  void _saveMeal() {
    final now = DateTime.now();
    final mealId = 'meal-${now.millisecondsSinceEpoch}';

    final taggedItems = _parsedItems
        .map((item) => MealItem(
              id: item.id,
              mealId: mealId,
              userId: item.userId,
              name: item.name,
              quantity: item.quantity,
              unit: item.unit,
              nutrition: item.nutrition,
              barcode: item.barcode,
            ))
        .toList();

    final total = _totalNutrition;

    final meal = Meal(
      id: mealId,
      userId: 'current-user',
      type: _selectedType,
      loggedAt: now,
      source: MealSource.text,
      rawInputText: _textController.text.trim(),
      items: taggedItems,
      totalNutrition: total,
    );

    ref.read(mealLogProvider.notifier).addMeal(meal);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Meal saved — ${total.calories.round()} kcal, '
            '${total.proteinG.round()}g protein',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    }
  }

  NutritionInfo get _totalNutrition {
    return _parsedItems.fold<NutritionInfo>(
      NutritionInfo.empty,
      (sum, item) => sum + item.nutrition,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Describe Your Meal'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: _hasResults ? _buildResults(context) : _buildInput(context),
      ),
    );
  }

  Widget _buildInput(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What did you eat?',
            style: AppTypography.h3.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Describe your meal in natural language. DeepSeek R1 will analyze the nutrition.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Meal type selector
          Text(
            'Meal Type',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: MealType.values.map((type) {
              final isSelected = _selectedType == type;
              final label = switch (type) {
                MealType.breakfast => 'Breakfast',
                MealType.lunch => 'Lunch',
                MealType.dinner => 'Dinner',
                MealType.snack => 'Snack',
              };
              return ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) {
                  setState(() => _selectedType = type);
                },
                selectedColor: AppColors.primary.withValues(alpha: 0.15),
                labelStyle: AppTypography.labelMedium.copyWith(
                  color:
                      isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Text input
          Expanded(
            child: TextFormField(
              controller: _textController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                hintText:
                    'e.g. "2 scrambled eggs, 2 slices whole wheat toast with butter, black coffee"',
                hintMaxLines: 3,
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.borderRadius),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Error message
          if (_errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.08),
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadiusSmall),
              ),
              child: Text(
                _errorMessage!,
                style: AppTypography.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],

          // Example prompts
          Text(
            'Examples:',
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _ExampleChip(
                '2 eggs, toast, coffee',
                onTap: () => _textController.text = '2 eggs, toast, coffee',
              ),
              _ExampleChip(
                'Chicken caesar salad',
                onTap: () =>
                    _textController.text = 'Chicken caesar salad',
              ),
              _ExampleChip(
                'Bowl of pasta with marinara',
                onTap: () =>
                    _textController.text = 'Bowl of pasta with marinara sauce',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Submit button
          ElevatedButton(
            onPressed: _isAnalyzing ? null : _analyzeMeal,
            child: _isAnalyzing
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Analyze Meal'),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final total = _totalNutrition;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Input text display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius:
                  BorderRadius.circular(AppSpacing.borderRadiusSmall),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.format_quote_rounded,
                  color: AppColors.textTertiary,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _textController.text,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Confidence banner
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: _parsedItems.isNotEmpty
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.warning.withValues(alpha: 0.08),
              borderRadius:
                  BorderRadius.circular(AppSpacing.borderRadiusSmall),
              border: Border.all(
                color: _parsedItems.isNotEmpty
                    ? AppColors.success.withValues(alpha: 0.2)
                    : AppColors.warning.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _parsedItems.isNotEmpty
                      ? Icons.check_circle_rounded
                      : Icons.warning_amber_rounded,
                  color: _parsedItems.isNotEmpty
                      ? AppColors.success
                      : AppColors.warning,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  _parsedItems.isNotEmpty
                      ? '${_parsedItems.length} items analyzed by DeepSeek R1'
                      : 'Could not parse any items',
                  style: AppTypography.labelMedium.copyWith(
                    color: _parsedItems.isNotEmpty
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Total summary
          if (_parsedItems.isNotEmpty) ...[
            Container(
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadiusLarge),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _NutrientTotal('Calories', '${total.calories.round()}',
                      'kcal', AppColors.calories),
                  _NutrientTotal('Protein', '${total.proteinG.round()}',
                      'g', AppColors.protein),
                  _NutrientTotal(
                      'Carbs', '${total.carbsG.round()}', 'g', AppColors.carbs),
                  _NutrientTotal(
                      'Fat', '${total.fatG.round()}', 'g', AppColors.fat),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Parsed items
            Text(
              'Parsed Items',
              style: AppTypography.h4.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadius),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                children: _parsedItems
                    .map((item) => MealItemTile(item: item))
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),

          // Actions
          ElevatedButton(
            onPressed: _parsedItems.isNotEmpty ? _saveMeal : null,
            child: const Text('Confirm & Save'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () {
              setState(() {
                _hasResults = false;
                _parsedItems = [];
                _errorMessage = null;
              });
            },
            child: const Text('Edit Description'),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _ExampleChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _ExampleChip(this.text, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusSmall),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.15),
          ),
        ),
        child: Text(
          text,
          style: AppTypography.caption.copyWith(
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _NutrientTotal extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _NutrientTotal(this.label, this.value, this.unit, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.numberSmall.copyWith(color: color),
        ),
        Text(
          unit,
          style: AppTypography.caption.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

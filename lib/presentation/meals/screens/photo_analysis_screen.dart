import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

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
import '../../../services/storage/local_photo_storage.dart';
import '../providers/meal_log_provider.dart';
import '../widgets/meal_item_tile.dart';

class PhotoAnalysisScreen extends ConsumerStatefulWidget {
  const PhotoAnalysisScreen({super.key});

  @override
  ConsumerState<PhotoAnalysisScreen> createState() =>
      _PhotoAnalysisScreenState();
}

class _PhotoAnalysisScreenState extends ConsumerState<PhotoAnalysisScreen> {
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  bool _isAnalyzing = false;
  bool _hasResults = false;
  String? _errorMessage;
  String _statusMessage = 'Analyzing your meal...';
  List<MealItem> _parsedItems = [];
  String? _visionDescription;
  MealType _selectedMealType = MealType.lunch;

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _selectedImage = image;
        _imageBytes = bytes;
        _isAnalyzing = true;
        _hasResults = false;
        _errorMessage = null;
        _statusMessage = 'Identifying foods with AI vision...';
      });

      await _analyzeImage(image);
    }
  }

  Future<void> _analyzeImage(XFile image) async {
    try {
      final aiService = ref.read(aiServiceProvider);
      final imageBytes = await image.readAsBytes();

      // The DeepSeek service handles the two-stage pipeline internally:
      // Stage 1: LLaVA identifies foods from the photo
      // Stage 2: DeepSeek R1 calculates nutrition
      setState(() {
        _statusMessage = 'Identifying foods with AI vision...';
      });

      final response = await aiService.completeWithImage(
        AIRequest(
          systemPrompt: prompts.foodParserSystemPrompt,
          userPrompt: 'Analyze the food items visible in this meal photo. Identify each item, estimate portions, and provide nutritional breakdown.',
          temperature: 0.3,
          maxTokens: 2048,
          format: AIResponseFormat.json,
        ),
        imageBytes,
      );

      // Extract vision description from reasoning content
      if (response.reasoningContent != null &&
          response.reasoningContent!.startsWith('Vision (LLaVA):')) {
        _visionDescription = response.reasoningContent!
            .split('\n\n')
            .first
            .replaceFirst('Vision (LLaVA): ', '');
      }

      // Parse the nutrition JSON response
      final parsed = _parseAIResponse(response.content);

      if (mounted) {
        setState(() {
          _parsedItems = parsed;
          _isAnalyzing = false;
          _hasResults = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _errorMessage = 'Analysis failed: ${e.toString().split('\n').first}';
        });
      }
    }
  }

  List<MealItem> _parseAIResponse(String content) {
    try {
      // Try parsing as structured ParsedMealResult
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
      // Fallback: try to extract JSON manually from the response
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
      } catch (_) {
        // Ignore parse errors
      }
      return [];
    }
  }

  Future<void> _saveMeal() async {
    final now = DateTime.now();
    final mealId = 'meal-${now.millisecondsSinceEpoch}';

    // Save photo bytes to storage (keyed by mealId)
    if (_imageBytes != null) {
      final storage = ref.read(localPhotoStorageProvider);
      await storage.saveMealPhoto(mealId, _imageBytes!);
    }

    // Re-tag items with the new meal ID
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

    final meal = Meal(
      id: mealId,
      userId: 'current-user',
      type: _selectedMealType,
      loggedAt: now,
      source: MealSource.photo,
      items: taggedItems,
      totalNutrition: _totalNutrition,
      confidenceScore: 0.85,
      photoUrl: mealId, // use mealId as key to look up bytes
    );

    ref.read(mealLogProvider.notifier).addMeal(meal);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Meal saved — ${_totalNutrition.calories.round()} kcal, '
            '${_totalNutrition.proteinG.round()}g protein',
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
        title: const Text('Photo Analysis'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: _selectedImage == null
            ? _buildImagePicker(context)
            : _isAnalyzing
                ? _buildAnalyzing()
                : _errorMessage != null
                    ? _buildError(context)
                    : _hasResults
                        ? _buildResults(context)
                        : _buildImagePicker(context),
      ),
    );
  }

  Widget _buildImagePicker(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              color: AppColors.primary,
              size: 56,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Take a photo of your meal',
            style: AppTypography.h3.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'LLaVA identifies the food, then DeepSeek R1 calculates the nutrition.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: () => _pickImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_rounded),
            label: const Text('Take Photo'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => _pickImage(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_rounded),
            label: const Text('Choose from Gallery'),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _buildAnalyzing() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 64,
              height: 64,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              _statusMessage,
              style: AppTypography.h3.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'LLaVA vision model is identifying your food,\nthen DeepSeek R1 will calculate the macros.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.error, size: 64),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Analysis Failed',
              style: AppTypography.h3.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              _errorMessage!,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Make sure Ollama is running with LLaVA and DeepSeek R1 models.',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedImage = null;
                  _errorMessage = null;
                });
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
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
          // Vision description (what LLaVA saw)
          if (_visionDescription != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.06),
                borderRadius:
                    BorderRadius.circular(AppSpacing.borderRadiusSmall),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.visibility_rounded,
                      color: AppColors.accent, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LLaVA Vision',
                          style: AppTypography.labelMedium
                              .copyWith(color: AppColors.accent),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _visionDescription!,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],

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
                      ? '${_parsedItems.length} items detected by DeepSeek R1'
                      : 'No items could be identified',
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
                  _NutrientTotal('Carbs', '${total.carbsG.round()}', 'g',
                      AppColors.carbs),
                  _NutrientTotal(
                      'Fat', '${total.fatG.round()}', 'g', AppColors.fat),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Detected items
            Text(
              'Detected Items',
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

          // Meal type selector
          Text(
            'Meal Type',
            style: AppTypography.labelLarge.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: MealType.values.map((type) {
              final isSelected = _selectedMealType == type;
              final label = type.name[0].toUpperCase() + type.name.substring(1);
              return ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) {
                  setState(() => _selectedMealType = type);
                },
                selectedColor: AppColors.primary.withValues(alpha: 0.15),
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Action buttons
          ElevatedButton(
            onPressed: _parsedItems.isNotEmpty
                ? () async {
                    await _saveMeal();
                  }
                : null,
            child: const Text('Confirm & Save'),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () {
              setState(() {
                _selectedImage = null;
                _hasResults = false;
                _parsedItems = [];
                _visionDescription = null;
                _errorMessage = null;
              });
            },
            child: const Text('Retake Photo'),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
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

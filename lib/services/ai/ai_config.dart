import 'ai_provider_enum.dart';

/// Central configuration for the AI abstraction layer.
///
/// Holds API keys, model identifiers, and the currently active provider.
/// Typically constructed once from environment variables at app startup.
class AIConfig {
  final String claudeApiKey;
  final String openaiApiKey;
  final String deepseekApiKey;
  final AIProvider activeProvider;
  final String claudeModel;
  final String openaiModel;
  final String deepseekModel;
  final String deepseekBaseUrl;

  const AIConfig({
    required this.claudeApiKey,
    required this.openaiApiKey,
    required this.deepseekApiKey,
    this.activeProvider = AIProvider.deepseek,
    this.claudeModel = 'claude-sonnet-4-20250514',
    this.openaiModel = 'gpt-4o',
    this.deepseekModel = 'deepseek-r1:14b',
    this.deepseekBaseUrl = 'http://localhost:11434',
  });

  /// Convenience: returns the model string for the currently active provider.
  String get activeModel {
    switch (activeProvider) {
      case AIProvider.claude:
        return claudeModel;
      case AIProvider.openai:
        return openaiModel;
      case AIProvider.deepseek:
        return deepseekModel;
    }
  }

  /// Returns the API key for the currently active provider.
  String get activeApiKey {
    switch (activeProvider) {
      case AIProvider.claude:
        return claudeApiKey;
      case AIProvider.openai:
        return openaiApiKey;
      case AIProvider.deepseek:
        return deepseekApiKey;
    }
  }

  AIConfig copyWith({
    String? claudeApiKey,
    String? openaiApiKey,
    String? deepseekApiKey,
    AIProvider? activeProvider,
    String? claudeModel,
    String? openaiModel,
    String? deepseekModel,
    String? deepseekBaseUrl,
  }) {
    return AIConfig(
      claudeApiKey: claudeApiKey ?? this.claudeApiKey,
      openaiApiKey: openaiApiKey ?? this.openaiApiKey,
      deepseekApiKey: deepseekApiKey ?? this.deepseekApiKey,
      activeProvider: activeProvider ?? this.activeProvider,
      claudeModel: claudeModel ?? this.claudeModel,
      openaiModel: openaiModel ?? this.openaiModel,
      deepseekModel: deepseekModel ?? this.deepseekModel,
      deepseekBaseUrl: deepseekBaseUrl ?? this.deepseekBaseUrl,
    );
  }
}

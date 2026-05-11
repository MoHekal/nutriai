import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ai_config.dart';
import 'ai_provider_enum.dart';
import 'ai_service.dart';
import 'claude_ai_service.dart';
import 'deepseek_ai_service.dart';
import 'openai_ai_service.dart';

/// Creates the appropriate [AIService] for a given provider.
class AIServiceFactory {
  const AIServiceFactory._();

  /// Instantiate an [AIService] for [provider] using the supplied [config].
  static AIService create(AIProvider provider, AIConfig config) {
    switch (provider) {
      case AIProvider.claude:
        return ClaudeAIService(config: config);
      case AIProvider.openai:
        return OpenAIAIService(config: config);
      case AIProvider.deepseek:
        return DeepSeekAIService(config: config);
    }
  }

  /// Convenience: create the service for whichever provider is marked active
  /// in [config].
  static AIService createActive(AIConfig config) {
    return create(config.activeProvider, config);
  }
}

// ---------------------------------------------------------------------------
// Riverpod providers
// ---------------------------------------------------------------------------

/// Provides the app-wide [AIConfig] built from environment variables.
///
/// Expects the following keys in the .env file:
///   CLAUDE_API_KEY, OPENAI_API_KEY, DEEPSEEK_API_KEY,
///   (optional) AI_PROVIDER   – "claude" | "openai" | "deepseek"
///   (optional) CLAUDE_MODEL  – e.g. claude-sonnet-4-20250514
///   (optional) OPENAI_MODEL  – e.g. gpt-4o
///   (optional) DEEPSEEK_MODEL – e.g. deepseek-reasoner
///   (optional) DEEPSEEK_BASE_URL – e.g. https://api.deepseek.com
final aiConfigProvider = Provider<AIConfig>((ref) {
  final providerStr = (dotenv.env['AI_PROVIDER'] ?? 'deepseek').toLowerCase();

  AIProvider activeProvider;
  switch (providerStr) {
    case 'openai':
      activeProvider = AIProvider.openai;
      break;
    case 'claude':
      activeProvider = AIProvider.claude;
      break;
    case 'deepseek':
    default:
      activeProvider = AIProvider.deepseek;
      break;
  }

  return AIConfig(
    claudeApiKey: dotenv.env['CLAUDE_API_KEY'] ?? '',
    openaiApiKey: dotenv.env['OPENAI_API_KEY'] ?? '',
    deepseekApiKey: dotenv.env['DEEPSEEK_API_KEY'] ?? '',
    activeProvider: activeProvider,
    claudeModel: dotenv.env['CLAUDE_MODEL'] ?? 'claude-sonnet-4-20250514',
    openaiModel: dotenv.env['OPENAI_MODEL'] ?? 'gpt-4o',
    deepseekModel: dotenv.env['DEEPSEEK_MODEL'] ?? 'deepseek-reasoner',
    deepseekBaseUrl: dotenv.env['DEEPSEEK_BASE_URL'] ?? 'https://api.deepseek.com',
  );
});

/// Provides the active [AIService] instance ready for use throughout the app.
final aiServiceProvider = Provider<AIService>((ref) {
  final config = ref.watch(aiConfigProvider);
  return AIServiceFactory.createActive(config);
});

import '../ai_provider_enum.dart';

/// Provider-agnostic response returned by any [AIService] implementation.
class AIResponse {
  final String content;
  final AIProvider provider;
  final int? promptTokens;
  final int? completionTokens;
  final String modelUsed;

  /// Chain-of-thought reasoning returned by reasoning models (e.g. DeepSeek R1).
  /// Null for non-reasoning providers.
  final String? reasoningContent;

  const AIResponse({
    required this.content,
    required this.provider,
    this.promptTokens,
    this.completionTokens,
    required this.modelUsed,
    this.reasoningContent,
  });

  /// Total tokens consumed (prompt + completion), or null if unavailable.
  int? get totalTokens {
    if (promptTokens != null && completionTokens != null) {
      return promptTokens! + completionTokens!;
    }
    return null;
  }

  @override
  String toString() =>
      'AIResponse(provider: $provider, model: $modelUsed, '
      'tokens: $totalTokens, content length: ${content.length})';
}

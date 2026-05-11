/// Desired response format from the AI provider.
enum AIResponseFormat {
  text,
  json,
}

/// Provider-agnostic request payload sent to any [AIService] implementation.
class AIRequest {
  final String systemPrompt;
  final String userPrompt;
  final double temperature;
  final int maxTokens;
  final AIResponseFormat format;

  const AIRequest({
    required this.systemPrompt,
    required this.userPrompt,
    this.temperature = 0.3,
    this.maxTokens = 2048,
    this.format = AIResponseFormat.text,
  });

  AIRequest copyWith({
    String? systemPrompt,
    String? userPrompt,
    double? temperature,
    int? maxTokens,
    AIResponseFormat? format,
  }) {
    return AIRequest(
      systemPrompt: systemPrompt ?? this.systemPrompt,
      userPrompt: userPrompt ?? this.userPrompt,
      temperature: temperature ?? this.temperature,
      maxTokens: maxTokens ?? this.maxTokens,
      format: format ?? this.format,
    );
  }
}

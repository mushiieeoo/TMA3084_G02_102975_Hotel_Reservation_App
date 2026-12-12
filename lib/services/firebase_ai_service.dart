import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

/// Calls Gemini through Firebase AI Logic. There is no API key in the app:
/// Firebase handles access for this project.
class FirebaseAiService implements AiService {
  // Model name from the Lab 07 slides. If Firebase says the model is not
  // found, use a model listed in the console under AI Logic.
  static const modelName = 'gemini-3.8-flash';

  final _model = FirebaseAI.googleAI().generativeModel(
    model: modelName,
    systemInstruction: Content.system(
      'You are a friendly hotel concierge for guests staying near UNIMAS '
      'in Kota Samarahan, Sarawak. Answer in plain text, in under 120 words.',
    ),
  );

  @override
  Future<String> ask(String prompt) async {
    try {
      final response = await _model
          .generateContent([Content.text(prompt)])
          .timeout(const Duration(seconds: 60));
      final text = response.text?.trim() ?? '';
      if (text.isEmpty) throw AiException('No answer. Try asking again.');
      return text;
    } on TimeoutException {
      throw AiException('The AI took too long. Try again.');
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException(e.message);
    }
  }
}

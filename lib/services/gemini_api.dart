import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';

class GeminiService {
  static const String _apiKey = 'AIzaSyDlpyw__i10li8A2zXQlsqdnjISqDnCz-A';

  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: _apiKey,
    );
  }

  Future<String> getDietaryAdvice({
    required String productName,
    required String nutriscore,
    required String ingredientsText,
  }) async {
    try {
      final prompt = '''
      You are a helpful dietary assistant. The user just scanned a food product named "$productName". 
      Its Nutri-Score is $nutriscore and its ingredients are: $ingredientsText.
      
      Give a very brief, 1-sentence summary of its healthiness. 
      If it is unhealthy (e.g., high sugar, bad Nutri-Score), suggest a generic healthier alternative. 
      Keep it strictly to ONE sentence.
      ''';

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      return response.text?.trim() ?? "No advice could be generated at this time.";
    } catch (e) {
      debugPrint("🚨 Gemini API Error: $e");
      return "AI Error: ${e.toString()}";
    }
  }
}
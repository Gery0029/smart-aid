import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AIService {
  // Groq uses the same API format as OpenAI, just a different URL.
  static const String _url = 'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'openai/gpt-oss-120b';

  // ============================================================
  // SYMPTOM CHECKER
  // ============================================================
  static Future<String> checkSymptoms(String symptoms) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];

    if (apiKey == null || apiKey.isEmpty) {
      return 'Error: API key not configured. Check your .env file.';
    }

    final prompt =
        '''
You are a cautious medical assistant helping a user understand their symptoms.

User reports: "$symptoms"

Respond in this EXACT format (use markdown):

**Possible conditions:**
- (2-3 brief possibilities, one per line)

**Urgency:** (choose one: Self-care / See a doctor soon / Emergency)

**General tips:**
- (3 short practical tips)

⚠️ This is not a diagnosis. Consult a real doctor.
''';

    return _sendToAI(prompt, temperature: 0.5, apiKey: apiKey);
  }

  // ============================================================
  // FIRST AID ASSISTANT
  // ============================================================
  static Future<String> firstAid(String emergency) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];

    if (apiKey == null || apiKey.isEmpty) {
      return 'Error: API key not configured. Check your .env file.';
    }

    final prompt =
        '''
You are a first aid assistant. Someone reports an emergency: "$emergency"

Give IMMEDIATE, CLEAR, STEP-BY-STEP first aid instructions.

Format your response like this (use markdown):

**Immediate actions:**
1. (first step)
2. (second step)
3. (continue as needed)

**DO NOT:**
- (things to avoid)

**Call emergency services if:**
- (when to escalate)

Keep it short and actionable. Use plain language.
End with: "⚠️ This is general guidance only. In a real emergency, call 999 immediately."
''';

    return _sendToAI(prompt, temperature: 0.3, apiKey: apiKey);
  }

  // ============================================================
  // INTERNAL HELPER
  // ============================================================
  static Future<String> _sendToAI(
    String prompt, {
    required double temperature,
    required String apiKey,
  }) async {
    try {
      final res = await http.post(
        Uri.parse(_url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {'role': 'user', 'content': prompt},
          ],
          'temperature': temperature,
          'max_tokens': 700,
        }),
      );

      if (res.statusCode != 200) {
        return 'API error (${res.statusCode}):\n${res.body}';
      }

      final data = jsonDecode(res.body);
      final content = data['choices']?[0]?['message']?['content'];
      return content?.toString() ?? 'No response from AI.';
    } catch (e) {
      return 'Network error: $e';
    }
  }
}

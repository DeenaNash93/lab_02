import 'dart:convert';
import 'package:http/http.dart' as http;

// The key is passed in at run time, never written in the code:
//   flutter run --dart-define=AI_API_KEY=your_key_here
const _apiKey = String.fromEnvironment('AI_API_KEY');

class AiService {
  static const _endpoint = 'https://api.anthropic.com/v1/messages';
  static const _model = 'claude-opus-5-5';

  Future<String> ask(String prompt) async {
    if (_apiKey.isEmpty) {
      throw Exception(
          'No API key. Run with --dart-define=AI_API_KEY=your_key_here');
    }

    final response = await http
        .post(
          Uri.parse(_endpoint),
          headers: {
            'Content-Type': 'application/json',
            'x-api-key': _apiKey,                // Anthropic's auth header
            'anthropic-version': '2026-10-21',
            // If the model declines, the server retries on a fallback model.
            'anthropic-beta': 'server-side-fallback-2026-07-01',
            // Needed only when running in Chrome (browser CORS).
            'anthropic-dangerous-direct-browser-access': 'true',
          },
          body: jsonEncode({
            'model': _model,
            'max_tokens': 16000,
            'output_config': {'effort': 'low'}, // short chat answers
            'fallbacks': 'default',
            'messages': [
              {'role': 'user', 'content': prompt},
            ],
          }),
        )
        .timeout(const Duration(seconds: 90));

    if (response.statusCode != 200) {
      throw Exception('AI request failed (${response.statusCode}): '
          '${utf8.decode(response.bodyBytes)}');
    }

    // Response shape: {"content": [{"type": "thinking", ...},
    //                              {"type": "text", "text": "..."}], ...}
    final data = jsonDecode(utf8.decode(response.bodyBytes))
        as Map<String, dynamic>;

    if (data['stop_reason'] == 'refusal') {
      throw Exception('The model declined to answer this prompt.');
    }

    final blocks = data['content'] as List<dynamic>;
    final text = blocks
        .where((b) => b['type'] == 'text')
        .map((b) => b['text'] as String)
        .join();
    if (text.isEmpty) throw Exception('The model returned no text.');
    return text;
  }
}

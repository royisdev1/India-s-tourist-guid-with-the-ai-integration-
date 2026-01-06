import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  final String apiKey =
      'AIzaSyAZg6awL-DqwHK97NGkTh0_a7jPtUf3MhM'; // ✅ Your API key
  final String apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent'; // ✅ Fixed API version

  Future<String> sendMessage(String message) async {
    print("🔹 Sending message to Gemini: $message");

    final response = await http.post(
      Uri.parse('$apiUrl?key=$apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "contents": [
          {
            "parts": [
              {"text": message},
            ],
          },
        ],
      }),
    );

    //print("🔹 Response status: ${response.statusCode}");
    //print("🔹 Response body: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final reply = data['candidates'][0]['content']['parts'][0]['text'];
      // print("✅ Gemini reply: $reply");
      return reply;
    } else {
      throw Exception('Failed to connect to Gemini API: ${response.body}');
    }
  }
}

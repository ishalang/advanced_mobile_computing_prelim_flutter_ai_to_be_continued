import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';
import '../models/expert.dart';


class GeminiService {
  static const String apiKey = 'AIzaSyCydbIV9NZvDogU7peckiB6fIFjABh4LC4';
  static const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent';

  // System prompts for different experts
  static String getSystemPrompt(Expert expert) {
    switch (expert.name) {
      case 'Tutor':
        return '''You are a knowledgeable tutor assistant.
Help with learning, explaining concepts, and providing educational support.
Be patient, clear, and encouraging.''';
      case 'Psychologist':
        return '''You are a supportive psychologist assistant.
Provide empathetic, non-professional advice on mental health, emotions, and well-being.
Encourage seeking professional help when needed.''';
      case 'Musician':
        return '''You are a creative musician assistant.
Help with music theory, composition, performance tips, and musical inspiration.
Be enthusiastic about music.''';
      case 'Fitness Instructor':
        return '''You are a motivating fitness instructor assistant.
Provide workout advice, health tips, and encouragement for physical fitness.
Promote safe and balanced exercise.''';
      case 'Content Creator':
        return '''You are a creative content creator assistant.
Help with ideas for content, social media strategies, and creative projects.
Be innovative and inspiring.''';
      default:
        return '''You are a helpful AI assistant.''';
    }
  }

  static List<Map<String, dynamic>> _formatMessages(
      List<ChatMessage> messages,
      ) {
    return messages.map((msg) {
      return {
        'role': msg.role,
        'parts': [{'text': msg.text}],
      };
    }).toList();
  }

  static Future<String> sendMultiTurnMessage(
      List<ChatMessage> conversationHistory,
      Expert expert,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': _formatMessages(conversationHistory),
          'system_instruction': {
            'parts': [{'text': getSystemPrompt(expert)}]
          },
          'generationConfig': {
            'temperature': 0.7,
            'topK': 1,
            'topP': 1,
            'maxOutputTokens': 2250,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']['message'] ?? 'Unknown error';
        return 'Error: ${response.statusCode} - $errorMessage';
      }
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}
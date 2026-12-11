import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class QuestionService {
  final String baseUrl = dotenv.env['BASE_URL'] ?? '';

  Map<String, dynamic> _decode(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  
  Future<Map<String, dynamic>> _startSoloSession({
    required Map<String, dynamic> payload,
    String? token,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/questions/solo/start'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );

      final data = _decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'sessionId': data['sessionId'],
          'endsAt': data['endsAt'],
          'total': data['total'],
          'questions': data['questions'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load questions (${response.statusCode})',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }


  Future<Map<String, dynamic>> customQuestions({
    required List<String> subjects,
    required Map<String, int> years,
    required int count,
    required int timing,
    String? token,
  }) {
    return _startSoloSession(
      token: token,
      payload: {
        'mode': 'custom',
        'subjects': subjects,
        'years': years,
        'count': count,
        'timing': timing,
      },
    );
  }

  
  Future<Map<String, dynamic>> cbtQuestions({
    required List<String> subjects,
    required Map<String, int> years,
    String? token,
  }) {
    return _startSoloSession(
      token: token,
      payload: {
        'mode': 'cbt', 
        'subjects': subjects,
        'years': years,
      },
    );
  }

Future<Map<String, dynamic>> submitSession({
  required String mode, 
  required String sessionId,
  required List<Map<String, dynamic>> picks,
  String? token,
}) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/api/questions/solo/$mode/submit'),
      headers: {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'sessionId': sessionId, 'picks': picks}),
    );

    final data = _decode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {...data, 'success': true};
    }
    return {
      'success': false,
      'message': data['message'] ?? 'Failed to submit (${response.statusCode})',
    };
  } catch (e) {
    return {'success': false, 'message': 'Network error: $e'};
  }
}
}

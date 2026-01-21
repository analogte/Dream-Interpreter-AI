import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/utils/dream_prompts.dart';
import '../models/dream_model.dart';

/// Service for Claude AI API integration
class ClaudeService {
  // Note: In production, API key should be stored securely
  // and calls should go through Supabase Edge Function
  static const String _baseUrl = 'https://api.anthropic.com/v1/messages';
  static const String _model = 'claude-sonnet-4-20250514';

  final String? _apiKey;
  final http.Client _httpClient;

  ClaudeService({
    String? apiKey,
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _httpClient = httpClient ?? http.Client();

  /// Interpret a dream using Claude AI
  Future<InterpretationResponse> interpretDream(String dreamText) async {
    // For development/testing, use mock response if no API key
    final apiKey = _apiKey;
    if (apiKey == null || apiKey.isEmpty) {
      return _getMockInterpretation(dreamText);
    }

    try {
      final prompt = DreamPrompts.interpretDreamPrompt(dreamText);

      final response = await _httpClient.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01',
        },
        body: jsonEncode({
          'model': _model,
          'max_tokens': 1024,
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('AI request failed: ${response.statusCode}');
      }

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      final content = responseData['content'] as List;
      final text = content.first['text'] as String;

      // Parse the JSON response from Claude
      final jsonResponse = _parseJsonResponse(text);
      return InterpretationResponse.fromJson(jsonResponse);
    } catch (e) {
      // Fall back to mock response on error
      return _getMockInterpretation(dreamText);
    }
  }

  /// Parse JSON from Claude's response text
  Map<String, dynamic> _parseJsonResponse(String text) {
    // Try to extract JSON from the response
    final jsonMatch = RegExp(r'\{[\s\S]*\}').firstMatch(text);
    if (jsonMatch != null) {
      return jsonDecode(jsonMatch.group(0)!) as Map<String, dynamic>;
    }
    throw const FormatException('Could not parse JSON from response');
  }

  /// Generate mock interpretation for development/testing
  InterpretationResponse _getMockInterpretation(String dreamText) {
    // Generate deterministic numbers based on dream text
    final hash = dreamText.hashCode.abs();
    final twoDigit1 = (hash % 100).toString().padLeft(2, '0');
    final twoDigit2 = ((hash ~/ 100) % 100).toString().padLeft(2, '0');
    final threeDigit = (hash % 1000).toString().padLeft(3, '0');

    // Determine mood and category based on keywords
    String mood = 'เฉยๆ';
    String category = 'อื่นๆ';

    if (dreamText.contains('สัตว์') ||
        dreamText.contains('หมา') ||
        dreamText.contains('แมว') ||
        dreamText.contains('งู') ||
        dreamText.contains('นก')) {
      category = 'สัตว์';
    } else if (dreamText.contains('คน') ||
        dreamText.contains('พ่อ') ||
        dreamText.contains('แม่') ||
        dreamText.contains('เพื่อน')) {
      category = 'คน';
    } else if (dreamText.contains('บ้าน') ||
        dreamText.contains('รถ') ||
        dreamText.contains('เงิน')) {
      category = 'สิ่งของ';
    } else if (dreamText.contains('น้ำ') ||
        dreamText.contains('ฝน') ||
        dreamText.contains('ภูเขา') ||
        dreamText.contains('ทะเล')) {
      category = 'ธรรมชาติ';
    }

    if (dreamText.contains('ดี') ||
        dreamText.contains('สวย') ||
        dreamText.contains('สุข')) {
      mood = 'ดี';
    } else if (dreamText.contains('กลัว') ||
        dreamText.contains('เศร้า') ||
        dreamText.contains('ร้าย')) {
      mood = 'ไม่ดี';
    }

    return InterpretationResponse(
      interpretation:
          'ความฝันของคุณบ่งบอกถึงการเปลี่ยนแปลงที่กำลังจะเกิดขึ้นในชีวิต '
          'สิ่งที่เห็นในฝันเป็นสัญลักษณ์ของโอกาสใหม่ๆ '
          'ควรเปิดใจรับสิ่งดีๆ ที่กำลังจะเข้ามา',
      mood: mood,
      category: category,
      twoDigitNumbers: [twoDigit1, twoDigit2],
      threeDigitNumbers: [threeDigit],
      numbersMeaning: {
        twoDigit1: 'เลขจากความหมายหลักของความฝัน',
        twoDigit2: 'เลขจากอารมณ์และความรู้สึกในฝัน',
        threeDigit: 'เลขรวมพลังจากทุกองค์ประกอบ',
      },
      advice: 'ใช้เลขนี้ในช่วงเวลาที่รู้สึกมั่นใจ จะเสริมดวงได้ดี',
    );
  }

  /// Dispose resources
  void dispose() {
    _httpClient.close();
  }
}

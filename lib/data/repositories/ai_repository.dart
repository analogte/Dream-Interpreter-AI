import '../models/dream_model.dart';
import '../models/lucky_number_model.dart';
import '../services/claude_service.dart';
import '../services/supabase_service.dart';
import '../../core/utils/number_generator.dart';

/// Repository for AI-related operations
class AIRepository {
  final ClaudeService _claudeService;
  final SupabaseService _supabaseService;

  AIRepository(this._claudeService, this._supabaseService);

  /// Interpret a dream using AI
  Future<InterpretationResponse> interpretDream(String dreamText) async {
    // Validate input
    if (dreamText.trim().isEmpty) {
      throw ArgumentError('กรุณาเล่าความฝันก่อน');
    }

    if (dreamText.trim().length < 10) {
      throw ArgumentError('กรุณาเล่าความฝันให้ละเอียดกว่านี้');
    }

    try {
      // Try to use Claude API
      return await _claudeService.interpretDream(dreamText);
    } catch (e) {
      // Fall back to local generation on error
      return _generateLocalInterpretation(dreamText);
    }
  }

  /// Get daily lucky numbers for a zodiac sign
  Future<DailyNumberModel> getDailyNumbers({
    required String zodiacSign,
    DateTime? date,
  }) async {
    final targetDate = date ?? DateTime.now();

    // Try to get from Supabase first
    try {
      final cached = await _supabaseService.getDailyNumbers(
        date: targetDate,
        zodiacSign: zodiacSign,
      );

      if (cached != null) {
        return cached;
      }
    } catch (_) {
      // Continue to generate if Supabase fails
    }

    // Generate new daily numbers
    return _generateDailyNumbers(zodiacSign, targetDate);
  }

  /// Generate local interpretation (fallback)
  InterpretationResponse _generateLocalInterpretation(String dreamText) {
    final numbers = NumberGenerator.generateFromSeed(dreamText);

    String mood = 'เฉยๆ';
    String category = 'อื่นๆ';

    // Simple keyword analysis for mood and category
    final lowerDream = dreamText.toLowerCase();

    if (_containsAny(lowerDream, ['สัตว์', 'หมา', 'แมว', 'งู', 'นก', 'ปลา', 'ช้าง'])) {
      category = 'สัตว์';
    } else if (_containsAny(lowerDream, ['คน', 'พ่อ', 'แม่', 'เพื่อน', 'คนรัก', 'ลูก'])) {
      category = 'คน';
    } else if (_containsAny(lowerDream, ['บ้าน', 'รถ', 'เงิน', 'ทอง', 'โทรศัพท์'])) {
      category = 'สิ่งของ';
    } else if (_containsAny(lowerDream, ['น้ำ', 'ฝน', 'ภูเขา', 'ทะเล', 'ต้นไม้', 'ดอกไม้'])) {
      category = 'ธรรมชาติ';
    }

    if (_containsAny(lowerDream, ['ดี', 'สวย', 'สุข', 'รัก', 'สำเร็จ', 'ชนะ'])) {
      mood = 'ดี';
    } else if (_containsAny(lowerDream, ['กลัว', 'เศร้า', 'ร้าย', 'ตาย', 'เจ็บ'])) {
      mood = 'ไม่ดี';
    }

    return InterpretationResponse(
      interpretation: _generateInterpretationText(category, mood),
      mood: mood,
      category: category,
      twoDigitNumbers: [numbers[0], numbers[1]],
      threeDigitNumbers: [numbers[2]],
      numbersMeaning: {
        numbers[0]: 'เลขจากความหมายหลักของความฝัน',
        numbers[1]: 'เลขจากอารมณ์ในความฝัน',
        numbers[2]: 'เลขรวมพลังจากทุกองค์ประกอบ',
      },
      advice: _generateAdvice(mood),
    );
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  String _generateInterpretationText(String category, String mood) {
    final interpretations = {
      'สัตว์': {
        'ดี': 'ฝันเห็นสัตว์เป็นลางดี บ่งบอกถึงโชคลาภที่กำลังจะมาถึง '
            'อาจได้รับข่าวดีหรือพบเจอสิ่งดีๆ ในเร็วๆ นี้',
        'ไม่ดี': 'ฝันเห็นสัตว์ในลักษณะนี้ ควรระมัดระวังเรื่องสุขภาพและการเดินทาง '
            'แต่ไม่ต้องกังวลมาก เป็นเพียงสัญญาณเตือนเท่านั้น',
        'เฉยๆ': 'ฝันเห็นสัตว์บ่งบอกถึงการเปลี่ยนแปลงที่กำลังจะเกิดขึ้น '
            'ควรเตรียมพร้อมรับมือกับสถานการณ์ใหม่ๆ',
      },
      'คน': {
        'ดี': 'ฝันเห็นคนเป็นสัญลักษณ์ของความสัมพันธ์ที่ดี '
            'อาจได้พบเจอคนสำคัญหรือได้รับความช่วยเหลือจากคนรอบข้าง',
        'ไม่ดี': 'ฝันเห็นคนในลักษณะนี้ ควรระวังเรื่องความสัมพันธ์ '
            'อาจมีความเข้าใจผิดหรือการขัดแย้งเล็กน้อย',
        'เฉยๆ': 'ฝันเห็นคนสะท้อนถึงความคิดและความรู้สึกในจิตใจ '
            'ลองทบทวนความสัมพันธ์รอบตัว',
      },
      'สิ่งของ': {
        'ดี': 'ฝันเห็นสิ่งของเป็นลางดีเรื่องการเงินและความมั่นคง '
            'อาจมีโชคลาภหรือความสำเร็จในเรื่องการงาน',
        'ไม่ดี': 'ฝันเห็นสิ่งของในลักษณะนี้ ควรระวังเรื่องทรัพย์สิน '
            'ตรวจสอบของใช้และการเงินให้รอบคอบ',
        'เฉยๆ': 'ฝันเห็นสิ่งของบ่งบอกถึงความต้องการหรือเป้าหมายในชีวิต '
            'ลองทบทวนว่าต้องการอะไรในตอนนี้',
      },
      'ธรรมชาติ': {
        'ดี': 'ฝันเห็นธรรมชาติเป็นสัญลักษณ์ของความสงบและการเริ่มต้นใหม่ '
            'เป็นช่วงเวลาที่ดีสำหรับการพักผ่อนและวางแผน',
        'ไม่ดี': 'ฝันเห็นธรรมชาติในลักษณะนี้ สะท้อนถึงความวุ่นวายในจิตใจ '
            'ควรหาเวลาพักผ่อนและดูแลสุขภาพจิต',
        'เฉยๆ': 'ฝันเห็นธรรมชาติบ่งบอกถึงการเปลี่ยนแปลงตามฤดูกาลของชีวิต '
            'ยอมรับการเปลี่ยนแปลงและปรับตัวให้เข้ากับสถานการณ์',
      },
      'อื่นๆ': {
        'ดี': 'ความฝันของคุณบ่งบอกถึงโอกาสใหม่ๆ ที่กำลังจะเข้ามาในชีวิต '
            'เปิดใจรับสิ่งดีๆ ที่กำลังจะมาถึง',
        'ไม่ดี': 'ความฝันนี้เป็นสัญญาณเตือนให้ระมัดระวังในการตัดสินใจ '
            'ไตร่ตรองให้รอบคอบก่อนทำอะไร',
        'เฉยๆ': 'ความฝันสะท้อนถึงความคิดและความรู้สึกในปัจจุบัน '
            'ลองทบทวนสิ่งที่เกิดขึ้นในชีวิตช่วงนี้',
      },
    };

    return interpretations[category]?[mood] ??
        interpretations['อื่นๆ']?['เฉยๆ'] ??
        '';
  }

  String _generateAdvice(String mood) {
    switch (mood) {
      case 'ดี':
        return 'ใช้เลขนี้ในช่วงเวลาที่รู้สึกมั่นใจ จะเสริมดวงได้ดี';
      case 'ไม่ดี':
        return 'ระวังการใช้จ่ายและการตัดสินใจสำคัญในช่วงนี้';
      default:
        return 'ลองใช้เลขในวันที่รู้สึกสบายใจ จะได้ผลดี';
    }
  }

  /// Generate daily numbers locally
  DailyNumberModel _generateDailyNumbers(String zodiacSign, DateTime date) {
    final numbers = NumberGenerator.generateZodiacNumbers(zodiacSign, date);

    final colors = ['แดง', 'เขียว', 'น้ำเงิน', 'ทอง', 'ขาว', 'ดำ', 'ม่วง', 'ส้ม'];
    final directions = ['เหนือ', 'ใต้', 'ตะวันออก', 'ตะวันตก'];

    final colorIndex = (date.day + zodiacSign.hashCode) % colors.length;
    final directionIndex = (date.month + zodiacSign.hashCode) % directions.length;

    return DailyNumberModel(
      date: date,
      zodiacSign: zodiacSign,
      luckyNumbers: numbers,
      luckyColor: colors[colorIndex],
      luckyDirection: directions[directionIndex],
      advice: 'วันนี้เหมาะสำหรับการเริ่มต้นสิ่งใหม่ๆ',
      createdAt: DateTime.now(),
    );
  }
}

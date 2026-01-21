import 'package:equatable/equatable.dart';

/// Model for daily lucky numbers
class DailyNumberModel extends Equatable {
  final String? id;
  final DateTime date;
  final String zodiacSign;
  final List<String> luckyNumbers;
  final String? luckyColor;
  final String? luckyDirection;
  final String? advice;
  final DateTime createdAt;

  const DailyNumberModel({
    this.id,
    required this.date,
    required this.zodiacSign,
    required this.luckyNumbers,
    this.luckyColor,
    this.luckyDirection,
    this.advice,
    required this.createdAt,
  });

  /// Create from JSON (Supabase response)
  factory DailyNumberModel.fromJson(Map<String, dynamic> json) {
    return DailyNumberModel(
      id: json['id'] as String?,
      date: DateTime.parse(json['date'] as String),
      zodiacSign: json['zodiac_sign'] as String,
      luckyNumbers: json['lucky_numbers'] != null
          ? List<String>.from(json['lucky_numbers'] as List)
          : [],
      luckyColor: json['lucky_color'] as String?,
      luckyDirection: json['lucky_direction'] as String?,
      advice: json['advice'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  /// Convert to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'date': date.toIso8601String().split('T').first,
      'zodiac_sign': zodiacSign,
      'lucky_numbers': luckyNumbers,
      if (luckyColor != null) 'lucky_color': luckyColor,
      if (luckyDirection != null) 'lucky_direction': luckyDirection,
      if (advice != null) 'advice': advice,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  DailyNumberModel copyWith({
    String? id,
    DateTime? date,
    String? zodiacSign,
    List<String>? luckyNumbers,
    String? luckyColor,
    String? luckyDirection,
    String? advice,
    DateTime? createdAt,
  }) {
    return DailyNumberModel(
      id: id ?? this.id,
      date: date ?? this.date,
      zodiacSign: zodiacSign ?? this.zodiacSign,
      luckyNumbers: luckyNumbers ?? this.luckyNumbers,
      luckyColor: luckyColor ?? this.luckyColor,
      luckyDirection: luckyDirection ?? this.luckyDirection,
      advice: advice ?? this.advice,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get two-digit numbers
  List<String> get twoDigitNumbers =>
      luckyNumbers.where((n) => n.length == 2).toList();

  /// Get three-digit numbers
  List<String> get threeDigitNumbers =>
      luckyNumbers.where((n) => n.length == 3).toList();

  /// Get formatted date string
  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  List<Object?> get props => [
        id,
        date,
        zodiacSign,
        luckyNumbers,
        luckyColor,
        luckyDirection,
        advice,
        createdAt,
      ];
}

/// Zodiac sign enum with Thai names
enum ZodiacSign {
  aries('ราศีเมษ', 'Aries', '21 มี.ค. - 19 เม.ย.'),
  taurus('ราศีพฤษภ', 'Taurus', '20 เม.ย. - 20 พ.ค.'),
  gemini('ราศีเมถุน', 'Gemini', '21 พ.ค. - 20 มิ.ย.'),
  cancer('ราศีกรกฎ', 'Cancer', '21 มิ.ย. - 22 ก.ค.'),
  leo('ราศีสิงห์', 'Leo', '23 ก.ค. - 22 ส.ค.'),
  virgo('ราศีกันย์', 'Virgo', '23 ส.ค. - 22 ก.ย.'),
  libra('ราศีตุลย์', 'Libra', '23 ก.ย. - 22 ต.ค.'),
  scorpio('ราศีพิจิก', 'Scorpio', '23 ต.ค. - 21 พ.ย.'),
  sagittarius('ราศีธนู', 'Sagittarius', '22 พ.ย. - 21 ธ.ค.'),
  capricorn('ราศีมังกร', 'Capricorn', '22 ธ.ค. - 19 ม.ค.'),
  aquarius('ราศีกุมภ์', 'Aquarius', '20 ม.ค. - 18 ก.พ.'),
  pisces('ราศีมีน', 'Pisces', '19 ก.พ. - 20 มี.ค.');

  final String thaiName;
  final String englishName;
  final String dateRange;

  const ZodiacSign(this.thaiName, this.englishName, this.dateRange);

  /// Get zodiac by Thai name
  static ZodiacSign? fromThaiName(String name) {
    try {
      return ZodiacSign.values.firstWhere((z) => z.thaiName == name);
    } catch (_) {
      return null;
    }
  }

  /// Get zodiac by birth date
  static ZodiacSign fromBirthDate(DateTime date) {
    final month = date.month;
    final day = date.day;

    if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) {
      return ZodiacSign.aries;
    }
    if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) {
      return ZodiacSign.taurus;
    }
    if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) {
      return ZodiacSign.gemini;
    }
    if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) {
      return ZodiacSign.cancer;
    }
    if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) {
      return ZodiacSign.leo;
    }
    if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) {
      return ZodiacSign.virgo;
    }
    if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) {
      return ZodiacSign.libra;
    }
    if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) {
      return ZodiacSign.scorpio;
    }
    if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) {
      return ZodiacSign.sagittarius;
    }
    if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) {
      return ZodiacSign.capricorn;
    }
    if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) {
      return ZodiacSign.aquarius;
    }
    return ZodiacSign.pisces;
  }
}

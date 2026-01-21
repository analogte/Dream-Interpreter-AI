import 'package:equatable/equatable.dart';

/// Model representing a dream interpretation
class DreamModel extends Equatable {
  final String? id;
  final String? userId;
  final String dreamText;
  final String? interpretation;
  final List<String> luckyNumbers;
  final Map<String, String>? luckyNumbersMeaning;
  final String? mood;
  final String? category;
  final bool isFavorite;
  final DateTime createdAt;

  const DreamModel({
    this.id,
    this.userId,
    required this.dreamText,
    this.interpretation,
    this.luckyNumbers = const [],
    this.luckyNumbersMeaning,
    this.mood,
    this.category,
    this.isFavorite = false,
    required this.createdAt,
  });

  /// Create from JSON (Supabase response)
  factory DreamModel.fromJson(Map<String, dynamic> json) {
    return DreamModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String?,
      dreamText: json['dream_text'] as String,
      interpretation: json['interpretation'] as String?,
      luckyNumbers: json['lucky_numbers'] != null
          ? List<String>.from(json['lucky_numbers'] as List)
          : [],
      luckyNumbersMeaning: json['lucky_numbers_meaning'] != null
          ? Map<String, String>.from(json['lucky_numbers_meaning'] as Map)
          : null,
      mood: json['mood'] as String?,
      category: json['category'] as String?,
      isFavorite: json['is_favorite'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  /// Convert to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      'dream_text': dreamText,
      if (interpretation != null) 'interpretation': interpretation,
      'lucky_numbers': luckyNumbers,
      if (luckyNumbersMeaning != null)
        'lucky_numbers_meaning': luckyNumbersMeaning,
      if (mood != null) 'mood': mood,
      if (category != null) 'category': category,
      'is_favorite': isFavorite,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  DreamModel copyWith({
    String? id,
    String? userId,
    String? dreamText,
    String? interpretation,
    List<String>? luckyNumbers,
    Map<String, String>? luckyNumbersMeaning,
    String? mood,
    String? category,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return DreamModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dreamText: dreamText ?? this.dreamText,
      interpretation: interpretation ?? this.interpretation,
      luckyNumbers: luckyNumbers ?? this.luckyNumbers,
      luckyNumbersMeaning: luckyNumbersMeaning ?? this.luckyNumbersMeaning,
      mood: mood ?? this.mood,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Get two-digit numbers only
  List<String> get twoDigitNumbers =>
      luckyNumbers.where((n) => n.length == 2).toList();

  /// Get three-digit numbers only
  List<String> get threeDigitNumbers =>
      luckyNumbers.where((n) => n.length == 3).toList();

  /// Get formatted date string
  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  /// Check if the dream has been interpreted
  bool get isInterpreted =>
      interpretation != null && interpretation!.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        userId,
        dreamText,
        interpretation,
        luckyNumbers,
        luckyNumbersMeaning,
        mood,
        category,
        isFavorite,
        createdAt,
      ];
}

/// AI interpretation response model
class InterpretationResponse extends Equatable {
  final String interpretation;
  final String mood;
  final String category;
  final List<String> twoDigitNumbers;
  final List<String> threeDigitNumbers;
  final Map<String, String> numbersMeaning;
  final String advice;

  const InterpretationResponse({
    required this.interpretation,
    required this.mood,
    required this.category,
    required this.twoDigitNumbers,
    required this.threeDigitNumbers,
    required this.numbersMeaning,
    required this.advice,
  });

  /// Create from AI JSON response
  factory InterpretationResponse.fromJson(Map<String, dynamic> json) {
    final luckyNumbers = json['lucky_numbers'] as Map<String, dynamic>? ?? {};

    return InterpretationResponse(
      interpretation: json['interpretation'] as String? ?? '',
      mood: json['mood'] as String? ?? 'เฉยๆ',
      category: json['category'] as String? ?? 'อื่นๆ',
      twoDigitNumbers: luckyNumbers['two_digit'] != null
          ? List<String>.from(luckyNumbers['two_digit'] as List)
          : [],
      threeDigitNumbers: luckyNumbers['three_digit'] != null
          ? List<String>.from(luckyNumbers['three_digit'] as List)
          : [],
      numbersMeaning: json['numbers_meaning'] != null
          ? Map<String, String>.from(json['numbers_meaning'] as Map)
          : {},
      advice: json['advice'] as String? ?? '',
    );
  }

  /// Get all lucky numbers combined
  List<String> get allNumbers => [...twoDigitNumbers, ...threeDigitNumbers];

  @override
  List<Object?> get props => [
        interpretation,
        mood,
        category,
        twoDigitNumbers,
        threeDigitNumbers,
        numbersMeaning,
        advice,
      ];
}

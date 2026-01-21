import 'package:equatable/equatable.dart';

/// Model representing a user profile
class UserModel extends Equatable {
  final String id;
  final String? email;
  final String? displayName;
  final DateTime? birthDate;
  final String? zodiacSign;
  final bool isPremium;
  final DateTime? premiumUntil;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    this.email,
    this.displayName,
    this.birthDate,
    this.zodiacSign,
    this.isPremium = false,
    this.premiumUntil,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create from JSON (Supabase response)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      displayName: json['display_name'] as String?,
      birthDate: json['birth_date'] != null
          ? DateTime.parse(json['birth_date'] as String)
          : null,
      zodiacSign: json['zodiac_sign'] as String?,
      isPremium: json['is_premium'] as bool? ?? false,
      premiumUntil: json['premium_until'] != null
          ? DateTime.parse(json['premium_until'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  /// Convert to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (email != null) 'email': email,
      if (displayName != null) 'display_name': displayName,
      if (birthDate != null)
        'birth_date': birthDate!.toIso8601String().split('T').first,
      if (zodiacSign != null) 'zodiac_sign': zodiacSign,
      'is_premium': isPremium,
      if (premiumUntil != null) 'premium_until': premiumUntil!.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create a copy with updated fields
  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    DateTime? birthDate,
    String? zodiacSign,
    bool? isPremium,
    DateTime? premiumUntil,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      birthDate: birthDate ?? this.birthDate,
      zodiacSign: zodiacSign ?? this.zodiacSign,
      isPremium: isPremium ?? this.isPremium,
      premiumUntil: premiumUntil ?? this.premiumUntil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Check if premium is still active
  bool get isPremiumActive {
    if (!isPremium) return false;
    if (premiumUntil == null) return true;
    return premiumUntil!.isAfter(DateTime.now());
  }

  /// Get display name or fallback
  String get name => displayName ?? email?.split('@').first ?? 'ผู้ใช้';

  /// Create an empty/anonymous user
  factory UserModel.anonymous() {
    final now = DateTime.now();
    return UserModel(
      id: 'anonymous',
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Check if user is anonymous
  bool get isAnonymous => id == 'anonymous';

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        birthDate,
        zodiacSign,
        isPremium,
        premiumUntil,
        createdAt,
        updatedAt,
      ];
}

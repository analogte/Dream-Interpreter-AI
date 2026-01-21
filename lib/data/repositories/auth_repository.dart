import '../models/user_model.dart';
import '../services/supabase_service.dart';

/// Repository for authentication operations
class AuthRepository {
  final SupabaseService _supabaseService;

  AuthRepository(this._supabaseService);

  /// Get current user ID
  String? get currentUserId => _supabaseService.currentUserId;

  /// Check if user is logged in
  bool get isLoggedIn => _supabaseService.isLoggedIn;

  /// Sign up with email and password
  Future<UserModel?> signUp({
    required String email,
    required String password,
    String? displayName,
    DateTime? birthDate,
  }) async {
    final response = await _supabaseService.signUp(
      email: email,
      password: password,
    );

    if (response.user == null) return null;

    // Create profile
    final now = DateTime.now();
    final user = UserModel(
      id: response.user!.id,
      email: email,
      displayName: displayName,
      birthDate: birthDate,
      createdAt: now,
      updatedAt: now,
    );

    return await _supabaseService.upsertProfile(user);
  }

  /// Sign in with email and password
  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _supabaseService.signIn(
      email: email,
      password: password,
    );

    if (response.user == null) return null;

    // Get or create profile
    var profile = await _supabaseService.getProfile(response.user!.id);

    if (profile == null) {
      final now = DateTime.now();
      profile = UserModel(
        id: response.user!.id,
        email: email,
        createdAt: now,
        updatedAt: now,
      );
      profile = await _supabaseService.upsertProfile(profile);
    }

    return profile;
  }

  /// Sign out
  Future<void> signOut() async {
    await _supabaseService.signOut();
  }

  /// Get current user profile
  Future<UserModel?> getCurrentUser() async {
    final userId = currentUserId;
    if (userId == null) return null;

    return await _supabaseService.getProfile(userId);
  }

  /// Update user profile
  Future<UserModel> updateProfile({
    String? displayName,
    DateTime? birthDate,
    String? zodiacSign,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not logged in');
    }

    final data = <String, dynamic>{};
    if (displayName != null) data['display_name'] = displayName;
    if (birthDate != null) {
      data['birth_date'] = birthDate.toIso8601String().split('T').first;
    }
    if (zodiacSign != null) data['zodiac_sign'] = zodiacSign;

    return await _supabaseService.updateProfile(userId, data);
  }

  /// Update premium status
  Future<UserModel> updatePremiumStatus({
    required bool isPremium,
    DateTime? premiumUntil,
  }) async {
    final userId = currentUserId;
    if (userId == null) {
      throw Exception('User not logged in');
    }

    final data = <String, dynamic>{
      'is_premium': isPremium,
    };
    if (premiumUntil != null) {
      data['premium_until'] = premiumUntil.toIso8601String();
    }

    return await _supabaseService.updateProfile(userId, data);
  }

  /// Listen to auth state changes
  Stream<UserModel?> get authStateChanges {
    return _supabaseService.authStateChanges.asyncMap((state) async {
      if (state.session?.user == null) return null;
      return await _supabaseService.getProfile(state.session!.user.id);
    });
  }
}

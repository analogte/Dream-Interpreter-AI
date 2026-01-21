import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/supabase_constants.dart';
import '../models/dream_model.dart';
import '../models/user_model.dart';
import '../models/lucky_number_model.dart';

/// Service for Supabase operations
class SupabaseService {
  late final SupabaseClient _client;

  SupabaseService() {
    _client = Supabase.instance.client;
  }

  /// Get current user ID
  String? get currentUserId => _client.auth.currentUser?.id;

  /// Check if user is logged in
  bool get isLoggedIn => currentUserId != null;

  // ============ AUTH ============

  /// Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(
      email: email,
      password: password,
    );
  }

  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Get current session
  Session? get currentSession => _client.auth.currentSession;

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // ============ PROFILES ============

  /// Get user profile
  Future<UserModel?> getProfile(String userId) async {
    final response = await _client
        .from(SupabaseConstants.profilesTable)
        .select()
        .eq(SupabaseConstants.colId, userId)
        .maybeSingle();

    if (response == null) return null;
    return UserModel.fromJson(response);
  }

  /// Create or update user profile
  Future<UserModel> upsertProfile(UserModel user) async {
    final response = await _client
        .from(SupabaseConstants.profilesTable)
        .upsert(user.toJson())
        .select()
        .single();

    return UserModel.fromJson(response);
  }

  /// Update user profile
  Future<UserModel> updateProfile(String userId, Map<String, dynamic> data) async {
    data['updated_at'] = DateTime.now().toIso8601String();

    final response = await _client
        .from(SupabaseConstants.profilesTable)
        .update(data)
        .eq(SupabaseConstants.colId, userId)
        .select()
        .single();

    return UserModel.fromJson(response);
  }

  // ============ DREAMS ============

  /// Save a dream interpretation
  Future<DreamModel> saveDream(DreamModel dream) async {
    final response = await _client
        .from(SupabaseConstants.dreamsTable)
        .insert(dream.toJson())
        .select()
        .single();

    return DreamModel.fromJson(response);
  }

  /// Get all dreams for a user
  Future<List<DreamModel>> getDreams(String userId, {int limit = 50}) async {
    final response = await _client
        .from(SupabaseConstants.dreamsTable)
        .select()
        .eq(SupabaseConstants.colUserId, userId)
        .order(SupabaseConstants.colCreatedAt, ascending: false)
        .limit(limit);

    return (response as List).map((e) => DreamModel.fromJson(e)).toList();
  }

  /// Get a single dream by ID
  Future<DreamModel?> getDream(String dreamId) async {
    final response = await _client
        .from(SupabaseConstants.dreamsTable)
        .select()
        .eq(SupabaseConstants.colId, dreamId)
        .maybeSingle();

    if (response == null) return null;
    return DreamModel.fromJson(response);
  }

  /// Update a dream
  Future<DreamModel> updateDream(String dreamId, Map<String, dynamic> data) async {
    final response = await _client
        .from(SupabaseConstants.dreamsTable)
        .update(data)
        .eq(SupabaseConstants.colId, dreamId)
        .select()
        .single();

    return DreamModel.fromJson(response);
  }

  /// Delete a dream
  Future<void> deleteDream(String dreamId) async {
    await _client
        .from(SupabaseConstants.dreamsTable)
        .delete()
        .eq(SupabaseConstants.colId, dreamId);
  }

  /// Toggle favorite status
  Future<DreamModel> toggleFavorite(String dreamId, bool isFavorite) async {
    return updateDream(dreamId, {'is_favorite': isFavorite});
  }

  // ============ DAILY NUMBERS ============

  /// Get daily numbers for a zodiac sign
  Future<DailyNumberModel?> getDailyNumbers({
    required DateTime date,
    required String zodiacSign,
  }) async {
    final dateStr = date.toIso8601String().split('T').first;

    final response = await _client
        .from(SupabaseConstants.dailyNumbersTable)
        .select()
        .eq(SupabaseConstants.colDate, dateStr)
        .eq(SupabaseConstants.colZodiacSign, zodiacSign)
        .maybeSingle();

    if (response == null) return null;
    return DailyNumberModel.fromJson(response);
  }

  /// Save daily numbers
  Future<DailyNumberModel> saveDailyNumbers(DailyNumberModel dailyNumber) async {
    final response = await _client
        .from(SupabaseConstants.dailyNumbersTable)
        .upsert(dailyNumber.toJson())
        .select()
        .single();

    return DailyNumberModel.fromJson(response);
  }

  // ============ EDGE FUNCTIONS ============

  /// Call an edge function
  Future<Map<String, dynamic>> callEdgeFunction(
    String functionName, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _client.functions.invoke(
      functionName,
      body: body,
    );

    if (response.status != 200) {
      throw Exception('Edge function error: ${response.status}');
    }

    return response.data as Map<String, dynamic>;
  }
}

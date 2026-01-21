import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/dream_model.dart';
import '../services/supabase_service.dart';

/// Repository for managing dreams
class DreamRepository {
  final SupabaseService _supabaseService;
  static const String _localDreamsKey = 'local_dreams';

  DreamRepository(this._supabaseService);

  /// Get all dreams for current user
  Future<List<DreamModel>> getDreams() async {
    final userId = _supabaseService.currentUserId;

    if (userId != null) {
      // Get from Supabase if logged in
      return await _supabaseService.getDreams(userId);
    } else {
      // Get from local storage if not logged in
      return await _getLocalDreams();
    }
  }

  /// Save a new dream
  Future<DreamModel> saveDream(DreamModel dream) async {
    final userId = _supabaseService.currentUserId;

    if (userId != null) {
      // Save to Supabase if logged in
      final dreamWithUser = dream.copyWith(userId: userId);
      return await _supabaseService.saveDream(dreamWithUser);
    } else {
      // Save to local storage if not logged in
      return await _saveLocalDream(dream);
    }
  }

  /// Delete a dream
  Future<void> deleteDream(String dreamId) async {
    final userId = _supabaseService.currentUserId;

    if (userId != null) {
      // Delete from Supabase
      await _supabaseService.deleteDream(dreamId);
    } else {
      // Delete from local storage
      await _deleteLocalDream(dreamId);
    }
  }

  /// Toggle favorite status
  Future<DreamModel> toggleFavorite(String dreamId, bool isFavorite) async {
    final userId = _supabaseService.currentUserId;

    if (userId != null) {
      return await _supabaseService.toggleFavorite(dreamId, isFavorite);
    } else {
      return await _toggleLocalFavorite(dreamId, isFavorite);
    }
  }

  /// Sync local dreams to Supabase when user logs in
  Future<void> syncLocalDreamsToCloud() async {
    final userId = _supabaseService.currentUserId;
    if (userId == null) return;

    final localDreams = await _getLocalDreams();

    for (final dream in localDreams) {
      final dreamWithUser = dream.copyWith(userId: userId);
      await _supabaseService.saveDream(dreamWithUser);
    }

    // Clear local dreams after sync
    await _clearLocalDreams();
  }

  // ============ LOCAL STORAGE METHODS ============

  Future<List<DreamModel>> _getLocalDreams() async {
    final prefs = await SharedPreferences.getInstance();
    final dreamsJson = prefs.getStringList(_localDreamsKey) ?? [];

    return dreamsJson
        .map((json) => DreamModel.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<DreamModel> _saveLocalDream(DreamModel dream) async {
    final prefs = await SharedPreferences.getInstance();
    final dreamsJson = prefs.getStringList(_localDreamsKey) ?? [];

    // Generate a local ID
    final dreamWithId = dream.copyWith(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
    );

    dreamsJson.add(jsonEncode(dreamWithId.toJson()));
    await prefs.setStringList(_localDreamsKey, dreamsJson);

    return dreamWithId;
  }

  Future<void> _deleteLocalDream(String dreamId) async {
    final prefs = await SharedPreferences.getInstance();
    final dreamsJson = prefs.getStringList(_localDreamsKey) ?? [];

    final updatedDreams = dreamsJson.where((json) {
      final dream = DreamModel.fromJson(jsonDecode(json));
      return dream.id != dreamId;
    }).toList();

    await prefs.setStringList(_localDreamsKey, updatedDreams);
  }

  Future<DreamModel> _toggleLocalFavorite(String dreamId, bool isFavorite) async {
    final prefs = await SharedPreferences.getInstance();
    final dreamsJson = prefs.getStringList(_localDreamsKey) ?? [];

    DreamModel? updatedDream;
    final updatedDreams = dreamsJson.map((json) {
      final dream = DreamModel.fromJson(jsonDecode(json));
      if (dream.id == dreamId) {
        updatedDream = dream.copyWith(isFavorite: isFavorite);
        return jsonEncode(updatedDream!.toJson());
      }
      return json;
    }).toList();

    await prefs.setStringList(_localDreamsKey, updatedDreams);

    if (updatedDream == null) {
      throw Exception('Dream not found');
    }

    return updatedDream!;
  }

  Future<void> _clearLocalDreams() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_localDreamsKey);
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_provider.dart';

// ============ PREMIUM STATE ============

class PremiumState {
  final bool isPremium;
  final DateTime? premiumUntil;
  final int freeInterpretationsLeft;
  final int dailyLimit;

  const PremiumState({
    this.isPremium = false,
    this.premiumUntil,
    this.freeInterpretationsLeft = 3,
    this.dailyLimit = 3,
  });

  PremiumState copyWith({
    bool? isPremium,
    DateTime? premiumUntil,
    int? freeInterpretationsLeft,
    int? dailyLimit,
  }) {
    return PremiumState(
      isPremium: isPremium ?? this.isPremium,
      premiumUntil: premiumUntil ?? this.premiumUntil,
      freeInterpretationsLeft:
          freeInterpretationsLeft ?? this.freeInterpretationsLeft,
      dailyLimit: dailyLimit ?? this.dailyLimit,
    );
  }

  bool get canInterpret => isPremium || freeInterpretationsLeft > 0;

  bool get isPremiumActive {
    if (!isPremium) return false;
    if (premiumUntil == null) return true;
    return premiumUntil!.isAfter(DateTime.now());
  }
}

// ============ PREMIUM NOTIFIER ============

final premiumNotifierProvider =
    StateNotifierProvider<PremiumNotifier, PremiumState>((ref) {
  return PremiumNotifier(ref);
});

class PremiumNotifier extends StateNotifier<PremiumState> {
  final Ref _ref;
  static const String _freeCountKey = 'free_interpretations_count';
  static const String _lastDateKey = 'last_interpretation_date';
  static const int _dailyFreeLimit = 3;

  PremiumNotifier(this._ref) : super(const PremiumState()) {
    _init();
  }

  Future<void> _init() async {
    // Check user premium status
    final user = _ref.read(currentUserProvider);
    if (user != null && user.isPremiumActive) {
      state = state.copyWith(
        isPremium: true,
        premiumUntil: user.premiumUntil,
      );
      return;
    }

    // Load free interpretations count
    await _loadFreeCount();
  }

  Future<void> _loadFreeCount() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString(_lastDateKey);
    final today = DateTime.now().toIso8601String().split('T').first;

    if (lastDate != today) {
      // Reset count for new day
      await prefs.setInt(_freeCountKey, _dailyFreeLimit);
      await prefs.setString(_lastDateKey, today);
      state = state.copyWith(freeInterpretationsLeft: _dailyFreeLimit);
    } else {
      final count = prefs.getInt(_freeCountKey) ?? _dailyFreeLimit;
      state = state.copyWith(freeInterpretationsLeft: count);
    }
  }

  Future<void> useInterpretation() async {
    if (state.isPremiumActive) return;

    if (state.freeInterpretationsLeft <= 0) {
      throw Exception('ครบจำนวนการทำนายฟรีวันนี้แล้ว');
    }

    final newCount = state.freeInterpretationsLeft - 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_freeCountKey, newCount);

    state = state.copyWith(freeInterpretationsLeft: newCount);
  }

  Future<void> restoreFreeCount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_freeCountKey, _dailyFreeLimit);
    state = state.copyWith(freeInterpretationsLeft: _dailyFreeLimit);
  }

  void updatePremiumStatus({
    required bool isPremium,
    DateTime? premiumUntil,
  }) {
    state = state.copyWith(
      isPremium: isPremium,
      premiumUntil: premiumUntil,
    );
  }

  Future<void> activatePremium({
    required int months,
  }) async {
    final now = DateTime.now();
    final until = DateTime(
      now.year,
      now.month + months,
      now.day,
    );

    state = state.copyWith(
      isPremium: true,
      premiumUntil: until,
    );

    // Update in backend if logged in
    final user = _ref.read(currentUserProvider);
    if (user != null) {
      // TODO: Implement actual payment and update backend
      // Use _ref.read(authNotifierProvider.notifier) when implementing
    }
  }
}

// ============ CONVENIENCE PROVIDERS ============

/// Check if user can interpret (premium or has free count)
final canInterpretProvider = Provider<bool>((ref) {
  final premiumState = ref.watch(premiumNotifierProvider);
  return premiumState.canInterpret;
});

/// Get free interpretations left
final freeInterpretationsLeftProvider = Provider<int>((ref) {
  final premiumState = ref.watch(premiumNotifierProvider);
  return premiumState.freeInterpretationsLeft;
});

/// Check if user is premium
final isPremiumProvider = Provider<bool>((ref) {
  final premiumState = ref.watch(premiumNotifierProvider);
  return premiumState.isPremiumActive;
});

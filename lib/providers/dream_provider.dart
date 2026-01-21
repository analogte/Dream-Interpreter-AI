import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/dream_model.dart';
import '../data/repositories/dream_repository.dart';
import '../data/repositories/ai_repository.dart';
import '../data/services/supabase_service.dart';
import '../data/services/claude_service.dart';
import '../data/services/share_service.dart';

// ============ SERVICE PROVIDERS ============

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

final claudeServiceProvider = Provider<ClaudeService>((ref) {
  // API key will be passed from environment or Supabase Edge Function
  return ClaudeService();
});

final shareServiceProvider = Provider<ShareService>((ref) {
  return ShareService();
});

// ============ REPOSITORY PROVIDERS ============

final dreamRepositoryProvider = Provider<DreamRepository>((ref) {
  final supabaseService = ref.watch(supabaseServiceProvider);
  return DreamRepository(supabaseService);
});

final aiRepositoryProvider = Provider<AIRepository>((ref) {
  final claudeService = ref.watch(claudeServiceProvider);
  final supabaseService = ref.watch(supabaseServiceProvider);
  return AIRepository(claudeService, supabaseService);
});

// ============ STATE PROVIDERS ============

/// Current dream text being entered
final dreamTextProvider = StateProvider<String>((ref) => '');

/// Current interpretation result
final interpretationProvider = StateProvider<InterpretationResponse?>((ref) => null);

/// Loading state for interpretation
final isInterpretingProvider = StateProvider<bool>((ref) => false);

/// Error message for interpretation
final interpretErrorProvider = StateProvider<String?>((ref) => null);

// ============ NOTIFIER PROVIDERS ============

/// Dreams list notifier
final dreamsNotifierProvider =
    StateNotifierProvider<DreamsNotifier, AsyncValue<List<DreamModel>>>((ref) {
  final repository = ref.watch(dreamRepositoryProvider);
  return DreamsNotifier(repository);
});

class DreamsNotifier extends StateNotifier<AsyncValue<List<DreamModel>>> {
  final DreamRepository _repository;

  DreamsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadDreams();
  }

  Future<void> loadDreams() async {
    state = const AsyncValue.loading();
    try {
      final dreams = await _repository.getDreams();
      state = AsyncValue.data(dreams);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addDream(DreamModel dream) async {
    try {
      final savedDream = await _repository.saveDream(dream);
      state.whenData((dreams) {
        state = AsyncValue.data([savedDream, ...dreams]);
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteDream(String dreamId) async {
    try {
      await _repository.deleteDream(dreamId);
      state.whenData((dreams) {
        state = AsyncValue.data(
          dreams.where((d) => d.id != dreamId).toList(),
        );
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggleFavorite(String dreamId, bool isFavorite) async {
    try {
      final updatedDream = await _repository.toggleFavorite(dreamId, isFavorite);
      state.whenData((dreams) {
        state = AsyncValue.data(
          dreams.map((d) => d.id == dreamId ? updatedDream : d).toList(),
        );
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// ============ INTERPRETATION NOTIFIER ============

final interpretationNotifierProvider =
    StateNotifierProvider<InterpretationNotifier, InterpretationState>((ref) {
  final aiRepository = ref.watch(aiRepositoryProvider);
  final dreamRepository = ref.watch(dreamRepositoryProvider);
  final dreamsNotifier = ref.watch(dreamsNotifierProvider.notifier);
  return InterpretationNotifier(aiRepository, dreamRepository, dreamsNotifier);
});

class InterpretationState {
  final bool isLoading;
  final InterpretationResponse? response;
  final DreamModel? savedDream;
  final String? error;

  const InterpretationState({
    this.isLoading = false,
    this.response,
    this.savedDream,
    this.error,
  });

  InterpretationState copyWith({
    bool? isLoading,
    InterpretationResponse? response,
    DreamModel? savedDream,
    String? error,
  }) {
    return InterpretationState(
      isLoading: isLoading ?? this.isLoading,
      response: response ?? this.response,
      savedDream: savedDream ?? this.savedDream,
      error: error,
    );
  }
}

class InterpretationNotifier extends StateNotifier<InterpretationState> {
  final AIRepository _aiRepository;
  final DreamRepository _dreamRepository;
  final DreamsNotifier _dreamsNotifier;

  InterpretationNotifier(
    this._aiRepository,
    this._dreamRepository,
    this._dreamsNotifier,
  ) : super(const InterpretationState());

  Future<void> interpretDream(String dreamText) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _aiRepository.interpretDream(dreamText);
      state = state.copyWith(
        isLoading: false,
        response: response,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> saveDream(String dreamText) async {
    if (state.response == null) return;

    try {
      final dream = DreamModel(
        dreamText: dreamText,
        interpretation: state.response!.interpretation,
        luckyNumbers: state.response!.allNumbers,
        luckyNumbersMeaning: state.response!.numbersMeaning,
        mood: state.response!.mood,
        category: state.response!.category,
        createdAt: DateTime.now(),
      );

      final savedDream = await _dreamRepository.saveDream(dream);
      state = state.copyWith(savedDream: savedDream);

      // Update dreams list
      await _dreamsNotifier.loadDreams();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void reset() {
    state = const InterpretationState();
  }
}

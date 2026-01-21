import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/lucky_number_model.dart';
import '../data/repositories/ai_repository.dart';
import 'dream_provider.dart';

// ============ DAILY NUMBERS STATE ============

class DailyNumbersState {
  final bool isLoading;
  final DailyNumberModel? dailyNumber;
  final String? selectedZodiac;
  final String? error;

  const DailyNumbersState({
    this.isLoading = false,
    this.dailyNumber,
    this.selectedZodiac,
    this.error,
  });

  DailyNumbersState copyWith({
    bool? isLoading,
    DailyNumberModel? dailyNumber,
    String? selectedZodiac,
    String? error,
  }) {
    return DailyNumbersState(
      isLoading: isLoading ?? this.isLoading,
      dailyNumber: dailyNumber ?? this.dailyNumber,
      selectedZodiac: selectedZodiac ?? this.selectedZodiac,
      error: error,
    );
  }
}

// ============ DAILY NUMBERS NOTIFIER ============

final dailyNumbersNotifierProvider =
    StateNotifierProvider<DailyNumbersNotifier, DailyNumbersState>((ref) {
  final aiRepository = ref.watch(aiRepositoryProvider);
  return DailyNumbersNotifier(aiRepository);
});

class DailyNumbersNotifier extends StateNotifier<DailyNumbersState> {
  final AIRepository _aiRepository;

  DailyNumbersNotifier(this._aiRepository) : super(const DailyNumbersState());

  Future<void> loadDailyNumbers(String zodiacSign) async {
    state = state.copyWith(
      isLoading: true,
      selectedZodiac: zodiacSign,
      error: null,
    );

    try {
      final dailyNumber = await _aiRepository.getDailyNumbers(
        zodiacSign: zodiacSign,
      );

      state = state.copyWith(
        isLoading: false,
        dailyNumber: dailyNumber,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void selectZodiac(String zodiacSign) {
    state = state.copyWith(selectedZodiac: zodiacSign);
  }

  void reset() {
    state = const DailyNumbersState();
  }
}

// ============ ZODIAC PROVIDERS ============

/// All available zodiac signs
final zodiacSignsProvider = Provider<List<ZodiacSign>>((ref) {
  return ZodiacSign.values;
});

/// Selected zodiac sign
final selectedZodiacProvider = StateProvider<ZodiacSign?>((ref) => null);

/// Get zodiac from birth date
final zodiacFromBirthDateProvider =
    Provider.family<ZodiacSign, DateTime>((ref, birthDate) {
  return ZodiacSign.fromBirthDate(birthDate);
});

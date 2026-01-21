class SupabaseConstants {
  SupabaseConstants._();

  // Supabase Config - Replace with your actual values
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  // Table Names
  static const String profilesTable = 'profiles';
  static const String dreamsTable = 'dreams';
  static const String dailyNumbersTable = 'daily_numbers';

  // Column Names - Profiles
  static const String colId = 'id';
  static const String colDisplayName = 'display_name';
  static const String colBirthDate = 'birth_date';
  static const String colZodiacSign = 'zodiac_sign';
  static const String colIsPremium = 'is_premium';
  static const String colPremiumUntil = 'premium_until';
  static const String colCreatedAt = 'created_at';
  static const String colUpdatedAt = 'updated_at';

  // Column Names - Dreams
  static const String colUserId = 'user_id';
  static const String colDreamText = 'dream_text';
  static const String colInterpretation = 'interpretation';
  static const String colLuckyNumbers = 'lucky_numbers';
  static const String colLuckyNumbersMeaning = 'lucky_numbers_meaning';
  static const String colMood = 'mood';
  static const String colCategory = 'category';
  static const String colIsFavorite = 'is_favorite';

  // Column Names - Daily Numbers
  static const String colDate = 'date';
  static const String colLuckyColor = 'lucky_color';
  static const String colLuckyDirection = 'lucky_direction';
  static const String colAdvice = 'advice';

  // Edge Function Names
  static const String interpretDreamFunction = 'interpret-dream';
  static const String generateDailyNumbersFunction = 'generate-daily-numbers';
}

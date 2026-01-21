import 'dart:math';

/// Utility class for generating lucky numbers
class NumberGenerator {
  NumberGenerator._();

  static final Random _random = Random();

  /// Generate a random 2-digit lucky number (00-99)
  static String generateTwoDigit() {
    return _random.nextInt(100).toString().padLeft(2, '0');
  }

  /// Generate a random 3-digit lucky number (000-999)
  static String generateThreeDigit() {
    return _random.nextInt(1000).toString().padLeft(3, '0');
  }

  /// Generate a set of lucky numbers based on a seed string
  /// This creates reproducible numbers from dream text
  static List<String> generateFromSeed(String seed) {
    final hash = seed.hashCode.abs();
    final seededRandom = Random(hash);

    return [
      seededRandom.nextInt(100).toString().padLeft(2, '0'),
      seededRandom.nextInt(100).toString().padLeft(2, '0'),
      seededRandom.nextInt(1000).toString().padLeft(3, '0'),
    ];
  }

  /// Generate lucky numbers based on date
  static List<String> generateDailyNumbers(DateTime date) {
    final seed = '${date.year}${date.month}${date.day}';
    final hash = seed.hashCode.abs();
    final seededRandom = Random(hash);

    return [
      seededRandom.nextInt(100).toString().padLeft(2, '0'),
      seededRandom.nextInt(100).toString().padLeft(2, '0'),
      seededRandom.nextInt(1000).toString().padLeft(3, '0'),
    ];
  }

  /// Generate zodiac-specific lucky numbers
  static List<String> generateZodiacNumbers(String zodiacSign, DateTime date) {
    final seed = '$zodiacSign${date.year}${date.month}${date.day}';
    final hash = seed.hashCode.abs();
    final seededRandom = Random(hash);

    return [
      seededRandom.nextInt(100).toString().padLeft(2, '0'),
      seededRandom.nextInt(100).toString().padLeft(2, '0'),
      seededRandom.nextInt(1000).toString().padLeft(3, '0'),
    ];
  }

  /// Thai number meanings for reference
  static String getNumberMeaning(String number) {
    final meanings = {
      '0': 'ว่างเปล่า ความสงบ',
      '1': 'เริ่มต้นใหม่ ความเป็นผู้นำ',
      '2': 'คู่ครอง ความสมดุล',
      '3': 'ความสำเร็จ สามเส้า',
      '4': 'ความมั่นคง สี่ทิศ',
      '5': 'การเปลี่ยนแปลง ห้าธาตุ',
      '6': 'ความรัก ครอบครัว',
      '7': 'โชคลาภ ความศักดิ์สิทธิ์',
      '8': 'ความมั่งคั่ง อินฟินิตี้',
      '9': 'ความสมบูรณ์ เลขมงคล',
    };

    if (number.length == 1) {
      return meanings[number] ?? 'เลขมงคล';
    }

    // For multi-digit numbers, combine meanings
    final chars = number.split('');
    final combinedMeanings =
        chars.map((c) => meanings[c] ?? '').where((m) => m.isNotEmpty).toList();

    return combinedMeanings.join(' + ');
  }

  /// Calculate the sum of digits and reduce to single digit
  static int reduceToSingleDigit(String number) {
    var sum = number.split('').map(int.parse).reduce((a, b) => a + b);

    while (sum >= 10) {
      sum = sum.toString().split('').map(int.parse).reduce((a, b) => a + b);
    }

    return sum;
  }

  /// Check if a number is considered lucky in Thai culture
  static bool isLuckyNumber(String number) {
    final luckyDigits = {'6', '8', '9'};
    final unluckyDigits = {'4', '0'};

    final digits = number.split('');

    // Check if contains more lucky digits than unlucky
    final luckyCount = digits.where((d) => luckyDigits.contains(d)).length;
    final unluckyCount = digits.where((d) => unluckyDigits.contains(d)).length;

    return luckyCount > unluckyCount;
  }
}

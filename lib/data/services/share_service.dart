import 'package:share_plus/share_plus.dart';
import '../models/dream_model.dart';
import '../../core/constants/app_strings.dart';

/// Service for sharing dream interpretations
class ShareService {
  ShareService();

  /// Share dream interpretation to social media
  Future<void> shareDream(DreamModel dream) async {
    final text = AppStrings.shareText(
      dream: dream.dreamText,
      interpretation: dream.interpretation ?? '',
      numbers: dream.luckyNumbers,
    );

    await Share.share(
      text,
      subject: 'ทำนายฝัน - ${dream.formattedDate}',
    );
  }

  /// Share lucky numbers only
  Future<void> shareLuckyNumbers(List<String> numbers) async {
    final twoDigit = numbers.where((n) => n.length == 2).join(', ');
    final threeDigit = numbers.where((n) => n.length == 3).join(', ');

    final text = '''
เลขเด็ดจากทำนายฝัน AI

เลข 2 ตัว: $twoDigit
เลข 3 ตัว: $threeDigit

ทำนายโดย: ทำนายฝัน AI
''';

    await Share.share(text, subject: 'เลขเด็ดจากทำนายฝัน');
  }

  /// Share daily lucky numbers
  Future<void> shareDailyNumbers({
    required String zodiacSign,
    required List<String> numbers,
    String? luckyColor,
    String? advice,
  }) async {
    final twoDigit = numbers.where((n) => n.length == 2).join(', ');
    final threeDigit = numbers.where((n) => n.length == 3).join(', ');

    var text = '''
เลขเด็ดประจำวัน - $zodiacSign

เลข 2 ตัว: $twoDigit
เลข 3 ตัว: $threeDigit
''';

    if (luckyColor != null) {
      text += '\nสีมงคล: $luckyColor';
    }

    if (advice != null) {
      text += '\n\n$advice';
    }

    text += '\n\nทำนายโดย: ทำนายฝัน AI';

    await Share.share(text, subject: 'เลขเด็ดประจำวัน - $zodiacSign');
  }

  /// Share app
  Future<void> shareApp() async {
    const text = '''
แนะนำแอป "ทำนายฝัน AI"

เล่าความฝัน รับเลขเด็ด!
แอปทำนายฝันด้วย AI พร้อมตีเลขเด็ดแม่นๆ

ดาวน์โหลดได้ที่: [App Link]
''';

    await Share.share(text, subject: 'แนะนำแอปทำนายฝัน AI');
  }
}

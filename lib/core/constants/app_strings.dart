class AppStrings {
  AppStrings._();

  // App Info
  static const String appName = 'ทำนายฝัน AI';
  static const String appTagline = 'เล่าความฝัน รับเลขเด็ด';

  // Navigation
  static const String home = 'หน้าแรก';
  static const String history = 'ประวัติ';
  static const String dailyNumber = 'เลขประจำวัน';
  static const String settings = 'ตั้งค่า';

  // Home Screen
  static const String dreamInputHint = 'เล่าความฝันของคุณ...';
  static const String dreamInputTitle = 'ฝันเห็นอะไรมา?';
  static const String interpretButton = 'ทำนายฝัน';
  static const String todayLuckyNumber = 'เลขเด็ดประจำวัน';

  // Interpret Screen
  static const String interpreting = 'กำลังทำนาย...';
  static const String interpretation = 'คำทำนาย';
  static const String luckyNumbers = 'เลขเด็ด';
  static const String twoDigit = '2 ตัว';
  static const String threeDigit = '3 ตัว';
  static const String advice = 'คำแนะนำ';
  static const String share = 'แชร์';
  static const String save = 'บันทึก';
  static const String saved = 'บันทึกแล้ว';

  // History Screen
  static const String dreamHistory = 'ประวัติความฝัน';
  static const String noDreams = 'ยังไม่มีประวัติความฝัน';
  static const String deleteDream = 'ลบความฝัน';
  static const String confirmDelete = 'ต้องการลบความฝันนี้?';

  // Daily Number Screen
  static const String selectZodiac = 'เลือกราศี';
  static const String luckyColor = 'สีมงคล';
  static const String luckyDirection = 'ทิศมงคล';

  // Settings
  static const String darkMode = 'โหมดกลางคืน';
  static const String notifications = 'การแจ้งเตือน';
  static const String language = 'ภาษา';
  static const String about = 'เกี่ยวกับ';
  static const String premium = 'Premium';
  static const String restorePurchase = 'กู้คืนการซื้อ';
  static const String privacyPolicy = 'นโยบายความเป็นส่วนตัว';
  static const String termsOfService = 'ข้อตกลงการใช้งาน';

  // Premium
  static const String goPremium = 'อัพเกรดเป็น Premium';
  static const String premiumBenefits = 'สิทธิพิเศษ Premium';
  static const String noAds = 'ไม่มีโฆษณา';
  static const String detailedInterpretation = 'ทำนายละเอียดขึ้น';
  static const String specialNumbers = 'เลขเด็ดพิเศษ';
  static const String exportHistory = 'Export ประวัติ';

  // Errors
  static const String errorOccurred = 'เกิดข้อผิดพลาด';
  static const String tryAgain = 'ลองอีกครั้ง';
  static const String noInternet = 'ไม่มีการเชื่อมต่ออินเทอร์เน็ต';
  static const String emptyDream = 'กรุณาเล่าความฝันก่อน';
  static const String dreamTooShort = 'กรุณาเล่าความฝันให้ละเอียดกว่านี้';

  // Zodiac Signs
  static const List<String> zodiacSigns = [
    'ราศีเมษ',
    'ราศีพฤษภ',
    'ราศีเมถุน',
    'ราศีกรกฎ',
    'ราศีสิงห์',
    'ราศีกันย์',
    'ราศีตุลย์',
    'ราศีพิจิก',
    'ราศีธนู',
    'ราศีมังกร',
    'ราศีกุมภ์',
    'ราศีมีน',
  ];

  // Dream Categories
  static const List<String> dreamCategories = [
    'สัตว์',
    'คน',
    'สิ่งของ',
    'ธรรมชาติ',
    'อื่นๆ',
  ];

  // Share Text Template
  static String shareText({
    required String dream,
    required String interpretation,
    required List<String> numbers,
  }) {
    return '''
ฝันเห็น: $dream

คำทำนาย: $interpretation

เลขเด็ด: ${numbers.join(', ')}

ทำนายโดย: ทำนายฝัน AI
''';
  }
}

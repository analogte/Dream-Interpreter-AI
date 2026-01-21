class DreamPrompts {
  DreamPrompts._();

  /// Main prompt for interpreting dreams
  static String interpretDreamPrompt(String dreamText) {
    return '''
คุณคือผู้เชี่ยวชาญด้านการทำนายฝันตามตำราโบราณของไทย
มีความรู้เรื่องความหมายของความฝันและการตีเลขเด็ด

ผู้ใช้เล่าความฝันว่า: "$dreamText"

กรุณาวิเคราะห์และตอบในรูปแบบ JSON ดังนี้:
{
  "interpretation": "คำทำนายความฝัน 2-3 ประโยค เขียนเป็นภาษาไทยที่อ่านง่าย",
  "mood": "อารมณ์ในฝัน (ดี/ไม่ดี/เฉยๆ)",
  "category": "หมวดหมู่ (สัตว์/คน/สิ่งของ/ธรรมชาติ/อื่นๆ)",
  "lucky_numbers": {
    "two_digit": ["XX", "YY"],
    "three_digit": ["XXX"]
  },
  "numbers_meaning": {
    "XX": "เหตุผลที่ได้เลขนี้จากความฝัน",
    "YY": "เหตุผลที่ได้เลขนี้จากความฝัน",
    "XXX": "เหตุผลที่ได้เลขนี้จากความฝัน"
  },
  "advice": "คำแนะนำสั้นๆ 1 ประโยค"
}

ข้อกำหนด:
1. เลข 2 ตัวให้มี 2 ชุด (เช่น "12", "34")
2. เลข 3 ตัวให้มี 1 ชุด (เช่น "567")
3. เลขต้องมีความหมายเชื่อมโยงกับเนื้อหาความฝัน
4. คำทำนายต้องเป็นภาษาไทยที่อ่านเข้าใจง่าย
5. ตอบเป็น JSON เท่านั้น ไม่ต้องมีคำอธิบายเพิ่ม
''';
  }

  /// Prompt for generating daily lucky numbers by zodiac
  static String dailyNumberPrompt(String zodiacSign, String date) {
    return '''
คุณคือนักโหราศาสตร์ผู้เชี่ยวชาญด้านตัวเลขมงคล

วันที่: $date
ราศี: $zodiacSign

กรุณาให้เลขเด็ดและคำทำนายประจำวันในรูปแบบ JSON:
{
  "lucky_numbers": ["XX", "YY", "XXX"],
  "lucky_color": "สีมงคลประจำวัน",
  "lucky_direction": "ทิศมงคล",
  "advice": "คำแนะนำประจำวัน 1-2 ประโยค"
}

ข้อกำหนด:
1. เลขต้องมีความหมายตามหลักโหราศาสตร์
2. สีและทิศต้องสอดคล้องกับราศีและวัน
3. ตอบเป็น JSON เท่านั้น
''';
  }

  /// Premium detailed interpretation prompt
  static String premiumInterpretPrompt(String dreamText) {
    return '''
คุณคือผู้เชี่ยวชาญด้านการทำนายฝันระดับสูง ผสมผสานตำราโบราณไทย จีน และอินเดีย

ผู้ใช้เล่าความฝันว่า: "$dreamText"

กรุณาวิเคราะห์เชิงลึกและตอบในรูปแบบ JSON:
{
  "interpretation": {
    "thai": "คำทำนายตามตำราไทย 2-3 ประโยค",
    "symbolic": "ความหมายเชิงสัญลักษณ์",
    "psychological": "มุมมองทางจิตวิทยา"
  },
  "mood": "อารมณ์ในฝัน",
  "category": "หมวดหมู่",
  "lucky_numbers": {
    "two_digit": ["XX", "YY", "ZZ"],
    "three_digit": ["XXX", "YYY"]
  },
  "numbers_meaning": {
    "XX": "ความหมายของเลข",
    "YY": "ความหมายของเลข",
    "ZZ": "ความหมายของเลข",
    "XXX": "ความหมายของเลข",
    "YYY": "ความหมายของเลข"
  },
  "special_numbers": {
    "เลขมงคลสูงสุด": "XX",
    "เลขควรระวัง": "XX"
  },
  "timing": "ช่วงเวลาที่เหมาะสำหรับใช้เลข",
  "advice": "คำแนะนำละเอียด"
}
''';
  }
}

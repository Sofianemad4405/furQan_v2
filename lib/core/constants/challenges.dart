import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

/// Challenge icon data - maps icon names to Islamic Icons
class ChallengeIcon {
  final IconData icon;
  final Color color;

  const ChallengeIcon(this.icon, this.color);
}

/// Icon constants for challenges
const _kBlue = Color(0xFF3B82F6);
const _kIndigo = Color(0xFF6366F1);
const _kGreen = Color(0xFF10B981);
const _kEmerald = Color(0xFF059669);
const _kPurple = Color(0xFF8B5CF6);
const _kSky = Color(0xFF0EA5E9);
const _kAmber = Color(0xFFF59E0B);
const _kPink = Color(0xFFEC4899);
const _kRed = Color(0xFFEF4444);
const _kTeal = Color(0xFF14B8A6);
const _kGray = Color(0xFF6B7280);
const _kSlate = Color(0xFF0F172A);
const _kLime = Color(0xFF22C55E);
const _kWhite = Color(0xFFFFFFFF);

/// Map of icon names to ChallengeIcon instances
const Map<String, ChallengeIcon> _challengeIcons = {
  // Reading icons
  'book': ChallengeIcon(FlutterIslamicIcons.solidQuran, _kBlue),
  'book_open': ChallengeIcon(FlutterIslamicIcons.quran, _kIndigo),
  'mosque': ChallengeIcon(FlutterIslamicIcons.solidMosque, _kGreen),
  'quran': ChallengeIcon(FlutterIslamicIcons.solidQuran2, _kEmerald),
  'scroll': ChallengeIcon(FlutterIslamicIcons.quran, _kPurple),
  'page': ChallengeIcon(FlutterIslamicIcons.quran, _kSky),
  'ten': ChallengeIcon(Icons.looks_one_rounded, _kAmber),
  'night': ChallengeIcon(Icons.nightlight_rounded, _kIndigo),
  'wind': ChallengeIcon(Icons.air_rounded, _kTeal),
  'headphones': ChallengeIcon(Icons.headphones_rounded, _kPink),

  // Dhikr icons
  'sparkles': ChallengeIcon(Icons.auto_awesome_rounded, _kAmber),
  'dove': ChallengeIcon(Icons.flutter_dash_rounded, _kGreen),
  'sunset': ChallengeIcon(Icons.wb_twilight_rounded, Color(0xFFFF6B6B)),
  'sunrise': ChallengeIcon(Icons.wb_sunny_rounded, _kAmber),
  'heart_yellow': ChallengeIcon(Icons.favorite_rounded, _kAmber),
  'heart_green': ChallengeIcon(Icons.favorite_rounded, _kGreen),
  'heart_blue': ChallengeIcon(Icons.favorite_rounded, _kBlue),
  'beads': ChallengeIcon(FlutterIslamicIcons.tasbih, _kPurple),
  'hands': ChallengeIcon(FlutterIslamicIcons.prayer, _kGreen),
  'moon': ChallengeIcon(FlutterIslamicIcons.solidCrescentMoon, _kIndigo),
  'kaaba': ChallengeIcon(FlutterIslamicIcons.solidKaaba, _kSlate),
  'star': ChallengeIcon(Icons.star_rounded, _kAmber),

  // Prayer icons
  'prayer': ChallengeIcon(FlutterIslamicIcons.solidPrayingPerson, _kGreen),
  'person_praying': ChallengeIcon(FlutterIslamicIcons.prayingPerson, _kIndigo),
  'sun': ChallengeIcon(Icons.wb_sunny_rounded, _kAmber),
  'galaxy': ChallengeIcon(Icons.nights_stay_rounded, _kPurple),
  'water': ChallengeIcon(Icons.water_drop_rounded, _kSky),

  // Fasting icons
  'milk': ChallengeIcon(Icons.local_cafe_rounded, _kWhite),
  'calendar': ChallengeIcon(Icons.calendar_month_rounded, _kBlue),
  'full_moon': ChallengeIcon(Icons.circle_rounded, _kAmber),

  // Charity icons
  'charity': ChallengeIcon(FlutterIslamicIcons.zakat, _kGreen),
  'drop': ChallengeIcon(Icons.water_drop_rounded, _kSky),
  'utensils': ChallengeIcon(Icons.restaurant_rounded, _kAmber),
  'handshake': ChallengeIcon(Icons.handshake_rounded, _kGreen),
  'plant': ChallengeIcon(Icons.eco_rounded, _kLime),
  'trash': ChallengeIcon(Icons.delete_rounded, _kGray),
  'infinity': ChallengeIcon(Icons.all_inclusive_rounded, _kPurple),

  // Learning icons
  'books': ChallengeIcon(FlutterIslamicIcons.solidQuran, _kBlue),
  'brain': ChallengeIcon(Icons.psychology_rounded, _kPink),
  'refresh': ChallengeIcon(Icons.refresh_rounded, _kGreen),
  'graduation': ChallengeIcon(Icons.school_rounded, _kAmber),
  'lightbulb': ChallengeIcon(Icons.lightbulb_rounded, _kAmber),
  'teacher': ChallengeIcon(Icons.person_rounded, _kIndigo),

  // Behavior icons
  'no': ChallengeIcon(Icons.block_rounded, _kRed),
  'phone': ChallengeIcon(Icons.phone_rounded, _kGreen),
  'heart': ChallengeIcon(Icons.favorite_rounded, _kRed),
  'smile': ChallengeIcon(Icons.sentiment_satisfied_rounded, _kAmber),
  'hospital': ChallengeIcon(Icons.local_hospital_rounded, _kRed),
  'family': ChallengeIcon(Icons.family_restroom_rounded, _kBlue),
  'eye': ChallengeIcon(Icons.visibility_rounded, _kGray),
  'meditation': ChallengeIcon(FlutterIslamicIcons.prayer, _kGreen),
  'check': ChallengeIcon(Icons.check_circle_rounded, _kGreen),
  'peace': ChallengeIcon(Icons.sentiment_satisfied_alt_rounded, _kGreen),
  'bow': ChallengeIcon(Icons.accessibility_rounded, _kPurple),
  'broom': ChallengeIcon(Icons.cleaning_services_rounded, _kGray),
  'think': ChallengeIcon(Icons.psychology_alt_rounded, _kIndigo),
  'note': ChallengeIcon(Icons.edit_note_rounded, _kBlue),
  'no_phone': ChallengeIcon(Icons.phonelink_off_rounded, _kRed),
  'wave': ChallengeIcon(Icons.waving_hand_rounded, _kAmber),
  'megaphone': ChallengeIcon(Icons.campaign_rounded, _kIndigo),
  'laptop': ChallengeIcon(Icons.laptop_rounded, _kBlue),
  'breakfast': ChallengeIcon(Icons.free_breakfast_rounded, _kAmber),
};

/// Default icon when icon name is not found
const ChallengeIcon _defaultIcon = ChallengeIcon(
  Icons.check_circle_rounded,
  _kGreen,
);

/// Get the Material Icon for a challenge based on its icon name
ChallengeIcon getChallengeIcon(String iconName) {
  return _challengeIcons[iconName] ?? _defaultIcon;
}

const List<Map<String, dynamic>> kDailyChallengesTemplates = [
  // --- قسم القرآن الكريم (القراءة) ---
  {
    "id": 1,
    "title": "Read 1 Page",
    "description": "Read at least one page of Quran",
    "icon": "page",
    "target": 1,
    "title_ar": "اقرأ صفحة واحدة",
    "description_ar": "اقرأ صفحة واحدة على الأقل من المصحف",
    "reward": 50,
  },
  {
    "id": 2,
    "title": "Read 1 Juz",
    "description": "Complete reading one full Juz",
    "icon": "book_open",
    "target": 1,
    "title_ar": "اقرأ جزءاً كاملاً",
    "description_ar": "أتمم قراءة جزء كامل من القرآن اليوم",
    "reward": 500,
  },
  {
    "id": 3,
    "title": "Read Surah Al-Mulk",
    "description": "Read Surah Al-Mulk before sleep",
    "icon": "galaxy",
    "target": 1,
    "title_ar": "اقرأ سورة الملك",
    "description_ar": "اقرأ سورة الملك الليلة للتحصين",
    "reward": 150,
  },
  {
    "id": 4,
    "title": "Read Surah Al-Kahf",
    "description": "Read Surah Al-Kahf (Friday Sunnah)",
    "icon": "mosque",
    "target": 1,
    "title_ar": "اقرأ سورة الكهف",
    "description_ar": "اقرأ سورة الكهف (سنة الجمعة)",
    "reward": 300,
  },
  {
    "id": 5,
    "title": "Read Surah Yaseen",
    "description": "Read Surah Yaseen fully",
    "icon": "scroll",
    "target": 1,
    "title_ar": "اقرأ سورة يس",
    "description_ar": "اقرأ سورة يس كاملة",
    "reward": 200,
  },
  {
    "id": 6,
    "title": "Read Surah Al-Waqi'ah",
    "description": "Read Surah Al-Waqi'ah",
    "icon": "book",
    "target": 1,
    "title_ar": "اقرأ سورة الواقعة",
    "description_ar": "اقرأ سورة الواقعة",
    "reward": 150,
  },
  {
    "id": 7,
    "title": "Read 5 Ayahs",
    "description": "Read any 5 verses with reflection",
    "icon": "scroll",
    "target": 5,
    "title_ar": "اقرأ 5 آيات",
    "description_ar": "اقرأ 5 آيات بتدبر",
    "reward": 50,
  },
  {
    "id": 8,
    "title": "Recite Ayat Al-Kursi",
    "description": "Recite Ayat Al-Kursi once",
    "icon": "mosque",
    "target": 1,
    "title_ar": "اقرأ آية الكرسي",
    "description_ar": "اقرأ آية الكرسي مرة واحدة",
    "reward": 50,
  },

  // --- قسم الاستماع (Listening) ---
  {
    "id": 9,
    "title": "Listen to Quran",
    "description": "Listen to Quran recitation for 15 mins",
    "icon": "headphones",
    "target": 1,
    "title_ar": "استمع للقرآن",
    "description_ar": "استمع لتلاوة عطرة لمدة 15 دقيقة",
    "reward": 70,
  },
  {
    "id": 10,
    "title": "Listen to Surah Al-Baqarah",
    "description": "Listen to Surah Al-Baqarah",
    "icon": "headphones",
    "target": 1,
    "title_ar": "استمع للبقرة",
    "description_ar": "استمع لسورة البقرة في الخلفية",
    "reward": 200,
  },

  // --- قسم الأذكار والتسبيح (Dhikr & Counter) ---
  {
    "id": 11,
    "title": "Morning Adhkar",
    "description": "Read the Morning Adhkar fully",
    "icon": "sunrise",
    "target": 1,
    "title_ar": "أذكار الصباح",
    "description_ar": "اقرأ أذكار الصباح كاملة من التطبيق",
    "reward": 100,
  },
  {
    "id": 12,
    "title": "Evening Adhkar",
    "description": "Read the Evening Adhkar fully",
    "icon": "sunset",
    "target": 1,
    "title_ar": "أذكار المساء",
    "description_ar": "اقرأ أذكار المساء كاملة من التطبيق",
    "reward": 100,
  },
  {
    "id": 13,
    "title": "Sleeping Adhkar",
    "description": "Read Adhkar before sleeping",
    "icon": "moon",
    "target": 1,
    "title_ar": "أذكار النوم",
    "description_ar": "اقرأ أذكار النوم قبل أن تنام",
    "reward": 50,
  },
  {
    "id": 14,
    "title": "100 Istighfar",
    "description": "Say 'Astaghfirullah' 100 times",
    "icon": "beads",
    "target": 100,
    "title_ar": "استغفر 100 مرة",
    "description_ar": "استخدم السبحة للاستغفار 100 مرة",
    "reward": 50,
  },
  {
    "id": 15,
    "title": "100 Salawat",
    "description": "Send blessings on the Prophet 100 times",
    "icon": "dove",
    "target": 100,
    "title_ar": "الصلاة على النبي",
    "description_ar": "صلّ على النبي 100 مرة",
    "reward": 100,
  },
  {
    "id": 16,
    "title": "100 Tasbih",
    "description": "Say 'SubhanAllah' 100 times",
    "icon": "sparkles",
    "target": 100,
    "title_ar": "سبحان الله 100 مرة",
    "description_ar": "سبح الله 100 مرة",
    "reward": 50,
  },
  {
    "id": 17,
    "title": "100 Tahlil",
    "description": "Say 'La ilaha illa Allah' 100 times",
    "icon": "kaaba",
    "target": 100,
    "title_ar": "التهليل 100 مرة",
    "description_ar": "قل لا إله إلا الله 100 مرة",
    "reward": 60,
  },
  {
    "id": 18,
    "title": "Say Alhamdulillah",
    "description": "Say 'Alhamdulillah' 100 times",
    "icon": "heart_green",
    "target": 100,
    "title_ar": "الحمد لله 100 مرة",
    "description_ar": "احمد الله 100 مرة",
    "reward": 50,
  },

  // --- قسم التعلم والمعرفة (Knowledge & Tafsir) ---
  {
    "id": 19,
    "title": "Read Tafsir",
    "description": "Read the Tafsir of any Ayah",
    "icon": "books",
    "target": 1,
    "title_ar": "اقرأ تفسير آية",
    "description_ar": "افتح المصحف واقرأ تفسير أي آية",
    "reward": 60,
  },
  {
    "id": 20,
    "title": "Learn a Hadith",
    "description": "Read a new Hadith from the collection",
    "icon": "graduation",
    "target": 1,
    "title_ar": "تعلم حديثاً",
    "description_ar": "اقرأ حديثاً نبوياً جديداً من التطبيق",
    "reward": 80,
  },
  {
    "id": 21,
    "title": "Memorize 1 Ayah",
    "description": "Memorize a new verse today",
    "icon": "brain",
    "target": 1,
    "title_ar": "احفظ آية جديدة",
    "description_ar": "احفظ آية واحدة جديدة اليوم",
    "reward": 150,
  },
  {
    "id": 22,
    "title": "Review Memorization",
    "description": "Review what you memorized before",
    "icon": "refresh",
    "target": 1,
    "title_ar": "راجع حفظك",
    "description_ar": "راجع الآيات التي حفظتها سابقاً",
    "reward": 100,
  },
  {
    "id": 23,
    "title": "Learn Allah's Name",
    "description": "Read meaning of one name of Allah",
    "icon": "lightbulb",
    "target": 1,
    "title_ar": "اسم من أسماء الله",
    "description_ar": "اقرأ معنى اسم من أسماء الله الحسنى",
    "reward": 40,
  },

  // --- قسم الصلاة (Prayer Tracking) ---
  {
    "id": 24,
    "title": "Pray Fajr on Time",
    "description": "Offer Fajr prayer on time",
    "icon": "sunrise",
    "target": 1,
    "title_ar": "صلاة الفجر في وقتها",
    "description_ar": "أدِّ صلاة الفجر في وقتها",
    "reward": 200,
  },
  {
    "id": 25,
    "title": "Pray All 5 Prayers",
    "description": "Complete all 5 obligatory prayers",
    "icon": "prayer",
    "target": 5,
    "title_ar": "الصلوات الخمس",
    "description_ar": "حافظ على الصلوات الخمس اليوم",
    "reward": 300,
  },
  {
    "id": 26,
    "title": "Pray Duha",
    "description": "Pray the Duha prayer",
    "icon": "sun",
    "target": 1,
    "title_ar": "صلاة الضحى",
    "description_ar": "صلِّ صلاة الضحى (ركعتين على الأقل)",
    "reward": 100,
  },
  {
    "id": 27,
    "title": "Pray Witr",
    "description": "Pray Witr before sleeping",
    "icon": "night",
    "target": 1,
    "title_ar": "صلاة الوتر",
    "description_ar": "صلِّ الوتر قبل النوم",
    "reward": 100,
  },
  {
    "id": 28,
    "title": "Night Prayer (Qiyam)",
    "description": "Pray 2 Raka'at at night",
    "icon": "galaxy",
    "target": 1,
    "title_ar": "قيام الليل",
    "description_ar": "صلِّ ركعتين قيام في جوف الليل",
    "reward": 250,
  },
  {
    "id": 29,
    "title": "Sunnah Prayers",
    "description": "Pray 12 Raka'at Sunnah",
    "icon": "person_praying",
    "target": 12,
    "title_ar": "السنن الرواتب",
    "description_ar": "حافظ على 12 ركعة من السنن الرواتب",
    "reward": 200,
  },

  // --- قسم الأعمال الصالحة (Good Deeds) ---
  {
    "id": 30,
    "title": "Give Sadaqah",
    "description": "Give charity today",
    "icon": "charity",
    "target": 1,
    "title_ar": "تصدق اليوم",
    "description_ar": "تصدق بأي مبلغ لوجه الله",
    "reward": 300,
  },
  {
    "id": 31,
    "title": "Make Dua",
    "description": "Make sincere Dua after prayer",
    "icon": "hands",
    "target": 1,
    "title_ar": "ادعُ الله",
    "description_ar": "ادعُ الله بإخلاص بعد الصلاة",
    "reward": 80,
  },
  {
    "id": 32,
    "title": "Learn from Seerah",
    "description": "Read about Prophet's life",
    "icon": "teacher",
    "target": 1,
    "title_ar": "تعلم من السيرة",
    "description_ar": "اقرأ موقفاً من سيرة النبي ﷺ",
    "reward": 100,
  },
];

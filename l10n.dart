// Core UI strings. NOTE: have native speakers review every locale before release.
// Add the remaining 13 languages by adding a map here (or migrate to ARB files via flutter gen-l10n).
const rtlLangs = {'ar', 'ur', 'fa'};
const langNames = {
  'en': 'English', 'hi': 'हिन्दी', 'ur': 'اردو', 'ar': 'العربية',
  // TODO: bn, id, ms, tr, fa, fr, es, pt, de, ru, zh, ja, sw
};
const _s = <String, Map<String, String>>{
  'en': {
    'app': 'Salah Connect', 'prayerMode': 'Prayer Mode',
    'prayerModeOn': 'Prayer Mode is ON. Calls and alerts are silenced.',
    'next': 'Next prayer', 'settings': 'Settings', 'language': 'Language',
    'method': 'Calculation method', 'asr': 'Asr calculation', 'clock24': '24-hour clock',
    'city': 'City', 'detect': 'Detect my location', 'chime': 'Chime before prayer',
    'Fajr': 'Fajr', 'Dhuhr': 'Dhuhr', 'Asr': 'Asr', 'Maghrib': 'Maghrib', 'Isha': 'Isha',
  },
  'hi': {
    'app': 'सलाह कनेक्ट', 'prayerMode': 'नमाज़ मोड',
    'prayerModeOn': 'नमाज़ मोड चालू है। कॉल और अलर्ट शांत हैं।',
    'next': 'अगली नमाज़', 'settings': 'सेटिंग्स', 'language': 'भाषा',
    'method': 'गणना विधि', 'asr': 'अस्र गणना', 'clock24': '24 घंटे की घड़ी',
    'city': 'शहर', 'detect': 'मेरा स्थान पहचानें', 'chime': 'नमाज़ से पहले चाइम',
    'Fajr': 'फ़ज्र', 'Dhuhr': 'ज़ुहर', 'Asr': 'अस्र', 'Maghrib': 'मग़रिब', 'Isha': 'इशा',
  },
  'ur': {
    'app': 'صلاۃ کنیکٹ', 'prayerMode': 'نماز موڈ',
    'prayerModeOn': 'نماز موڈ آن ہے۔ کالز اور الرٹس خاموش ہیں۔',
    'next': 'اگلی نماز', 'settings': 'ترتیبات', 'language': 'زبان',
    'method': 'حساب کا طریقہ', 'asr': 'عصر کا حساب', 'clock24': '24 گھنٹے کی گھڑی',
    'city': 'شہر', 'detect': 'میرا مقام معلوم کریں', 'chime': 'نماز سے پہلے گھنٹی',
    'Fajr': 'فجر', 'Dhuhr': 'ظہر', 'Asr': 'عصر', 'Maghrib': 'مغرب', 'Isha': 'عشاء',
  },
  'ar': {
    'app': 'صلاة كونكت', 'prayerMode': 'وضع الصلاة',
    'prayerModeOn': 'وضع الصلاة مفعّل. المكالمات والتنبيهات صامتة.',
    'next': 'الصلاة القادمة', 'settings': 'الإعدادات', 'language': 'اللغة',
    'method': 'طريقة الحساب', 'asr': 'حساب العصر', 'clock24': 'نظام 24 ساعة',
    'city': 'المدينة', 'detect': 'تحديد موقعي', 'chime': 'نغمة قبل الصلاة',
    'Fajr': 'الفجر', 'Dhuhr': 'الظهر', 'Asr': 'العصر', 'Maghrib': 'المغرب', 'Isha': 'العشاء',
  },
};
String tr(String lang, String key) => _s[lang]?[key] ?? _s['en']![key] ?? key;

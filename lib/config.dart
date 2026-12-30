class AppConfig {
  // ضع هنا بيانات مشروع Supabase الخاص بك (Settings > API)
  static const supabaseUrl = 'https://YOUR-PROJECT.supabase.co';
  static const supabaseAnonKey = 'YOUR-ANON-KEY';

  static const appName = 'سقياك لدارك';
  static const currency = 'ريال';

  // مفتاح الدولة لأرقام واتساب (967 = اليمن)
  static const countryCode = '967';

  // عدد اللترات في وحدة العداد: 1 إذا كان العداد باللتر، 1000 إذا كان بالمتر المكعب
  static const num litersPerUnit = 1;
}

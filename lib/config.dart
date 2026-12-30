class AppConfig {
  // ضع هنا بيانات مشروع Supabase الخاص بك (Settings > API)
  static const supabaseUrl = 'https://tvyfkawmbwlwxpfsnmmm.supabase.co';
  static const supabaseAnonKey = 'sb_publishable_jSK9g240ggWuQOEZ_powpw_Jc3Py7Ey';

  static const appName = 'سقياك لدارك';
  static const currency = 'ريال';

  // مفتاح الدولة لأرقام واتساب (967 = اليمن)
  static const countryCode = '967';

  // عدد اللترات في وحدة العداد: 1 إذا كان العداد باللتر، 1000 إذا كان بالمتر المكعب
  static const num litersPerUnit = 1;
}
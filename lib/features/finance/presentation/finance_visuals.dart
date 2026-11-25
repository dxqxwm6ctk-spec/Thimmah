import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/financial_calendar.dart';

/// هوية بصرية لحدث مالي: أيقونة + لون (أمامي وخلفية).
class FinanceVisual {
  const FinanceVisual(this.icon, this.color, this.background);
  final IconData icon;
  final Color color;
  final Color background;
}

/// أيقونة حسب كلمات بالعنوان/التصنيف (عربي وإنجليزي). كلها `Icons.*` ثابتة
/// متعمّد — `IconData(codePoint)` ديناميكية بتكسر tree-shaking الأيقونات
/// بالـrelease. الترتيب مهم: الأدق قبل الأعم.
const _keywordIcons = <(List<String>, IconData)>[
  (['كهرباء', 'electric', 'power'], Icons.bolt_rounded),
  (['مياه', 'مياة', 'ماء', 'water'], Icons.water_drop_outlined),
  (['غاز', 'gas'], Icons.local_fire_department_outlined),
  (['انترنت', 'إنترنت', 'internet', 'wifi', 'فايبر', 'fiber'], Icons.wifi_rounded),
  (['جوال', 'هاتف', 'موبايل', 'phone', 'mobile', 'زين', 'اورنج', 'أمنية', 'stc'], Icons.smartphone_rounded),
  (['نتفلكس', 'netflix', 'شاهد', 'shahid', 'osn', 'disney', 'youtube', 'يوتيوب'], Icons.live_tv_rounded),
  (['spotify', 'سبوتيفاي', 'انغامي', 'anghami', 'music', 'موسيقى'], Icons.music_note_rounded),
  (['icloud', 'google one', 'cloud', 'سحاب'], Icons.cloud_outlined),
  (['بنزين', 'وقود', 'محروقات', 'fuel', 'petrol', 'shell', 'total', 'jopetrol', 'manaseer', 'المناصير'], Icons.local_gas_station_outlined),
  (['تاكسي', 'كريم', 'اوبر', 'أوبر', 'uber', 'careem', 'taxi', 'مواصلات', 'transport', 'باص'], Icons.local_taxi_outlined),
  (['سيارة', 'صيانة', 'car', 'garage', 'ميكانيك'], Icons.directions_car_outlined),
  (['طيران', 'سفر', 'فندق', 'flight', 'travel', 'hotel', 'airline'], Icons.flight_takeoff_rounded),
  (['قهوة', 'كافيه', 'coffee', 'cafe', 'starbucks', 'ستاربكس'], Icons.local_cafe_outlined),
  (['مطعم', 'أكل', 'اكل', 'طعام', 'غداء', 'عشاء', 'فطور', 'food', 'restaurant', 'talabat', 'طلبات', 'mcdonald', 'kfc', 'شاورما', 'بيتزا', 'pizza'], Icons.restaurant_rounded),
  (['سوبرماركت', 'بقالة', 'مول', 'كارفور', 'carrefour', 'supermarket', 'grocery', 'سامح', 'سيفوي', 'safeway', 'lulu', 'لولو'], Icons.local_grocery_store_outlined),
  (['ملابس', 'أزياء', 'clothes', 'fashion', 'zara', 'h&m', 'shein', 'شي ان'], Icons.checkroom_rounded),
  (['صيدلية', 'دواء', 'مستشفى', 'طبيب', 'عيادة', 'pharmacy', 'hospital', 'doctor', 'clinic', 'صحة', 'health'], Icons.local_hospital_outlined),
  (['جيم', 'نادي', 'gym', 'fitness', 'رياضة'], Icons.fitness_center_rounded),
  (['مدرسة', 'جامعة', 'رسوم', 'كورس', 'school', 'university', 'tuition', 'course', 'تعليم', 'education', 'كتب', 'book'], Icons.school_outlined),
  (['إيجار', 'ايجار', 'سكن', 'rent', 'housing'], Icons.home_work_outlined),
  (['تأمين', 'insurance'], Icons.health_and_safety_outlined),
  (['هدية', 'gift', 'عيدية'], Icons.card_giftcard_rounded),
  (['راتب', 'salary', 'payroll'], Icons.payments_outlined),
  (['تحويل', 'حوالة', 'transfer'], Icons.swap_horiz_rounded),
  (['جمعية', 'circle'], Icons.diversity_3_rounded),
  (['امازون', 'أمازون', 'amazon', 'noon', 'نون', 'aliexpress', 'تسوق', 'shopping', 'مشتريات'], Icons.shopping_bag_outlined),
  (['فاتورة', 'bill'], Icons.receipt_long_outlined),
];

IconData _keywordIcon(String text) {
  final lower = text.toLowerCase();
  for (final (keywords, icon) in _keywordIcons) {
    if (keywords.any(lower.contains)) return icon;
  }
  return Icons.circle_outlined;
}

FinanceVisual financeVisualFor(FinancialEvent event, Brightness brightness) {
  final guess = _keywordIcon('${event.title} ${event.categoryName ?? ''} ${event.subtitle}');
  final hasGuess = guess != Icons.circle_outlined;
  return switch (event.kind) {
    FinancialEventKind.bill => FinanceVisual(hasGuess ? guess : Icons.receipt_long_outlined, AppTheme.brassOn(brightness), AppTheme.proBgOn(brightness)),
    FinancialEventKind.subscription => FinanceVisual(hasGuess ? guess : Icons.autorenew_rounded, AppTheme.neutralOn(brightness), AppTheme.neutralBgOn(brightness)),
    FinancialEventKind.debtDue => FinanceVisual(Icons.handshake_outlined, AppTheme.positiveOn(brightness), AppTheme.positiveBgOn(brightness)),
    FinancialEventKind.expense => FinanceVisual(hasGuess ? guess : Icons.shopping_bag_outlined, AppTheme.negativeOn(brightness), AppTheme.negativeBgOn(brightness)),
    FinancialEventKind.income => FinanceVisual(hasGuess ? guess : Icons.south_west_rounded, AppTheme.positiveOn(brightness), AppTheme.positiveBgOn(brightness)),
    FinancialEventKind.savingsCircle => FinanceVisual(Icons.diversity_3_rounded, AppTheme.brassOn(brightness), AppTheme.proBgOn(brightness)),
  };
}

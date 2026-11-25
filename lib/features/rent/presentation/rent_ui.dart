import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat, Intl;

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart' show DashedRoundedBorder;
import '../domain/rent_models.dart';

/// عناصر واجهة مشتركة بين شاشات الإيجارات — نفس لغة التصميم (بطاقات
/// ورقية بحدّ دافئ، بطل حبري داكن، أقراص حبّية، ملاحظة رمادية بأيقونة).
/// **لم يُضف أي لون جديد**: مدفوع أخضر، مستحق قريباً نحاسي، متأخر أحمر،
/// قادم رمادي — كلها من `AppTheme`.

/// الإيجارات تتبع لغة الواجهة الحالية عبر `Intl.defaultLocale` — نفس
/// أسلوب `formatMoney`/`formatDate` (app_page.dart): الدوال العامة هون
/// ما عندها `BuildContext`، والودجتس اللي بتستدعيها أصلاً بتعتمد على
/// `AppLocalizations.of(context)` فبتنبني من جديد مع أي تغيير لغة.
bool get _rentArabic => (Intl.defaultLocale ?? 'ar').startsWith('ar');
AppLocalizations get rentL10n => lookupAppLocalizations(Locale(_rentArabic ? 'ar' : 'en'));
String get rentCurrency => _rentArabic ? 'د.أ' : 'JOD';

/// أسماء الأشهر بالعربي بالتسمية المشرقية (متل `formatDate`)، و`DateFormat`
/// للإنجليزي.
const _arMonths = ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول'];
const _arMonthsShort = ['ك2', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'ت1', 'ت2', 'ك1'];
const _arMonthsChart = ['ك2', 'شبا', 'آذا', 'نيس', 'أيا', 'حزي', 'تمو', 'آب', 'أيل', 'ت1', 'ت2', 'ك1'];

String rentMonthName(DateTime date) => _rentArabic ? _arMonths[date.month - 1] : DateFormat('MMMM', 'en').format(date);
String rentMonthShort(DateTime date) => _rentArabic ? _arMonthsShort[date.month - 1] : DateFormat('MMM', 'en').format(date);
String rentChartMonth(int month) => _rentArabic ? _arMonthsChart[month - 1] : DateFormat('MMM', 'en').format(DateTime(2000, month));
String rentShortDate(DateTime date) => _rentArabic ? '${date.day} ${_arMonthsShort[date.month - 1]}' : DateFormat('d MMM', 'en').format(date);
String rentDayMonth(DateTime date) => _rentArabic ? '${date.day} ${_arMonths[date.month - 1]}' : DateFormat('d MMMM', 'en').format(date);
String rentMonthYear(DateTime date) => _rentArabic ? '${_arMonths[date.month - 1]} ${date.year}' : DateFormat('MMMM y', 'en').format(date);
String rentAmount(double value) {
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '${value < 0 ? '−' : ''}$whole.${parts[1]}';
}

/// "بعد 6 أيام" / "غداً" / "بعد يومين" — صيغ الجمع العربية عبر ICU plural.
String rentDaysUntil(int days) => rentL10n.rentInDays(days < 0 ? 0 : days);
String rentDaysLate(int days) => rentL10n.rentDaysLate(days < 1 ? 1 : days);
String rentMonthsLabel(int months) => rentL10n.rentMonthsCount(months);
String rentPaymentsLabel(int count) => rentL10n.rentPaymentsCount(count);

/// سهم "ادخل" بصف قائمة — يسار بالعربي، يمين بالإنجليزي.
IconData rentChevron(BuildContext context) => Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded;

int daysFromToday(DateTime date, DateTime now) => DateTime(date.year, date.month, date.day).difference(DateTime(now.year, now.month, now.day)).inDays;

IconData propertyIcon(PropertyType type) => switch (type) {
  PropertyType.apartment => Icons.apartment_rounded,
  PropertyType.house => Icons.house_rounded,
  PropertyType.office => Icons.business_center_rounded,
  PropertyType.shop => Icons.storefront_rounded,
  PropertyType.other => Icons.home_work_rounded,
};

String propertyTypeLabel(PropertyType type) => switch (type) {
  PropertyType.apartment => rentL10n.rentPropertyApartment,
  PropertyType.house => rentL10n.rentPropertyHouse,
  PropertyType.office => rentL10n.rentPropertyOffice,
  PropertyType.shop => rentL10n.rentPropertyShop,
  PropertyType.other => rentL10n.rentPropertyOther,
};

String paymentMethodLabel(RentPaymentMethod method) => switch (method) {
  RentPaymentMethod.cash => rentL10n.rentMethodCash,
  RentPaymentMethod.bankTransfer => rentL10n.rentMethodBankTransfer,
  RentPaymentMethod.cliq => 'CliQ',
  RentPaymentMethod.cheque => rentL10n.rentMethodCheque,
};

/// لون الحالة وخلفيتها — نفس الأزواج المعتمدة بالتصميم.
Color rentStatusColor(RentPaymentStatus status, Brightness b) => switch (status) {
  RentPaymentStatus.paid => AppTheme.positiveOn(b),
  RentPaymentStatus.late => AppTheme.negativeOn(b),
  RentPaymentStatus.dueSoon || RentPaymentStatus.awaitingConfirmation => b == Brightness.dark ? AppTheme.darkBrass : AppTheme.brassLink,
  RentPaymentStatus.upcoming => AppTheme.textMutedOn(b),
};

Color rentStatusBg(RentPaymentStatus status, Brightness b) => switch (status) {
  RentPaymentStatus.paid => AppTheme.positiveBgOn(b),
  RentPaymentStatus.late => AppTheme.negativeBgOn(b),
  RentPaymentStatus.dueSoon || RentPaymentStatus.awaitingConfirmation => AppTheme.proBgOn(b),
  RentPaymentStatus.upcoming => b == Brightness.dark ? AppTheme.darkCardBorder : AppTheme.dividerLight,
};

/// أربع حالات، أربعة أشكال — اللون ما يكون الإشارة الوحيدة أبداً.
IconData rentStatusIcon(RentPaymentStatus status) => switch (status) {
  RentPaymentStatus.paid => Icons.check_rounded,
  RentPaymentStatus.late => Icons.warning_amber_rounded,
  RentPaymentStatus.dueSoon => Icons.schedule_rounded,
  RentPaymentStatus.awaitingConfirmation => Icons.hourglass_top_rounded,
  RentPaymentStatus.upcoming => Icons.radio_button_unchecked_rounded,
};

String rentStatusShort(RentPayment payment, DateTime now) {
  final status = payment.statusAt(now);
  return switch (status) {
    RentPaymentStatus.paid => rentL10n.rentStatusPaidShort,
    RentPaymentStatus.awaitingConfirmation => rentL10n.rentStatusAwaiting,
    RentPaymentStatus.late => rentDaysLate(-daysFromToday(payment.dueDate, now)),
    RentPaymentStatus.dueSoon => rentDaysUntil(daysFromToday(payment.dueDate, now)),
    RentPaymentStatus.upcoming => rentL10n.rentStatusUpcoming,
  };
}

/// سطر الحالة تحت اسم الشهر بجدول الدفعات (T6).
String rentStatusLine(RentPayment payment, DateTime now) {
  final status = payment.statusAt(now);
  return switch (status) {
    RentPaymentStatus.paid => rentL10n.rentLinePaid('${rentShortDate(payment.paidAt!)}${payment.method == null ? '' : ' · ${paymentMethodLabel(payment.method!)}'}'),
    RentPaymentStatus.awaitingConfirmation => rentL10n.rentLineAwaitingLandlord(rentShortDate(payment.paidAt!)),
    RentPaymentStatus.late => '${rentDaysLate(-daysFromToday(payment.dueDate, now))} · ${rentShortDate(payment.dueDate)}',
    RentPaymentStatus.dueSoon => rentL10n.rentLineDueSoon(rentShortDate(payment.dueDate)),
    RentPaymentStatus.upcoming => rentL10n.rentLineUpcoming(rentShortDate(payment.dueDate)),
  };
}

Color rentMutedText(Brightness b) => AppTheme.textMutedOn(b);
Color rentSecondaryText(Brightness b) => b == Brightness.dark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;
Color rentBrass(Brightness b) => b == Brightness.dark ? AppTheme.darkBrass : AppTheme.brassLink;
Color rentSoftFill(Brightness b) => b == Brightness.dark ? AppTheme.darkCardBorder : AppTheme.dividerLight;
Color rentPillBorder(Brightness b) => b == Brightness.dark ? AppTheme.darkCardBorder : AppTheme.borderPill;

TextStyle rentFigure(double size, {Color? color, FontWeight weight = FontWeight.w600}) => AppTheme.figureStyle.copyWith(fontSize: size, fontWeight: weight, color: color, letterSpacing: -size * 0.03, height: 1.1);

/// بطاقة ورقية بحدّ دافئ.
class RentCard extends StatelessWidget {
  const RentCard({super.key, required this.child, this.padding = const EdgeInsets.all(15), this.borderColor, this.radius = AppTheme.radiusCard, this.onTap, this.color});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Material(
      color: color ?? AppTheme.cardBgOn(b),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: BorderSide(color: borderColor ?? AppTheme.cardBorderOn(b))),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// بطاقة "دورك" النحاسية المتقطّعة — نفس لغة الدعوات/الطلبات المعلّقة.
class RentYourTurnCard extends StatelessWidget {
  const RentYourTurnCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return DashedRoundedBorder(
      color: AppTheme.dashedPillBorder,
      radius: AppTheme.radiusCardLarge,
      strokeWidth: 1.5,
      child: Material(
        color: AppTheme.proBgOn(b),
        borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// البطل الحبري الداكن (ينعكس ورقياً بالوضع الداكن).
class RentHero extends StatelessWidget {
  const RentHero({super.key, required this.children, this.padding = const EdgeInsets.fromLTRB(22, 20, 22, 20), this.radius = 22});
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(b), borderRadius: BorderRadius.circular(radius)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class RentHeroLabel extends StatelessWidget {
  const RentHeroLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMuted));
  }
}

class RentHeroAmount extends StatelessWidget {
  const RentHeroAmount(this.amount, {super.key, this.suffix, this.size = 40, this.color, this.trailing});
  final String amount;

  /// `null` = رمز العملة بلغة الواجهة.
  final String? suffix;
  final double size;
  final Color? color;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    // المبالغ الكبيرة (عشرات الآلاف) تصغر لتناسب العرض بدل ما تتجاوزه.
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text(amount, style: rentFigure(size, color: color ?? AppTheme.heroOnSurfaceOn(b))),
            const SizedBox(width: 7),
            Text(suffix ?? rentCurrency, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMuted)),
          ]),
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 8), trailing!],
    ]);
  }
}

class RentHeroDivider extends StatelessWidget {
  const RentHeroDivider({super.key});
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(height: 1, margin: const EdgeInsets.fromLTRB(0, 8, 0, 6), color: b == Brightness.dark ? AppTheme.borderPill : AppTheme.darkCardHairline);
  }
}

class RentHeroRow extends StatelessWidget {
  const RentHeroRow(this.label, this.value, {super.key});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Expanded(child: Text(label, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(b)))),
        Text(value, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroOnSurfaceOn(b))),
      ]),
    );
  }
}

/// رقاقة "بعد 6 أيام" النحاسية فوق البطل.
class RentBrassChip extends StatelessWidget {
  const RentBrassChip(this.text, {super.key, this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color ?? AppTheme.dashedPillBorder, borderRadius: BorderRadius.circular(99)),
    child: Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.ink)),
  );
}

class RentIconTile extends StatelessWidget {
  const RentIconTile({super.key, required this.icon, required this.color, required this.background, this.size = 44, this.radius = 12, this.iconSize = 21});
  final IconData icon;
  final Color color;
  final Color background;
  final double size;
  final double radius;
  final double iconSize;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(radius)),
    child: Icon(icon, color: color, size: iconSize),
  );
}

class RentSectionHeader extends StatelessWidget {
  const RentSectionHeader(this.title, {super.key, this.trailing});
  final String title;
  final String? trailing;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(children: [
        Expanded(child: Text(title, style: AppTheme.sectionStyle.copyWith(fontSize: 15))),
        if (trailing != null) Text(trailing!, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
      ]),
    );
  }
}

class RentFieldLabel extends StatelessWidget {
  const RentFieldLabel(this.text, {super.key, this.optional = false});
  final String text;
  final bool optional;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(TextSpan(children: [
        TextSpan(text: text),
        if (optional) TextSpan(text: ' · ${AppLocalizations.of(context).rentOptional}', style: TextStyle(fontWeight: FontWeight.w400, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive)),
      ]), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
    );
  }
}

/// ملاحظة رمادية بأيقونة — تشرح أثر الإجراء قبل تنفيذه.
class RentInfoNote extends StatelessWidget {
  const RentInfoNote({super.key, required this.icon, required this.child});
  final IconData icon;
  final Widget child;
  factory RentInfoNote.text(IconData icon, String text) => RentInfoNote(icon: icon, child: _NoteText(text));
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: rentSoftFill(b), borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 18, color: rentSecondaryText(b))),
        const SizedBox(width: 11),
        Expanded(child: child),
      ]),
    );
  }
}

class _NoteText extends StatelessWidget {
  const _NoteText(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 12, height: 1.7, fontWeight: FontWeight.w400, color: rentSecondaryText(Theme.of(context).brightness)));
}

/// أقراص اختيار واحد (نوع العقار، طريقة الدفع...).
class RentChoicePills<T> extends StatelessWidget {
  const RentChoicePills({super.key, required this.values, required this.selected, required this.label, required this.onSelected});
  final List<T> values;
  final T? selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Wrap(spacing: 6, runSpacing: 6, children: [
      for (final value in values)
        _Pill(
          text: label(value),
          selected: value == selected,
          onTap: () => onSelected(value),
          brightness: b,
        ),
    ]);
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.selected, required this.onTap, required this.brightness});
  final String text;
  final bool selected;
  final VoidCallback onTap;
  final Brightness brightness;
  @override
  Widget build(BuildContext context) {
    final ink = brightness == Brightness.dark ? AppTheme.darkTextPrimary : AppTheme.inkText;
    return Material(
      color: selected ? ink : Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: selected ? ink : rentPillBorder(brightness))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(text, style: AppTheme.labelStyle.copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? (brightness == Brightness.dark ? AppTheme.ink : AppTheme.paper) : rentSecondaryText(brightness))),
        ),
      ),
    );
  }
}

/// مفتاح ثنائي بخلفية رمادية (ثابتة/متغيّرة، عادي/عاجل).
class RentSegmented<T> extends StatelessWidget {
  const RentSegmented({super.key, required this.values, required this.selected, required this.builder, required this.onSelected});
  final List<T> values;
  final T selected;
  final Widget Function(T value, bool selected) builder;
  final ValueChanged<T> onSelected;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: b == Brightness.dark ? AppTheme.darkCardBorder : const Color(0xFFE4E0D5), borderRadius: BorderRadius.circular(13)),
      child: Row(children: [
        for (final value in values)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value == selected ? AppTheme.cardBgOn(b) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: value == selected ? const [BoxShadow(color: Color(0x1A281F14), blurRadius: 2, offset: Offset(0, 1))] : null,
                ),
                child: builder(value, value == selected),
              ),
            ),
          ),
      ]),
    );
  }
}

class RentSwitchRow extends StatelessWidget {
  const RentSwitchRow({super.key, required this.title, required this.value, this.onChanged, this.icon, this.subtitle, this.trailing, this.divider = true, this.iconColor});
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final bool divider;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: rentSoftFill(b))) : null),
      child: Row(children: [
        if (icon != null) ...[Icon(icon, size: 20, color: iconColor ?? rentSecondaryText(b)), const SizedBox(width: 12)],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppTheme.bodyStyle.copyWith(fontSize: 14)),
            if (subtitle != null) Text(subtitle!, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: rentMutedText(b))),
          ]),
        ),
        trailing ?? Switch(value: value, onChanged: onChanged, activeTrackColor: AppTheme.positiveOn(b), inactiveTrackColor: b == Brightness.dark ? AppTheme.darkCardBorder : AppTheme.toggleOffTrack),
      ]),
    );
  }
}

/// زر أساسي بعرض كامل (54px) — الحبر الداكن.
class RentPrimaryButton extends StatelessWidget {
  const RentPrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.busy = false, this.height = 54});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ]),
    ),
  );
}

class RentOutlineButton extends StatelessWidget {
  const RentOutlineButton({super.key, required this.label, required this.onPressed, this.icon, this.strong = false, this.height = 48});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool strong;
  final double height;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final ink = AppTheme.textPrimaryOn(b);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: strong ? ink : rentSecondaryText(b),
          backgroundColor: strong ? null : AppTheme.cardBgOn(b),
          side: BorderSide(color: strong ? ink : rentPillBorder(b)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 7)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      ),
    );
  }
}

/// ترويسة ورقة سفلية: عنوان + سطر فرعي + إغلاق.
class RentSheetHeader extends StatelessWidget {
  const RentSheetHeader({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppTheme.sectionStyle.copyWith(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
          if (subtitle != null) ...[const SizedBox(height: 3), Text(subtitle!, style: AppTheme.labelStyle.copyWith(color: rentMutedText(b)))],
        ]),
      ),
      IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: Icon(Icons.close_rounded, color: rentMutedText(b)), visualDensity: VisualDensity.compact),
    ]);
  }
}

/// غلاف ورقة سفلية قابلة للتمرير فوق لوحة المفاتيح.
Future<T?> showRentSheet<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (sheetContext) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
    child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 0, 22, 26), child: builder(sheetContext)),
  ),
);

/// حقل مبلغ كبير (T5، T7، V4) — الرقم بحجم 30 ولون اتجاه المال.
class RentAmountField extends StatelessWidget {
  const RentAmountField({super.key, required this.controller, this.color, this.autofocus = false});
  final TextEditingController controller;
  final Color? color;
  final bool autofocus;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: rentFigure(30, color: color ?? AppTheme.textPrimaryOn(b)),
      decoration: InputDecoration(
        hintText: '0.00',
        suffixText: rentCurrency,
        suffixStyle: AppTheme.bodyStyle.copyWith(color: rentMutedText(b)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.textPrimaryOn(b), width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.textPrimaryOn(b), width: 1.5)),
      ),
    );
  }
}

/// زر اختيار (تاريخ، يوم...) بشكل حقل.
class RentPickerField extends StatelessWidget {
  const RentPickerField({super.key, required this.text, required this.onTap, this.leading, this.trailing = Icons.expand_more_rounded, this.placeholder = false});
  final String text;
  final VoidCallback onTap;
  final IconData? leading;
  final IconData? trailing;
  final bool placeholder;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Material(
      color: AppTheme.cardBgOn(b),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: rentPillBorder(b))),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Row(children: [
              if (leading != null) ...[Icon(leading, size: 18, color: rentBrass(b)), const SizedBox(width: 8)],
              Expanded(child: Text(text, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: placeholder ? rentMutedText(b) : null))),
              if (trailing != null) Icon(trailing, size: 18, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
            ]),
          ),
        ),
      ),
    );
  }
}

/// زرّ إضافة متقطّع (صورة العقار، إرفاق العقد).
class RentDashedAttach extends StatelessWidget {
  const RentDashedAttach({super.key, required this.icon, required this.label, required this.onTap, this.hint, this.done = false});
  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback onTap;
  final bool done;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return DashedRoundedBorder(
      color: b == Brightness.dark ? AppTheme.darkCardBorder : const Color(0xFFCFC7B8),
      radius: 14,
      strokeWidth: 1,
      child: Material(
        color: AppTheme.cardBgOn(b),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              RentIconTile(icon: done ? Icons.check_rounded : icon, color: done ? AppTheme.positiveOn(b) : (b == Brightness.dark ? AppTheme.darkIconInactive : const Color(0xFF8A8175)), background: done ? AppTheme.positiveBgOn(b) : rentSoftFill(b), size: 42, radius: 11, iconSize: 20),
              const SizedBox(width: 13),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: label),
                  if (hint != null) TextSpan(text: ' · $hint', style: TextStyle(color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive)),
                ]), style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: rentSecondaryText(b)), overflow: TextOverflow.ellipsis),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// عدّاد +/− (أيام التذكير، T9).
class RentStepper extends StatelessWidget {
  const RentStepper({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 90});
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    Widget button(IconData icon, int next) => InkWell(
      onTap: next < min || next > max ? null : () => onChanged(next),
      child: SizedBox(width: 34, height: 34, child: Icon(icon, size: 17, color: rentSecondaryText(b))),
    );
    return Container(
      decoration: BoxDecoration(border: Border.all(color: rentPillBorder(b)), borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.antiAlias,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        button(Icons.remove_rounded, value - 1),
        SizedBox(width: 34, child: Text('$value', textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]))),
        button(Icons.add_rounded, value + 1),
      ]),
    );
  }
}

/// صورة مخطّطة بديلة (لما ما في صورة فعلية بعد تحميلها).
class RentStripedThumb extends StatelessWidget {
  const RentStripedThumb({super.key, this.size = 62, this.radius = 10});
  final double size;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), color: rentSoftFill(b)),
      child: Icon(Icons.image_outlined, size: size * .36, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
    );
  }
}

void showRentError(BuildContext context, Object error) {
  final message = error is FormatException ? error.message : AppLocalizations.of(context).rentGenericError;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<DateTime?> pickRentDate(BuildContext context, DateTime initial, {DateTime? first, DateTime? last}) => showDatePicker(
  context: context,
  initialDate: initial,
  firstDate: first ?? DateTime(2000),
  lastDate: last ?? DateTime(2100),
);

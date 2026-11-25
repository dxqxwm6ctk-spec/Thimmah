import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat, Intl;

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart' show DashedRoundedBorder;
import '../domain/space_models.dart';

/// عناصر واجهة مشتركة بين شاشات المساحات المشتركة — نفس لغة رنت_ui.dart
/// تماماً (بطاقات ورقية، بطل حبري، أقراص حبّية، ملاحظة رمادية بأيقونة).

bool get _spacesArabic => (Intl.defaultLocale ?? 'ar').startsWith('ar');
AppLocalizations get spaceL10n => lookupAppLocalizations(Locale(_spacesArabic ? 'ar' : 'en'));
String get spaceCurrency => _spacesArabic ? 'د.أ' : 'JOD';

const _arMonthsShort = ['ك2', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'ت1', 'ت2', 'ك1'];
const _arMonths = ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول'];

String spaceShortDate(DateTime date) => _spacesArabic ? '${date.day} ${_arMonthsShort[date.month - 1]}' : DateFormat('d MMM', 'en').format(date);
String spaceDayMonth(DateTime date) => _spacesArabic ? '${date.day} ${_arMonths[date.month - 1]}' : DateFormat('d MMMM', 'en').format(date);

String spaceAmount(double value) {
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '${value < 0 ? '−' : ''}$whole.${parts[1]}';
}

IconData spaceChevron(BuildContext context) => Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded;
IconData spaceBackArrow(BuildContext context) => Directionality.of(context) == TextDirection.rtl ? Icons.arrow_forward_rounded : Icons.arrow_back_rounded;

String spaceKindLabel(SpaceKind kind) => switch (kind) {
  SpaceKind.trip => spaceL10n.spaceKindTrip,
  SpaceKind.flat => spaceL10n.spaceKindFlat,
  SpaceKind.family => spaceL10n.spaceKindFamily,
  SpaceKind.friends => spaceL10n.spaceKindFriends,
  SpaceKind.project => spaceL10n.spaceKindProject,
  SpaceKind.other => spaceL10n.spaceKindOther,
};

String spaceCategoryLabel(ExpenseCategory category) => switch (category) {
  ExpenseCategory.food => spaceL10n.spaceCategoryFood,
  ExpenseCategory.stay => spaceL10n.spaceCategoryStay,
  ExpenseCategory.transport => spaceL10n.spaceCategoryTransport,
  ExpenseCategory.activities => spaceL10n.spaceCategoryActivities,
  ExpenseCategory.groceries => spaceL10n.spaceCategoryGroceries,
  ExpenseCategory.utilities => spaceL10n.spaceCategoryUtilities,
  ExpenseCategory.other => spaceL10n.spaceCategoryOther,
};

Color spaceKindColor(SpaceKind kind, Brightness b) => switch (kind) {
  SpaceKind.trip => AppTheme.neutralOn(b),
  SpaceKind.flat => spaceBrass(b),
  SpaceKind.family => AppTheme.positiveOn(b),
  SpaceKind.friends => AppTheme.negativeOn(b),
  SpaceKind.project => spaceMutedText(b),
  SpaceKind.other => spaceMutedText(b),
};

Color spaceKindBg(SpaceKind kind, Brightness b) => switch (kind) {
  SpaceKind.trip => AppTheme.neutralBgOn(b),
  SpaceKind.flat => AppTheme.proBgOn(b),
  SpaceKind.family => AppTheme.positiveBgOn(b),
  SpaceKind.friends => AppTheme.negativeBgOn(b),
  SpaceKind.project => spaceSoftFill(b),
  SpaceKind.other => spaceSoftFill(b),
};

Color spaceMutedText(Brightness b) => AppTheme.textMutedOn(b);
Color spaceSecondaryText(Brightness b) => b == Brightness.dark ? AppTheme.darkTextSecondary : AppTheme.textSecondary;
Color spaceBrass(Brightness b) => b == Brightness.dark ? AppTheme.darkBrass : AppTheme.brassLink;
Color spaceSoftFill(Brightness b) => b == Brightness.dark ? AppTheme.darkCardBorder : AppTheme.dividerLight;
Color spacePillBorder(Brightness b) => b == Brightness.dark ? AppTheme.darkCardBorder : AppTheme.borderPill;

TextStyle spaceFigure(double size, {Color? color, FontWeight weight = FontWeight.w600}) => AppTheme.figureStyle.copyWith(fontSize: size, fontWeight: weight, color: color, letterSpacing: -size * 0.03, height: 1.1);

class SpaceCard extends StatelessWidget {
  const SpaceCard({super.key, required this.child, this.padding = const EdgeInsets.all(15), this.borderColor, this.radius = AppTheme.radiusCard, this.onTap, this.color});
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

class SpaceYourTurnCard extends StatelessWidget {
  const SpaceYourTurnCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap});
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

class SpaceHero extends StatelessWidget {
  const SpaceHero({super.key, required this.children, this.padding = const EdgeInsets.fromLTRB(22, 20, 22, 20), this.radius = 22});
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

class SpaceHeroLabel extends StatelessWidget {
  const SpaceHeroLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMuted));
  }
}

class SpaceHeroAmount extends StatelessWidget {
  const SpaceHeroAmount(this.amount, {super.key, this.suffix, this.size = 40, this.color, this.trailing});
  final String amount;
  final String? suffix;
  final double size;
  final Color? color;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
            Text(amount, style: spaceFigure(size, color: color ?? AppTheme.heroOnSurfaceOn(b))),
            const SizedBox(width: 7),
            Text(suffix ?? spaceCurrency, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMuted)),
          ]),
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 8), trailing!],
    ]);
  }
}

class SpaceHeroDivider extends StatelessWidget {
  const SpaceHeroDivider({super.key});
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(height: 1, margin: const EdgeInsets.fromLTRB(0, 8, 0, 6), color: b == Brightness.dark ? AppTheme.borderPill : AppTheme.darkCardHairline);
  }
}

class SpaceIconTile extends StatelessWidget {
  const SpaceIconTile({super.key, required this.icon, required this.color, required this.background, this.size = 44, this.radius = 12, this.iconSize = 21});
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

class SpaceFieldLabel extends StatelessWidget {
  const SpaceFieldLabel(this.text, {super.key, this.optional = false});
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
      ]), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
    );
  }
}

class SpaceInfoNote extends StatelessWidget {
  const SpaceInfoNote({super.key, required this.icon, required this.child});
  final IconData icon;
  final Widget child;
  factory SpaceInfoNote.text(IconData icon, String text) => SpaceInfoNote(icon: icon, child: _NoteText(text));
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: spaceSoftFill(b), borderRadius: BorderRadius.circular(12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 18, color: spaceSecondaryText(b))),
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
  Widget build(BuildContext context) => Text(text, style: AppTheme.labelStyle.copyWith(fontSize: 12, height: 1.7, fontWeight: FontWeight.w400, color: spaceSecondaryText(Theme.of(context).brightness)));
}

class SpaceChoicePills<T> extends StatelessWidget {
  const SpaceChoicePills({super.key, required this.values, required this.selected, required this.label, required this.onSelected});
  final List<T> values;
  final T? selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Wrap(spacing: 6, runSpacing: 6, children: [for (final value in values) _Pill(text: label(value), selected: value == selected, onTap: () => onSelected(value), brightness: b)]);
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
      shape: StadiumBorder(side: BorderSide(color: selected ? ink : spacePillBorder(brightness))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(text, style: AppTheme.labelStyle.copyWith(fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? (brightness == Brightness.dark ? AppTheme.ink : AppTheme.paper) : spaceSecondaryText(brightness))),
        ),
      ),
    );
  }
}

class SpaceSegmented<T> extends StatelessWidget {
  const SpaceSegmented({super.key, required this.values, required this.selected, required this.builder, required this.onSelected});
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
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: value == selected ? AppTheme.cardBgOn(b) : Colors.transparent, borderRadius: BorderRadius.circular(10), boxShadow: value == selected ? const [BoxShadow(color: Color(0x1A281F14), blurRadius: 2, offset: Offset(0, 1))] : null),
                child: builder(value, value == selected),
              ),
            ),
          ),
      ]),
    );
  }
}

class SpaceAvatar extends StatelessWidget {
  const SpaceAvatar(this.member, {super.key, this.size = 40, this.showGuestBadge = true, this.selected = false, this.onRemove});
  final SpaceMember member;
  final double size;
  final bool showGuestBadge;
  final bool selected;
  final VoidCallback? onRemove;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final dashed = member.isGuest && showGuestBadge;
    Widget circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: member.color, shape: BoxShape.circle, border: selected ? Border.all(color: AppTheme.textPrimaryOn(b), width: 2) : null),
      child: Text(member.initials, style: TextStyle(fontSize: size * .3, fontWeight: FontWeight.w600, color: AppTheme.ink)),
    );
    if (dashed) {
      circle = DashedRoundedBorder(color: spacePillBorder(b), radius: size / 2, strokeWidth: 1.5, child: Container(width: size, height: size, alignment: Alignment.center, child: Text(member.initials, style: TextStyle(fontSize: size * .3, fontWeight: FontWeight.w600, color: spaceMutedText(b)))));
    }
    if (onRemove == null) return circle;
    return Stack(clipBehavior: Clip.none, children: [
      circle,
      PositionedDirectional(
        top: -2,
        start: 0,
        child: GestureDetector(
          onTap: onRemove,
          child: Container(width: 20, height: 20, alignment: Alignment.center, decoration: BoxDecoration(color: spaceMutedText(b), shape: BoxShape.circle), child: const Icon(Icons.close_rounded, size: 13, color: Colors.white)),
        ),
      ),
    ]);
  }
}

class SpacePrimaryButton extends StatelessWidget {
  const SpacePrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.busy = false, this.height = 54});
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

class SpaceOutlineButton extends StatelessWidget {
  const SpaceOutlineButton({super.key, required this.label, required this.onPressed, this.icon, this.strong = false, this.height = 48});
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
        style: OutlinedButton.styleFrom(foregroundColor: strong ? ink : spaceSecondaryText(b), backgroundColor: strong ? null : AppTheme.cardBgOn(b), side: BorderSide(color: strong ? ink : spacePillBorder(b)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)), padding: const EdgeInsets.symmetric(horizontal: 12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 7)],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      ),
    );
  }
}

class SpaceSheetHeader extends StatelessWidget {
  const SpaceSheetHeader({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: AppTheme.sectionStyle.copyWith(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4)),
          if (subtitle != null) ...[const SizedBox(height: 3), Text(subtitle!, style: AppTheme.labelStyle.copyWith(color: spaceMutedText(b)))],
        ]),
      ),
      IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: Icon(Icons.close_rounded, color: spaceMutedText(b)), visualDensity: VisualDensity.compact),
    ]);
  }
}

Future<T?> showSpaceSheet<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (sheetContext) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
    child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(22, 0, 22, 26), child: builder(sheetContext)),
  ),
);

class SpaceAmountField extends StatelessWidget {
  const SpaceAmountField({super.key, required this.controller, this.color, this.autofocus = false, this.fontSize = 30});
  final TextEditingController controller;
  final Color? color;
  final bool autofocus;
  final double fontSize;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: spaceFigure(fontSize, color: color ?? AppTheme.textPrimaryOn(b)),
      decoration: InputDecoration(hintText: '0.00', suffixText: spaceCurrency, suffixStyle: AppTheme.bodyStyle.copyWith(color: spaceMutedText(b)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.textPrimaryOn(b), width: 1.5)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: AppTheme.textPrimaryOn(b), width: 1.5))),
    );
  }
}

class SpacePickerField extends StatelessWidget {
  const SpacePickerField({super.key, required this.text, required this.onTap, this.leading, this.trailing = Icons.expand_more_rounded, this.placeholder = false});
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: spacePillBorder(b))),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13),
            child: Row(children: [
              if (leading != null) ...[Icon(leading, size: 18, color: spaceBrass(b)), const SizedBox(width: 8)],
              Expanded(child: Text(text, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: placeholder ? spaceMutedText(b) : null))),
              if (trailing != null) Icon(trailing, size: 18, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive),
            ]),
          ),
        ),
      ),
    );
  }
}

class SpaceStripedThumb extends StatelessWidget {
  const SpaceStripedThumb({super.key, this.size = 62, this.radius = 10});
  final double size;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(width: size, height: size, decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), color: spaceSoftFill(b)), child: Icon(Icons.image_outlined, size: size * .36, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive));
  }
}

void showSpaceError(BuildContext context, Object error) {
  final message = error is FormatException ? error.message : AppLocalizations.of(context).rentGenericError;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<DateTime?> pickSpaceDate(BuildContext context, DateTime initial, {DateTime? first, DateTime? last}) => showDatePicker(context: context, initialDate: initial, firstDate: first ?? DateTime(2000), lastDate: last ?? DateTime(2100));

String spaceFirstName(String name) => name.trim().isEmpty ? '' : name.trim().split(RegExp(r'\s+')).first;

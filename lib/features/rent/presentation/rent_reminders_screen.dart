import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rent_models.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';

/// تذكيرات العقد (T9) — قبل الموعد، يوم الاستحقاق، عند التأخّر، وقبل
/// انتهاء العقد. المعاينة بالأسفل تُظهر نص الإشعار الفعلي.
class RentRemindersScreen extends ConsumerWidget {
  const RentRemindersScreen({super.key, required this.contractId});
  final String contractId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final contract = ref.watch(rentControllerProvider).valueOrNull?.where((item) => item.id == contractId).firstOrNull;
    if (contract == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.rentNotFound)));
    final settings = contract.reminders;
    void update(RentReminderSettings next) => ref.read(rentControllerProvider.notifier).updateReminders(contract.id, next);
    final next = contract.nextUnpaid();

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.rentReminders, style: AppTheme.titleStyle.copyWith(fontSize: 22)),
          Text(contract.propertyName, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: rentMutedText(b))),
        ]),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(22, 4, 22, 40), children: [
        RentCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Column(children: [
            _block(
              b,
              RentSwitchRow(icon: Icons.notifications_none_rounded, iconColor: rentBrass(b), title: l.rentBeforeDue, value: settings.beforeEnabled, divider: false, onChanged: (value) => update(settings.copyWith(beforeEnabled: value))),
              settings.beforeEnabled
                  ? Wrap(crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 6, children: [
                      Text(l.rentRemindMeBefore, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: rentSecondaryText(b))),
                      const SizedBox(width: 10),
                      RentStepper(value: settings.beforeDays, max: 27, onChanged: (value) => update(settings.copyWith(beforeDays: value))),
                      const SizedBox(width: 10),
                      Text(l.rentDaysBeforeWord(settings.beforeDays), style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: rentSecondaryText(b))),
                    ])
                  : null,
            ),
            _block(b, RentSwitchRow(icon: Icons.event_available_outlined, iconColor: rentBrass(b), title: l.rentOnDueDay, value: settings.dueDayEnabled, divider: false, onChanged: (value) => update(settings.copyWith(dueDayEnabled: value))), null),
            _block(
              b,
              RentSwitchRow(icon: Icons.warning_amber_rounded, iconColor: AppTheme.negativeOn(b), title: l.rentWhenLate, value: settings.lateEnabled, divider: false, onChanged: (value) => update(settings.copyWith(lateEnabled: value))),
              Text(l.rentLateSchedule, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, height: 1.6, color: rentMutedText(b))),
            ),
            _block(
              b,
              RentSwitchRow(icon: Icons.event_busy_outlined, iconColor: rentBrass(b), title: l.rentBeforeExpiry, value: settings.expiryEnabled, divider: false, onChanged: (value) => update(settings.copyWith(expiryEnabled: value))),
              settings.expiryEnabled
                  ? Wrap(crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 6, children: [
                      if (l.rentBefore.isNotEmpty) ...[Text(l.rentBefore, style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: rentSecondaryText(b))), const SizedBox(width: 10)],
                      RentStepper(value: settings.expiryDays, max: 120, onChanged: (value) => update(settings.copyWith(expiryDays: value))),
                      const SizedBox(width: 10),
                      Text(l.rentDaysBeforeWord(settings.expiryDays), style: AppTheme.bodyStyle.copyWith(fontSize: 14, color: rentSecondaryText(b))),
                    ])
                  : null,
              last: true,
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Text(l.rentPreview, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: rentMutedText(b))),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: AppTheme.cardBgOn(b), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppTheme.cardBorderOn(b)), boxShadow: const [BoxShadow(color: Color(0x40281F14), blurRadius: 20, offset: Offset(0, 8), spreadRadius: -12)]),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 36, height: 36, alignment: Alignment.center, decoration: BoxDecoration(color: AppTheme.ink, borderRadius: BorderRadius.circular(10)), child: Text(l.rentBrandInitial, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: AppTheme.paper))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(l.rentBrand, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimaryOn(b)))),
                  Text(l.rentJustNow, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: b == Brightness.dark ? AppTheme.darkIconInactive : AppTheme.iconInactive)),
                ]),
                const SizedBox(height: 3),
                Text(
                  l.rentReminderPreview(contract.propertyName, '${rentAmount(next?.amount ?? contract.monthlyRent)} $rentCurrency', rentDaysUntil(settings.beforeDays)),
                  style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, height: 1.6, color: rentSecondaryText(b)),
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _block(Brightness b, Widget header, Widget? detail, {bool last = false}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 7),
    decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: rentSoftFill(b)))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      header,
      if (detail != null) Padding(padding: const EdgeInsetsDirectional.only(start: 32, bottom: 8), child: detail),
    ]),
  );
}

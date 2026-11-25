import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/domain/financial_calendar.dart';
import '../../finance/presentation/finance_controller.dart';
import '../../people/presentation/people_controller.dart' show reminderServiceProvider;
import '../domain/installment.dart';

const installmentsCategoryName = 'أقساط';

AppLocalizations _strings(Ref ref) => lookupAppLocalizations(Locale(ref.read(settingsControllerProvider).languageCode));

final installmentControllerProvider = StateNotifierProvider<InstallmentController, List<Installment>>((ref) {
  return InstallmentController(
    preferences: ref.watch(sharedPreferencesProvider),
    reminders: ref.watch(reminderServiceProvider),
    finance: () => ref.read(financeControllerProvider.notifier),
    strings: () => _strings(ref),
  );
});

/// كل دفعة قسط ما انسدّت كحدث بالتقويم المالي.
final installmentCalendarEventsProvider = Provider<List<FinancialEvent>>((ref) {
  final items = ref.watch(installmentControllerProvider);
  ref.watch(settingsControllerProvider.select((settings) => settings.languageCode));
  final l10n = _strings(ref);
  return [
    for (final item in items)
      for (var index = 0; index < item.totalPayments; index++)
        FinancialEvent(
          id: 'installment:${item.id}:$index',
          kind: FinancialEventKind.installment,
          title: item.name,
          subtitle: l10n.instPaymentOf(index + 1, item.totalPayments),
          categoryName: item.provider,
          amount: item.monthlyAmount,
          date: item.dueDate(index),
          done: index < item.paidPayments,
          route: '/installments/${item.id}',
        ),
  ];
});

class InstallmentController extends StateNotifier<List<Installment>> {
  InstallmentController({required this.preferences, required this.reminders, required this.finance, required AppLocalizations Function() strings})
    : _strings = strings,
      super(_load(preferences));

  final SharedPreferences preferences;
  final ReminderService reminders;
  final FinanceController Function() finance;
  final AppLocalizations Function() _strings;

  static const _key = 'installments.v1';

  static List<Installment> _load(SharedPreferences preferences) {
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      return [for (final item in jsonDecode(raw) as List) Installment.fromJson(Map<String, dynamic>.from(item as Map))];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persist(List<Installment> items) async {
    if (mounted) state = items;
    await preferences.setString(_key, jsonEncode([for (final item in items) item.toJson()]));
  }

  Installment? byId(String id) => state.where((item) => item.id == id).firstOrNull;

  Future<String> create({required String name, required double monthlyAmount, required int totalPayments, required DateTime firstDueDate, String provider = '', int paidPayments = 0, String? accountId, String note = '', bool reminders = true}) async {
    final item = Installment(id: newId(), name: name.trim(), provider: provider.trim(), monthlyAmount: monthlyAmount, totalPayments: totalPayments, paidPayments: paidPayments, firstDueDate: firstDueDate, accountId: accountId, note: note.trim(), reminders: reminders, createdAt: DateTime.now());
    _validate(item);
    await _persist([...state, item]);
    await _syncReminders(item);
    return item.id;
  }

  Future<void> update(Installment item) async {
    _validate(item);
    await _save(item);
  }

  Future<void> delete(String id) async {
    await _cancelReminders(byId(id));
    await _persist(state.where((item) => item.id != id).toList());
  }

  /// يسجّل الدفعة الجاية كمسدّدة، ومع [accountId] بيسجّلها مصروف بالمال كمان.
  Future<void> markNextPaid(String id, {String? accountId}) async {
    final item = byId(id);
    if (item == null || item.isFinished) return;
    if (accountId != null) {
      final controller = finance();
      final categoryId = await controller.ensureCategoryId(name: installmentsCategoryName, type: FinanceCategoryType.expense);
      await controller.addTransaction(amount: item.monthlyAmount, type: FinanceTransactionType.expense, categoryId: categoryId, accountId: accountId, date: DateTime.now(), note: _strings().instTransactionNote(item.name, item.paidPayments + 1, item.totalPayments));
    }
    await _save(item.copyWith(paidPayments: item.paidPayments + 1));
  }

  Future<void> undoLastPayment(String id) async {
    final item = byId(id);
    if (item == null || item.paidPayments == 0) return;
    await _save(item.copyWith(paidPayments: item.paidPayments - 1));
  }

  Future<void> _save(Installment item) async {
    await _persist([for (final existing in state) existing.id == item.id ? item : existing]);
    await _syncReminders(item);
  }

  void _validate(Installment item) {
    if (item.name.trim().isEmpty) throw const FormatException('اسم القسط مطلوب');
    if (item.monthlyAmount <= 0) throw const FormatException('أدخل مبلغ قسط أكبر من صفر');
    if (item.totalPayments < 1 || item.totalPayments > 600) throw const FormatException('عدد الدفعات غير صحيح');
    if (item.paidPayments < 0 || item.paidPayments > item.totalPayments) throw const FormatException('الدفعات المسدّدة أكثر من عدد الدفعات');
  }

  String _reminderId(Installment item) => 'installment:${item.id}:next';

  Future<void> _cancelReminders(Installment? item) async {
    if (item != null) await reminders.cancel(_reminderId(item));
  }

  /// تذكير واحد صباح موعد الدفعة الجاية — بيتجدّد مع كل تسديد.
  Future<void> _syncReminders(Installment item) async {
    try {
      await _cancelReminders(item);
      final next = item.nextDueDate;
      if (!item.reminders || next == null) return;
      final strings = _strings();
      await reminders.schedule(id: _reminderId(item), title: strings.instReminderTitle(item.name), body: strings.instReminderBody(item.paidPayments + 1, item.totalPayments, item.monthlyAmount.toStringAsFixed(item.monthlyAmount.truncateToDouble() == item.monthlyAmount ? 0 : 2)), at: DateTime(next.year, next.month, next.day, 10));
    } catch (_) {
      // التذكير تحسين — فشله ما بيوقف الحفظ.
    }
  }
}

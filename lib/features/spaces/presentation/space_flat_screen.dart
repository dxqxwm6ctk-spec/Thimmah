import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/theme/app_theme.dart';
import '../../rent/presentation/rent_controller.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';

/// سكن مشترك — فواتير متكرّرة ودورة مساهمة (S9). صفحة منفصلة عن
/// `SpaceHomeScreen` لأن المستأجرين يهمّهم الروتين الشهري لا سجل
/// مصاريف تاريخي؛ المصاريف نفسها لسا متاحة من نفس المساحة بتبويب عادي.
class SpaceFlatScreen extends ConsumerWidget {
  const SpaceFlatScreen({super.key, required this.spaceId});
  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = Theme.of(context).brightness;
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('المساحة غير موجودة')));
    final now = DateTime.now();
    final memberNames = space.activeMembers.map((item) => space.members.isNotEmpty && space.members.first.id == item.id ? 'أنت' : spaceFirstName(item.name)).join(' · ');
    final contributions = {for (final member in space.activeMembers) member.id: space.activeExpenses.where((expense) => expense.date.year == now.year && expense.date.month == now.month).fold(0.0, (sum, expense) => sum + expense.payerAmount(member.id))};
    final maxContribution = contributions.values.fold(0.0, (a, c) => a > c ? a : c);
    final fairnessTurn = _fairnessTurn(space, contributions);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(space.name, style: AppTheme.titleStyle.copyWith(fontSize: 20)),
          Text(memberNames, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
        ]),
        actions: [IconButton(tooltip: 'المصاريف', icon: const Icon(Icons.list_alt_rounded), onPressed: () => context.push('/spaces/$spaceId/details'))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/spaces/$spaceId/expense/new'),
        backgroundColor: AppTheme.brassOn(b),
        foregroundColor: b == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
        icon: const Icon(Icons.add_rounded),
        label: const Text('مصروف', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 100),
        children: [
          if (fairnessTurn != null) ...[
            SpaceYourTurnCard(
              child: Row(children: [
                Icon(Icons.shopping_cart_rounded, size: 22, color: spaceBrass(b)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('دورك في مشتريات البيت', style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
                    Text(fairnessTurn, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 14),
          ],
          Row(children: [
            Expanded(child: Text('فواتير متكرّرة', style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600))),
            TextButton.icon(onPressed: () => _addBill(context, ref, space), icon: const Icon(Icons.add_rounded, size: 18), label: const Text('إضافة')),
          ]),
          const SizedBox(height: 4),
          if (space.recurringBills.isEmpty)
            SpaceInfoNote.text(Icons.receipt_outlined, 'لا فواتير متكرّرة بعد — إنترنت، كهرباء، إيجار...')
          else
            SpaceCard(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2), child: Column(children: [for (final (index, bill) in space.recurringBills.indexed) _billRow(context, ref, b, space, bill, divider: index < space.recurringBills.length - 1)])),
          const SizedBox(height: 16),
          Text('هذا الشهر', style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          SpaceCard(
            padding: const EdgeInsets.all(15),
            child: Column(children: [
              for (final member in space.activeMembers) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    SizedBox(width: 44, child: Text(space.members.isNotEmpty && space.members.first.id == member.id ? 'أنت' : spaceFirstName(member.name), style: AppTheme.labelStyle.copyWith(fontSize: 13, color: spaceSecondaryText(b)))),
                    Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(99), child: SizedBox(height: 8, child: LinearProgressIndicator(value: maxContribution <= 0 ? 0 : (contributions[member.id] ?? 0) / maxContribution, backgroundColor: spaceSoftFill(b), valueColor: AlwaysStoppedAnimation(spaceBrass(b)))))),
                    const SizedBox(width: 10),
                    SizedBox(width: 48, child: Text(spaceAmount(contributions[member.id] ?? 0), textAlign: TextAlign.end, style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]))),
                  ]),
                ),
              ],
              const SizedBox(height: 4),
              Align(alignment: AlignmentDirectional.centerStart, child: Text('ما دفعه كل شخص من المصاريف المشتركة', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b)))),
            ]),
          ),
        ],
      ),
    );
  }

  String? _fairnessTurn(Space space, Map<String, double> contributions) {
    if (space.activeMembers.length < 2 || contributions.values.every((v) => v == 0)) return null;
    final sorted = contributions.entries.toList()..sort((a, c) => a.value.compareTo(c.value));
    final least = sorted.first;
    final most = sorted.last;
    if (least.key == most.key) return null;
    final leastName = space.members.isNotEmpty && space.members.first.id == least.key ? 'أنت' : spaceFirstName(space.memberById(least.key)?.name ?? '');
    final mostName = spaceFirstName(space.memberById(most.key)?.name ?? '');
    return '$mostName دفع آخر مرّتين · $leastName الأقل مساهمة';
  }

  Widget _billRow(BuildContext context, WidgetRef ref, Brightness b, Space space, RecurringBill bill, {required bool divider}) {
    final payer = bill.payerMemberId == null ? null : space.memberById(bill.payerMemberId!);
    final payerLabel = payer == null ? '' : ' · يدفع ${space.members.isNotEmpty && space.members.first.id == payer.id ? 'أنت' : spaceFirstName(payer.name)}';
    final isVariable = bill.amountKind == RecurringBillAmountKind.variable;
    final statusText = bill.linkedRentContractId != null ? 'مرتبط بعقد الإيجارات' : (isVariable ? 'مبلغ متغيّر' : '${spaceAmount(bill.fixedAmount ?? 0)} · شهرياً$payerLabel');
    return InkWell(
      onLongPress: () => _confirmDelete(context, ref, space, bill),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: divider ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
        child: Row(children: [
          SpaceIconTile(icon: spaceExpenseCategoryIcon(bill.category), color: AppTheme.neutralOn(b), background: AppTheme.neutralBgOn(b), size: 40, iconSize: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(bill.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
              Text(statusText, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
            ]),
          ),
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: spaceSoftFill(b), borderRadius: BorderRadius.circular(6)), child: Text('يوم ${bill.dueDay}', style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: spaceSecondaryText(b)))),
        ]),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Space space, RecurringBill bill) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف الفاتورة المتكرّرة؟'),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('تراجع')), TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('حذف'))],
      ),
    );
    if (ok == true) await ref.read(spaceControllerProvider.notifier).deleteRecurringBill(space.id, bill.id);
  }

  Future<void> _addBill(BuildContext context, WidgetRef ref, Space space) async {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    var kind = RecurringBillAmountKind.fixed;
    var dueDay = 1;
    String? payerId = space.members.isEmpty ? null : space.members.first.id;
    String? linkedRentId;
    final rentContracts = ref.read(rentControllerProvider).valueOrNull ?? const [];

    await showSpaceSheet<void>(
      context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final b = Theme.of(context).brightness;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SpaceSheetHeader(title: 'فاتورة متكرّرة'),
            const SizedBox(height: 14),
            const SpaceFieldLabel('الاسم'),
            TextField(controller: nameController, decoration: const InputDecoration(hintText: 'إنترنت، كهرباء، إيجار...')),
            const SizedBox(height: 13),
            const SpaceFieldLabel('المبلغ'),
            SpaceSegmented<RecurringBillAmountKind>(values: RecurringBillAmountKind.values, selected: kind, onSelected: (value) => setSheetState(() => kind = value), builder: (value, selected) => Text(value == RecurringBillAmountKind.fixed ? 'ثابت' : 'متغيّر', style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? null : spaceMutedText(b)))),
            if (kind == RecurringBillAmountKind.fixed) ...[const SizedBox(height: 10), TextField(controller: amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(hintText: '0.00', suffixText: spaceCurrency))],
            const SizedBox(height: 13),
            const SpaceFieldLabel('يوم الاستحقاق'),
            SpacePickerField(text: 'يوم $dueDay من الشهر', onTap: () async {
              final picked = await showModalBottomSheet<int>(context: context, showDragHandle: true, builder: (c) => SafeArea(child: GridView.count(crossAxisCount: 7, shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [for (var day = 1; day <= 28; day++) InkWell(borderRadius: BorderRadius.circular(99), onTap: () => Navigator.pop(c, day), child: Center(child: Text('$day')))])));
              if (picked != null) setSheetState(() => dueDay = picked);
            }),
            const SizedBox(height: 13),
            const SpaceFieldLabel('من يدفع', optional: true),
            SpaceChoicePills<String>(values: space.activeMembers.map((m) => m.id).toList(), selected: payerId, label: (id) => space.members.isNotEmpty && space.members.first.id == id ? 'أنت' : spaceFirstName(space.memberById(id)?.name ?? ''), onSelected: (id) => setSheetState(() => payerId = id)),
            if (rentContracts.isNotEmpty) ...[
              const SizedBox(height: 13),
              const SpaceFieldLabel('ربط بعقد إيجار', optional: true),
              SpaceChoicePills<String?>(values: [null, ...rentContracts.map((c) => c.id)], selected: linkedRentId, label: (id) => id == null ? 'بلا ربط' : (rentContracts.where((c) => c.id == id).firstOrNull?.propertyName ?? ''), onSelected: (id) => setSheetState(() => linkedRentId = id)),
            ],
            const SizedBox(height: 16),
            SpacePrimaryButton(label: 'إضافة', onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              final bill = RecurringBill(id: newId(), name: nameController.text.trim(), amountKind: kind, fixedAmount: kind == RecurringBillAmountKind.fixed ? double.tryParse(amountController.text.trim()) : null, dueDay: dueDay, payerMemberId: payerId, linkedRentContractId: linkedRentId);
              ref.read(spaceControllerProvider.notifier).addRecurringBill(space.id, bill);
              Navigator.pop(sheetContext);
            }),
          ]);
        },
      ),
    );
  }
}

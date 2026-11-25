import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// إضافة مصروف مشترك (S5) — بطاقة دفع (فرد أو أكثر من شخص يفتح S6)،
/// 4 طرق تقسيم، وسطر رمادي يقول الأثر المحاسبي قبل الحفظ.
class SpaceExpenseFormScreen extends ConsumerStatefulWidget {
  const SpaceExpenseFormScreen({super.key, required this.spaceId});
  final String spaceId;
  @override
  ConsumerState<SpaceExpenseFormScreen> createState() => _SpaceExpenseFormScreenState();
}

class _SpaceExpenseFormScreenState extends ConsumerState<SpaceExpenseFormScreen> {
  final amount = TextEditingController();
  final title = TextEditingController();
  ExpenseCategory category = ExpenseCategory.other;
  SplitType splitType = SplitType.equal;
  bool isGift = false;
  Set<String> includedMemberIds = {};
  Map<String, TextEditingController> exactControllers = {};
  Map<String, int> shareWeights = {};
  String? singlePayerId;
  List<ExpensePayer>? multiPayers;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    amount.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => _initDefaults());
  }

  void _initDefaults() {
    final space = ref.read(spaceControllerProvider.notifier).byId(widget.spaceId);
    if (space == null) return;
    setState(() {
      singlePayerId = space.members.isEmpty ? null : space.members.first.id;
      includedMemberIds = space.activeMembers.map((item) => item.id).toSet();
      for (final member in space.activeMembers) {
        exactControllers[member.id] = TextEditingController();
        shareWeights[member.id] = 1;
      }
    });
  }

  @override
  void dispose() {
    amount.dispose();
    title.dispose();
    for (final controller in exactControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == widget.spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    final total = double.tryParse(amount.text.trim().replaceAll(',', '')) ?? 0;
    final shares = _computeShares(space, total);
    final shareSum = shares.fold(0.0, (sum, item) => sum + item.amount);
    final payerLabel = singlePayerId == null ? '' : (space.members.isNotEmpty && space.members.first.id == singlePayerId ? l.rentYou : (space.memberById(singlePayerId!)?.name ?? ''));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop()),
        title: Text(space.name, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [IconButton(tooltip: l.spaceFromReceipt, icon: const Icon(Icons.photo_camera_outlined), onPressed: () => context.push('/spaces/${space.id}/expense/receipt'))],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 20),
              children: [
                Column(children: [
                  SpaceAmountField(controller: amount, autofocus: true, fontSize: 46),
                  const SizedBox(height: 4),
                  TextField(controller: title, textAlign: TextAlign.center, decoration: InputDecoration(hintText: l.spaceExpenseName, border: InputBorder.none, isDense: true), style: AppTheme.bodyStyle.copyWith(fontSize: 15)),
                ]),
                const SizedBox(height: 6),
                SpaceChoicePills<ExpenseCategory>(values: ExpenseCategory.values, selected: category, label: spaceCategoryLabel, onSelected: (value) => setState(() => category = value)),
                const SizedBox(height: 14),
                SpaceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                  onTap: () => _pickPayers(context, space, total),
                  child: Row(children: [
                    SizedBox(width: 48, child: Text(l.spacePaid, style: AppTheme.labelStyle.copyWith(fontSize: 13, color: spaceMutedText(b)))),
                    if (multiPayers == null && space.memberById(singlePayerId ?? '') != null) SpaceAvatar(space.memberById(singlePayerId!)!, size: 32),
                    const SizedBox(width: 10),
                    Expanded(child: Text(multiPayers != null ? l.spacePeopleCount(multiPayers!.length) : payerLabel, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600))),
                    Text(l.spaceMoreThanOnePerson, style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: spaceBrass(b))),
                  ]),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: SpaceFieldLabel(isGift ? l.spaceGiftPaymentNoDebt : l.spaceSplitMethod)),
                  Switch(value: isGift, onChanged: (value) => setState(() => isGift = value), activeTrackColor: AppTheme.positiveOn(b)),
                ]),
                if (!isGift) ...[
                  SpaceSegmented<SplitType>(
                    values: SplitType.values,
                    selected: splitType,
                    onSelected: (value) => setState(() => splitType = value),
                    builder: (value, selected) => Text(_splitLabel(l, value), style: AppTheme.labelStyle.copyWith(fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? null : spaceMutedText(b))),
                  ),
                  const SizedBox(height: 14),
                  _splitEditor(context, b, space, total),
                  if ((shareSum - total).abs() > 0.02) ...[
                    const SizedBox(height: 10),
                    Text(shareSum > total ? l.spaceSharesExceedTotal(spaceAmount(shareSum - total)) : l.spaceRemainingUnassigned(spaceAmount(total - shareSum)), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.negativeOn(b))),
                  ],
                ],
                const SizedBox(height: 14),
                SpaceInfoNote.text(Icons.sync_alt_rounded, _summaryText(l, space, total, shares)),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(22, 10, 22, 16), child: SpacePrimaryButton(label: l.spaceSaveShort, busy: saving, onPressed: () => _save(space, total, shares))),
        ]),
      ),
    );
  }

  String _splitLabel(AppLocalizations l, SplitType type) => switch (type) { SplitType.equal => l.spaceSplitEqual, SplitType.exact => l.spaceSplitExact, SplitType.shares => l.spaceSplitShares, SplitType.forEveryoneElse => l.spaceSplitForEveryone };

  Widget _splitEditor(BuildContext context, Brightness b, Space space, double total) {
    final members = space.activeMembers;
    return SpaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
      child: Column(children: [
        for (final (index, member) in members.indexed)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(border: index < members.length - 1 ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
            child: switch (splitType) {
              SplitType.equal => _equalRow(b, member),
              SplitType.exact => _exactRow(b, member),
              SplitType.shares => _sharesRow(b, member),
              SplitType.forEveryoneElse => _equalRow(b, member),
            },
          ),
      ]),
    );
  }

  Widget _equalRow(Brightness b, SpaceMember member) {
    final included = includedMemberIds.contains(member.id);
    return InkWell(
      onTap: () => setState(() => included ? includedMemberIds.remove(member.id) : includedMemberIds.add(member.id)),
      child: Row(children: [
        Container(width: 24, height: 24, decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), color: included ? AppTheme.ink : null, border: included ? null : Border.all(color: spacePillBorder(b), width: 1.5)), child: included ? const Icon(Icons.check_rounded, size: 16, color: AppTheme.paper) : null),
        const SizedBox(width: 12),
        Expanded(child: Text.rich(TextSpan(children: [TextSpan(text: space.members.isNotEmpty && space.members.first.id == member.id ? AppLocalizations.of(context).rentYou : member.name), if (member.isGuest) TextSpan(text: ' ${AppLocalizations.of(context).spaceGuestSuffix}', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b)))]), style: AppTheme.bodyStyle.copyWith(fontSize: 14))),
        Text(included ? spaceAmount(SpaceController.equalShares(double.tryParse(amount.text.trim().replaceAll(',', '')) ?? 0, includedMemberIds.toList()).firstOrNull?.amount ?? 0) : '—', style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
  }

  Space get space => ref.read(spaceControllerProvider.notifier).byId(widget.spaceId)!;

  Widget _exactRow(Brightness b, SpaceMember member) {
    final controller = exactControllers.putIfAbsent(member.id, () => TextEditingController());
    return Row(children: [
      Expanded(child: Text(space.members.isNotEmpty && space.members.first.id == member.id ? AppLocalizations.of(context).rentYou : member.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14))),
      SizedBox(width: 86, height: 36, child: TextField(controller: controller, textAlign: TextAlign.center, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600), decoration: InputDecoration(isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: spacePillBorder(b)))), onChanged: (_) => setState(() {}))),
    ]);
  }

  Widget _sharesRow(Brightness b, SpaceMember member) {
    final weight = shareWeights[member.id] ?? 1;
    return Row(children: [
      Expanded(child: Text(space.members.isNotEmpty && space.members.first.id == member.id ? AppLocalizations.of(context).rentYou : member.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14))),
      Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(visualDensity: VisualDensity.compact, onPressed: weight <= 0 ? null : () => setState(() => shareWeights[member.id] = weight - 1), icon: const Icon(Icons.remove_circle_outline_rounded, size: 20)),
        SizedBox(width: 24, child: Text('$weight', textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600))),
        IconButton(visualDensity: VisualDensity.compact, onPressed: () => setState(() => shareWeights[member.id] = weight + 1), icon: const Icon(Icons.add_circle_outline_rounded, size: 20)),
      ]),
    ]);
  }

  List<ExpenseShare> _computeShares(Space space, double total) {
    if (isGift) return const [];
    switch (splitType) {
      case SplitType.equal:
      case SplitType.forEveryoneElse:
        return SpaceController.equalShares(total, includedMemberIds.toList());
      case SplitType.exact:
        return [for (final entry in exactControllers.entries) if ((double.tryParse(entry.value.text.trim().replaceAll(',', '')) ?? 0) > 0) ExpenseShare(memberId: entry.key, amount: double.parse(entry.value.text.trim().replaceAll(',', '')))];
      case SplitType.shares:
        final weights = {for (final entry in shareWeights.entries) if (entry.value > 0) entry.key: entry.value};
        return SpaceController.sharesByWeight(total, weights);
    }
  }

  String _summaryText(AppLocalizations l, Space space, double total, List<ExpenseShare> shares) {
    if (total <= 0) return l.spaceEnterAmountHint;
    if (isGift) return l.spaceWillRecordGift(spaceAmount(total));
    final me = space.members.isEmpty ? null : space.members.first;
    final myShare = me == null ? 0.0 : (shares.where((item) => item.memberId == me.id).firstOrNull?.amount ?? 0);
    final othersCount = shares.where((item) => me == null || item.memberId != me.id).length;
    final myPaid = multiPayers?.where((item) => me != null && item.memberId == me.id).fold(0.0, (sum, item) => sum + item.amount) ?? (singlePayerId == me?.id ? total : 0.0);
    if (myPaid <= 0) return l.spaceWillRecordDebtOnly(spaceAmount(total));
    return l.spaceWillRecordExpenseAndCredit(spaceAmount(myPaid), spaceAmount((myPaid - myShare).clamp(0, double.infinity)), othersCount);
  }

  Future<void> _pickPayers(BuildContext context, Space space, double total) async {
    final result = await context.push<Object>('/spaces/${space.id}/expense/payers', extra: {'total': total, 'singlePayerId': singlePayerId, 'multiPayers': multiPayers});
    if (result is String) setState(() { singlePayerId = result; multiPayers = null; });
    if (result is List<ExpensePayer>) setState(() { multiPayers = result; singlePayerId = null; });
  }

  Future<void> _save(Space space, double total, List<ExpenseShare> shares) async {
    if (title.text.trim().isEmpty) title.text = spaceCategoryLabel(category);
    final payers = multiPayers ?? (singlePayerId == null ? const <ExpensePayer>[] : [ExpensePayer(memberId: singlePayerId!, amount: total)]);
    setState(() => saving = true);
    try {
      final controller = ref.read(spaceControllerProvider.notifier);
      final expense = await controller.addExpense(spaceId: space.id, title: title.text, amount: total, payers: payers, shares: shares, category: category, splitType: splitType, isGift: isGift);
      final fresh = controller.byId(space.id)!;
      if (fresh.isShared) await ref.read(sharedSpaceControllerProvider.notifier).pushExpense(fresh, expense);
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) showSpaceError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}

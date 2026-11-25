import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/receipt_item_parser.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';
import 'shared_space_controller.dart';

/// تقسيم حسب بنود الفاتورة (S7) — تصوير/اختيار صورة، قراءة ضوئية على
/// الجهاز (بلا اتصال خارجي، نفس وعد ميزة الفواتير)، ثم توسيم كل بند
/// بمن طلبه. الضريبة/الخدمة تُوزَّع بالنسبة على مجموع حصّة كل شخص.
class SpaceReceiptSplitScreen extends ConsumerStatefulWidget {
  const SpaceReceiptSplitScreen({super.key, required this.spaceId});
  final String spaceId;
  @override
  ConsumerState<SpaceReceiptSplitScreen> createState() => _SpaceReceiptSplitScreenState();
}

class _SpaceReceiptSplitScreenState extends ConsumerState<SpaceReceiptSplitScreen> {
  File? image;
  bool manualMode = false;
  List<ReceiptSplitItem> items = [];
  double taxAndService = 0;
  bool scanning = false;
  bool saving = false;
  final title = TextEditingController(text: 'فاتورة');
  final total = TextEditingController();

  @override
  void dispose() {
    title.dispose();
    total.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == widget.spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    final itemsTotal = items.fold(0.0, (sum, item) => sum + item.amount);
    final grandTotal = itemsTotal + taxAndService;
    final perMember = _perMemberTotals(space, grandTotal);

    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()), title: Text(l.spaceSplitByReceipt, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)), centerTitle: true),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
              children: [
                if (image == null && !manualMode) _captureCard(context, l, b) else if (image != null) _receiptCard(l, b),
                if (items.isNotEmpty) ...[
                  const SizedBox(height: 13),
                  Text(l.spaceTapNamesUnderItem, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
                  const SizedBox(height: 9),
                  Column(children: [for (final item in items) ...[_itemCard(l, b, space, item), const SizedBox(height: 9)]]),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Expanded(child: TextButton.icon(onPressed: _addItem, icon: const Icon(Icons.add_rounded, size: 18), label: Text(l.spaceAddItem))),
                    Flexible(
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(l.spaceTaxAndServicePrefix, style: AppTheme.labelStyle.copyWith(fontSize: 13, color: spaceMutedText(b))),
                        SizedBox(width: 70, child: TextField(controller: TextEditingController(text: taxAndService == 0 ? '' : taxAndService.toStringAsFixed(2)), textAlign: TextAlign.end, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(hintText: '0.00', isDense: true, border: InputBorder.none), onChanged: (value) => setState(() => taxAndService = double.tryParse(value.replaceAll(',', '.')) ?? 0))),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 13),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(b), borderRadius: BorderRadius.circular(16)),
                    child: Wrap(
                      alignment: WrapAlignment.spaceAround,
                      runSpacing: 8,
                      children: [
                        for (final member in space.activeMembers)
                          SizedBox(
                            width: 66,
                            child: Column(children: [
                              Text(space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : spaceFirstName(member.name), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: b == Brightness.dark ? AppTheme.textMuted : AppTheme.darkCardMuted), overflow: TextOverflow.ellipsis),
                              Text(spaceAmount(perMember[member.id] ?? 0), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.heroOnSurfaceOn(b), fontFeatures: const [FontFeature.tabularFigures()])),
                            ]),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (items.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(22, 10, 22, 16), child: SpacePrimaryButton(label: l.spaceConfirmSplit, busy: saving, onPressed: () => _confirm(space, grandTotal, perMember))),
        ]),
      ),
    );
  }

  Widget _captureCard(BuildContext context, AppLocalizations l, Brightness b) => Column(children: [
    const SizedBox(height: 30),
    SpaceIconTile(icon: Icons.receipt_long_rounded, color: spaceBrass(b), background: AppTheme.proBgOn(b), size: 64, radius: 18, iconSize: 32),
    const SizedBox(height: 16),
    Text(l.spacePhotographReceiptHint, textAlign: TextAlign.center, style: AppTheme.sectionStyle.copyWith(fontSize: 17)),
    const SizedBox(height: 6),
    Text(l.spaceOnDeviceOcrNote, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
    const SizedBox(height: 18),
    Row(children: [
      Expanded(child: SpaceOutlineButton(label: l.spaceCamera, icon: Icons.photo_camera_outlined, strong: true, onPressed: () => _pick(ImageSource.camera))),
      const SizedBox(width: 9),
      Expanded(child: SpaceOutlineButton(label: l.spaceGallery, icon: Icons.photo_library_outlined, strong: true, onPressed: () => _pick(ImageSource.gallery))),
    ]),
    if (scanning) ...[const SizedBox(height: 16), const CircularProgressIndicator()],
    const SizedBox(height: 12),
    TextButton(onPressed: _skipToManual, child: Text(l.spaceEnterItemsManually)),
  ]);

  Widget _receiptCard(AppLocalizations l, Brightness b) => SpaceCard(
    padding: const EdgeInsets.all(10),
    child: Row(children: [
      ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.file(image!, width: 40, height: 52, fit: BoxFit.cover)),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(controller: title, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600), decoration: const InputDecoration(isDense: true, border: InputBorder.none, contentPadding: EdgeInsets.zero)),
          Text(items.isEmpty ? l.spaceNoItemsRead : l.spaceItemsReadAutomatically(items.length), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceMutedText(b))),
        ]),
      ),
      Text(spaceAmount(items.fold(0.0, (sum, item) => sum + item.amount) + taxAndService), style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
    ]),
  );

  Widget _itemCard(AppLocalizations l, Brightness b, Space space, ReceiptSplitItem item) {
    final allSelected = item.assignedMemberIds.isEmpty;
    return SpaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(item.label, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w500))),
          Text(spaceAmount(item.amount), style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()])),
          IconButton(visualDensity: VisualDensity.compact, icon: Icon(Icons.close_rounded, size: 17, color: spaceMutedText(b)), onPressed: () => setState(() => items.remove(item))),
        ]),
        const SizedBox(height: 9),
        Wrap(spacing: 6, runSpacing: 6, children: [
          _tag(b, l.spaceEveryoneTag, allSelected, () => _setItemMembers(item, [])),
          for (final member in space.activeMembers) _tag(b, space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : member.name, !allSelected && item.assignedMemberIds.contains(member.id), () => _toggleItemMember(item, member.id)),
        ]),
      ]),
    );
  }

  Widget _tag(Brightness b, String label, bool selected, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), color: selected ? AppTheme.ink : null, border: selected ? null : Border.all(color: spacePillBorder(b))),
      child: Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: selected ? FontWeight.w600 : FontWeight.w400, color: selected ? AppTheme.paper : spaceMutedText(b))),
    ),
  );

  void _setItemMembers(ReceiptSplitItem item, List<String> ids) => setState(() {
    final index = items.indexOf(item);
    items[index] = ReceiptSplitItem(id: item.id, label: item.label, amount: item.amount, assignedMemberIds: ids);
  });

  void _toggleItemMember(ReceiptSplitItem item, String memberId) {
    final current = item.assignedMemberIds.toList();
    if (current.contains(memberId)) {
      current.remove(memberId);
    } else {
      current.add(memberId);
    }
    _setItemMembers(item, current);
  }

  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 80, maxWidth: 1800);
      if (picked == null) return;
      final file = File(picked.path);
      setState(() { image = file; scanning = true; });
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final result = await recognizer.processImage(InputImage.fromFile(file));
      await recognizer.close();
      final parsed = parseReceiptItems(result.text);
      setState(() {
        scanning = false;
        items = [for (final item in parsed.items) ReceiptSplitItem(id: newId(), label: item.label, amount: item.amount)];
        taxAndService = parsed.taxAndService ?? 0;
      });
    } catch (error) {
      setState(() => scanning = false);
      if (mounted) showSpaceError(context, error is FormatException ? error : FormatException(AppLocalizations.of(context).spaceReceiptReadFailed));
    }
  }

  void _skipToManual() {
    setState(() => manualMode = true);
    _addItem();
  }

  void _addItem() {
    final l = AppLocalizations.of(context);
    final labelController = TextEditingController();
    final amountController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.spaceNewItem),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: labelController, autofocus: true, decoration: InputDecoration(labelText: l.spaceName)),
          const SizedBox(height: 10),
          TextField(controller: amountController, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l.spaceAmount, suffixText: spaceCurrency)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l.rentCancel)),
          TextButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text.trim().replaceAll(',', '.'));
              if (labelController.text.trim().isEmpty || amount == null || amount <= 0) return;
              setState(() => items.add(ReceiptSplitItem(id: newId(), label: labelController.text.trim(), amount: amount)));
              Navigator.pop(dialogContext);
            },
            child: Text(l.spaceAdd),
          ),
        ],
      ),
    );
  }

  Map<String, double> _perMemberTotals(Space space, double grandTotal) {
    final itemsTotal = items.fold(0.0, (sum, item) => sum + item.amount);
    final perMemberItems = <String, double>{};
    for (final item in items) {
      final assignees = item.assignedMemberIds.isEmpty ? space.activeMembers.map((m) => m.id).toList() : item.assignedMemberIds;
      if (assignees.isEmpty) continue;
      final shares = splitEqually(item.amount, assignees.length);
      for (var i = 0; i < assignees.length; i++) {
        perMemberItems[assignees[i]] = (perMemberItems[assignees[i]] ?? 0) + shares[i];
      }
    }
    if (taxAndService <= 0 || itemsTotal <= 0) return perMemberItems;
    return perMemberItems.map((key, value) => MapEntry(key, value + taxAndService * value / itemsTotal));
  }

  Future<void> _confirm(Space space, double grandTotal, Map<String, double> perMember) async {
    if (grandTotal <= 0) return;
    setState(() => saving = true);
    try {
      final me = space.members.isEmpty ? null : space.members.first;
      final shares = [for (final entry in perMember.entries) if (entry.value > 0.005) ExpenseShare(memberId: entry.key, amount: (entry.value * 100).round() / 100)];
      final payers = me == null ? const <ExpensePayer>[] : [ExpensePayer(memberId: me.id, amount: grandTotal)];
      final controller = ref.read(spaceControllerProvider.notifier);
      final expense = await controller.addExpense(spaceId: space.id, title: title.text.trim().isEmpty ? AppLocalizations.of(context).spaceReceiptDefaultTitle : title.text.trim(), amount: grandTotal, payers: payers, shares: shares, category: ExpenseCategory.food, splitType: SplitType.exact, receiptItems: items, taxAndServiceAmount: taxAndService);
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

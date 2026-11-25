import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../people/presentation/people_controller.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';

/// مساحة جديدة (S2 + S3) — خطوتان: النوع والاسم والتاريخ/الميزانية
/// وطريقة العمل، ثم دعوة الأعضاء (من «الناس» أو أسماء حرّة كضيوف).
class SpaceFormScreen extends ConsumerStatefulWidget {
  const SpaceFormScreen({super.key});
  @override
  ConsumerState<SpaceFormScreen> createState() => _SpaceFormScreenState();
}

class _SpaceFormScreenState extends ConsumerState<SpaceFormScreen> {
  int step = 0;
  bool saving = false;
  final name = TextEditingController();
  final budget = TextEditingController();
  SpaceKind kind = SpaceKind.trip;
  SpaceMode mode = SpaceMode.splitAndSettle;
  DateTime? startDate;
  DateTime? endDate;
  final List<String> memberNames = [];
  final List<String> guestNames = [];
  final guestInput = TextEditingController();

  @override
  void initState() {
    super.initState();
    name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    name.dispose();
    budget.dispose();
    guestInput.dispose();
    super.dispose();
  }

  void _onKindChanged(SpaceKind value) {
    setState(() {
      kind = value;
      if (value == SpaceKind.family) mode = SpaceMode.sharedPot;
      if (value == SpaceKind.trip && startDate == null) {
        final now = DateTime.now();
        startDate = now;
        endDate = now.add(const Duration(days: 4));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => step = 0);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l.rentStepOf('${step + 1}', '2'), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: spaceMutedText(b))), leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => step == 0 ? context.pop() : setState(() => step = 0))),
        body: SafeArea(
          child: Column(children: [
            Expanded(child: step == 0 ? _detailsStep(context, b) : _inviteStep(context, b)),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
              child: step == 0 ? SpacePrimaryButton(label: l.spaceNextInviteMembers, onPressed: _next) : SpacePrimaryButton(label: l.spaceCreateWithMembersCount(memberNames.length + guestNames.length + 1), busy: saving, onPressed: _save),
            ),
          ]),
        ),
      ),
    );
  }

  // ── S2 التفاصيل ─────────────────────────────────────────────────

  Widget _detailsStep(BuildContext context, Brightness b) {
    final l = AppLocalizations.of(context);
    return ListView(
    padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
    children: [
      Text(l.spaceNewSpace, style: AppTheme.titleStyle.copyWith(fontSize: 26)),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.95,
        children: [for (final value in SpaceKind.values) _kindTile(b, value)],
      ),
      const SizedBox(height: 16),
      SpaceFieldLabel(l.spaceName),
      TextField(controller: name, textInputAction: TextInputAction.next, decoration: InputDecoration(hintText: switch (kind) { SpaceKind.trip => l.spaceNameHintTrip, SpaceKind.flat => l.spaceNameHintFlat, SpaceKind.family => l.spaceNameHintFamily, _ => l.spaceNameHintGeneric })),
      const SizedBox(height: 13),
      Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SpaceFieldLabel(l.spaceDate, optional: true),
            SpacePickerField(
              text: startDate == null ? l.rentOptional : (endDate == null ? spaceShortDate(startDate!) : '${spaceShortDate(startDate!)} – ${spaceShortDate(endDate!)}'),
              placeholder: startDate == null,
              leading: Icons.calendar_month_outlined,
              trailing: null,
              onTap: _pickDateRange,
            ),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SpaceFieldLabel(l.spaceBudget, optional: true),
            TextField(controller: budget, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(hintText: '0.00', suffixText: spaceCurrency, isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14))),
          ]),
        ),
      ]),
      const SizedBox(height: 16),
      SpaceFieldLabel(l.spaceWorkMethod),
      Column(children: [
        _modeTile(b, SpaceMode.splitAndSettle, l.spaceModeSplitTitle, l.spaceModeSplitBody),
        const SizedBox(height: 9),
        _modeTile(b, SpaceMode.sharedPot, l.spaceModePotTitle, l.spaceModePotBody),
      ]),
    ],
  );
  }

  Widget _kindTile(Brightness b, SpaceKind value) {
    final selected = kind == value;
    return Material(
      color: AppTheme.cardBgOn(b),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: selected ? AppTheme.textPrimaryOn(b) : spacePillBorder(b), width: selected ? 1.5 : 1)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _onKindChanged(value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(spaceKindIcon(value), size: 22, color: spaceKindColor(value, b)),
            const SizedBox(height: 7),
            Text(spaceKindLabel(value), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 12, height: 1.2, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: AppTheme.textPrimaryOn(b))),
          ]),
        ),
      ),
    );
  }

  Widget _modeTile(Brightness b, SpaceMode value, String title, String body) {
    final selected = mode == value;
    return Material(
      color: AppTheme.cardBgOn(b),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: selected ? AppTheme.textPrimaryOn(b) : spacePillBorder(b), width: selected ? 1.5 : 1)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => mode = value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 20, height: 20, margin: const EdgeInsets.only(top: 2), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? AppTheme.textPrimaryOn(b) : spacePillBorder(b), width: selected ? 6 : 1.5))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(body, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.6, color: spaceMutedText(b))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100), initialDateRange: startDate == null ? null : DateTimeRange(start: startDate!, end: endDate ?? startDate!));
    if (range != null) setState(() { startDate = range.start; endDate = range.end; });
  }

  // ── S3 دعوة الأعضاء ─────────────────────────────────────────────

  Widget _inviteStep(BuildContext context, Brightness b) {
    final l = AppLocalizations.of(context);
    final people = ref.watch(peopleControllerProvider).valueOrNull ?? const [];
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
      children: [
        Text(l.spaceWhoIsWithYou, style: AppTheme.titleStyle.copyWith(fontSize: 26)),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _memberChip(b, l.rentYou, l.spaceAdminTag, AppTheme.ink, AppTheme.paper, removable: false),
              for (final memberName in memberNames) _memberChip(b, memberName, null, AppTheme.positiveBgOn(b), AppTheme.positiveOn(b), onRemove: () => setState(() => memberNames.remove(memberName))),
              for (final guestName in guestNames) _memberChip(b, guestName, null, AppTheme.negativeBgOn(b), AppTheme.negativeOn(b), onRemove: () => setState(() => guestNames.remove(guestName))),
              GestureDetector(
                onTap: () => _addGuestDialog(context),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 52, height: 52, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: spacePillBorder(b), width: 1.5)), child: Icon(Icons.add_rounded, color: spaceMutedText(b))),
                  const SizedBox(height: 6),
                  Text(l.spaceGuest, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b))),
                ]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SpaceFieldLabel(l.spaceFromYourContacts),
        if (people.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(l.spaceNoPeopleYet, style: AppTheme.labelStyle.copyWith(color: spaceMutedText(b))))
        else
          SpaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
            child: Column(children: [
              for (final (index, person) in people.indexed)
                InkWell(
                  onTap: () => setState(() => memberNames.contains(person.name) ? memberNames.remove(person.name) : memberNames.add(person.name)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(border: index < people.length - 1 ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
                    child: Row(children: [
                      CircleAvatar(radius: 19, backgroundColor: person.color, child: Text(person.initials, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.ink))),
                      const SizedBox(width: 12),
                      Expanded(child: Text(person.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w500))),
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: memberNames.contains(person.name) ? AppTheme.ink : null, border: memberNames.contains(person.name) ? null : Border.all(color: spacePillBorder(b), width: 1.5)),
                        child: memberNames.contains(person.name) ? const Icon(Icons.check_rounded, size: 17, color: AppTheme.paper) : null,
                      ),
                    ]),
                  ),
                ),
            ]),
          ),
        const SizedBox(height: 13),
        SpaceInfoNote.text(Icons.person_add_alt_1_rounded, l.spaceGuestInfoNote),
      ],
    );
  }

  Widget _memberChip(Brightness b, String name, String? tag, Color bg, Color fg, {bool removable = true, VoidCallback? onRemove}) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 14),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Stack(clipBehavior: Clip.none, children: [
        Container(width: 52, height: 52, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: bg), child: Text(name.length <= 3 ? name : String.fromCharCode(name.runes.first), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: fg))),
        if (removable)
          PositionedDirectional(
            top: -2,
            start: 0,
            child: GestureDetector(onTap: onRemove, child: Container(width: 20, height: 20, alignment: Alignment.center, decoration: BoxDecoration(color: spaceMutedText(b), shape: BoxShape.circle), child: const Icon(Icons.close_rounded, size: 13, color: Colors.white))),
          ),
      ]),
      const SizedBox(height: 6),
      SizedBox(width: 56, child: Text(tag ?? name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: spaceMutedText(b)))),
    ]),
  );

  Future<void> _addGuestDialog(BuildContext context) async {
    final l = AppLocalizations.of(context);
    guestInput.clear();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.spaceGuestNameTitle),
        content: TextField(controller: guestInput, autofocus: true, decoration: InputDecoration(hintText: l.spaceGuestNameHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(l.rentCancel)),
          TextButton(onPressed: () => Navigator.pop(dialogContext, guestInput.text.trim()), child: Text(l.spaceAdd)),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) setState(() => guestNames.add(result));
  }

  void _next() {
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).spaceEnterName)));
      return;
    }
    setState(() => step = 1);
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final budgetValue = double.tryParse(budget.text.trim().replaceAll(',', ''));
      final space = await ref.read(spaceControllerProvider.notifier).createSpace(name: name.text, kind: kind, mode: mode, meName: 'أنت', memberNames: memberNames, guestNames: guestNames, startDate: startDate, endDate: endDate, budget: budgetValue);
      if (mounted) context.pushReplacement('/spaces/${space.id}');
    } catch (error) {
      if (mounted) showSpaceError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../people/presentation/people_controller.dart';
import '../domain/savings_circle.dart';
import 'savings_circle_controller.dart';
import 'savings_circles_screen.dart' show circleFrequencyLabel;
import '../../../l10n/app_localizations.dart';

/// إنشاء/تعديل جمعية: الإعدادات + الأعضاء بترتيب القبض (سحب لإعادة
/// الترتيب، أو «قرعة» عشوائية).
class SavingsCircleFormScreen extends ConsumerStatefulWidget {
  const SavingsCircleFormScreen({super.key, this.circleId});
  final String? circleId;

  @override
  ConsumerState<SavingsCircleFormScreen> createState() => _SavingsCircleFormScreenState();
}

class _SavingsCircleFormScreenState extends ConsumerState<SavingsCircleFormScreen> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  final _memberName = TextEditingController();
  CircleFrequency _frequency = CircleFrequency.monthly;
  DateTime _startDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  List<CircleMember> _members = [];
  bool _reminders = true;
  bool _saving = false;
  SavingsCircle? _existing;

  @override
  void initState() {
    super.initState();
    final existing = widget.circleId == null ? null : ref.read(savingsCircleControllerProvider.notifier).byId(widget.circleId!);
    _existing = existing;
    if (existing != null) {
      _name.text = existing.name;
      _amount.text = existing.contribution.toStringAsFixed(existing.contribution.truncateToDouble() == existing.contribution ? 0 : 2);
      _note.text = existing.note;
      _frequency = existing.frequency;
      _startDate = existing.startDate;
      _members = [...existing.members];
      _reminders = existing.reminders;
    }
  }

  bool _defaultsApplied = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_defaultsApplied) return;
    _defaultsApplied = true;
    if (_existing == null && _members.isEmpty) _members = [CircleMember(id: newId(), name: context.l10n.scMe, isMe: true)];
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    _memberName.dispose();
    super.dispose();
  }

  bool get _hasPayments => (_existing?.paid.isNotEmpty ?? false) || (_existing?.payoutsDone.isNotEmpty ?? false);

  void _addMember(String name, {String? phone, String? personId}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    setState(() => _members = [..._members, CircleMember(id: newId(), name: trimmed, phone: phone, personId: personId)]);
  }

  Future<void> _pickContact() async {
    try {
      final contact = await FlutterNativeContactPicker().selectPhoneNumber();
      if (contact == null) return;
      final number = contact.selectedPhoneNumber ?? contact.phoneNumbers?.firstOrNull;
      _addMember(contact.fullName ?? number ?? '', phone: number?.trim());
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.scContactsFailed)));
    }
  }

  Future<void> _pickFromPeople() async {
    final people = ref.read(peopleControllerProvider).valueOrNull ?? const [];
    final existingIds = _members.map((member) => member.personId).whereType<String>().toSet();
    final available = people.where((person) => !existingIds.contains(person.id)).toList();
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.scNoMorePeople)));
      return;
    }
    final picked = await showModalBottomSheet<List<int>>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final selected = <int>{};
        return StatefulBuilder(
          builder: (context, setSheetState) => SafeArea(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Flexible(
                child: ListView(shrinkWrap: true, children: [
                  for (final (index, person) in available.indexed)
                    CheckboxListTile(
                      value: selected.contains(index),
                      title: Text(person.name),
                      onChanged: (value) => setSheetState(() => value == true ? selected.add(index) : selected.remove(index)),
                    ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context, selected.toList()..sort()), child: Text(context.l10n.scAdd))),
              ),
            ]),
          ),
        );
      },
    );
    if (picked == null) return;
    for (final index in picked) {
      _addMember(available[index].name, personId: available[index].id);
    }
  }

  void _shuffle() {
    setState(() => _members = [..._members]..shuffle(Random.secure()));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.scShuffled)));
  }

  Future<void> _rename(int index) async {
    final controller = TextEditingController(text: _members[index].name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.scMemberName),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(context.l10n.scSave)),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return;
    setState(() => _members = [..._members]..[index] = _members[index].copyWith(name: name.trim()));
  }

  void _toggleMe(int index) {
    setState(() {
      final makeMe = !_members[index].isMe;
      _members = [for (final (i, member) in _members.indexed) member.copyWith(isMe: i == index ? makeMe : (makeMe ? false : member.isMe))];
    });
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    setState(() => _saving = true);
    try {
      final controller = ref.read(savingsCircleControllerProvider.notifier);
      if (_existing == null) {
        final id = await controller.create(name: _name.text, contribution: amount ?? 0, frequency: _frequency, startDate: _startDate, members: _members, note: _note.text, reminders: _reminders);
        if (mounted) context.pushReplacement('/circles/$id');
      } else {
        await controller.update(_existing!.copyWith(name: _name.text.trim(), contribution: amount ?? 0, frequency: _frequency, startDate: _startDate, members: _members, note: _note.text.trim(), reminders: _reminders));
        if (mounted) context.pop();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error is FormatException ? error.message : userFacingError(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.')) ?? 0;
    final muted = AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness));
    final preview = SavingsCircle(id: '', name: '', contribution: amount, frequency: _frequency, startDate: _startDate, members: _members);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(backgroundColor: AppTheme.screenBgOn(brightness), title: Text(_existing == null ? context.l10n.scNewCircle : context.l10n.scEditCircle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextField(controller: _name, textInputAction: TextInputAction.next, decoration: InputDecoration(labelText: context.l10n.scCircleName, hintText: context.l10n.scCircleNameHint)),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: context.l10n.scContribution),
            ),
            const SizedBox(height: 12),
            SegmentedButton<CircleFrequency>(
              segments: [for (final frequency in CircleFrequency.values) ButtonSegment(value: frequency, label: Text(circleFrequencyLabel(context.l10n, frequency)))],
              selected: {_frequency},
              onSelectionChanged: (value) => setState(() => _frequency = value.first),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(AppTheme.radiusInput),
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: _startDate, firstDate: DateTime(2015), lastDate: DateTime(2100));
                if (picked != null) setState(() => _startDate = picked);
              },
              child: InputDecorator(
                decoration: InputDecoration(labelText: context.l10n.scFirstRoundDate, suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18)),
                child: Text(formatDate(_startDate)),
              ),
            ),
            const SizedBox(height: 16),
            if (_members.length >= 2 && amount > 0)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
                child: Row(children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: AppTheme.brassOn(brightness)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(context.l10n.scFormSummary(_members.length, formatMoney(preview.pot), formatDate(preview.endDate)), style: AppTheme.labelStyle.copyWith(color: AppTheme.textPrimaryOn(brightness)))),
                ]),
              ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: Text(context.l10n.scMembersInOrder(_members.length), style: AppTheme.sectionStyle)),
              if (_members.length > 2) TextButton.icon(onPressed: _shuffle, icon: const Icon(Icons.casino_outlined, size: 18), label: Text(context.l10n.scDraw)),
            ]),
            Text(context.l10n.scReorderHint, style: muted),
            if (_hasPayments)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(context.l10n.scReorderWarning, style: muted.copyWith(color: AppTheme.negativeOn(brightness))),
              ),
            const SizedBox(height: 10),
            Material(
              color: AppTheme.cardBgOn(brightness),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
              child: ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: (oldIndex, newIndex) => setState(() {
                  final list = [..._members];
                  final member = list.removeAt(oldIndex);
                  list.insert(newIndex, member);
                  _members = list;
                }),
                children: [
                  for (final (index, member) in _members.indexed)
                    ListTile(
                      key: ValueKey(member.id),
                      onTap: () => _rename(index),
                      leading: CircleAvatar(
                        radius: 16,
                        backgroundColor: member.isMe ? AppTheme.positiveBgOn(brightness) : AppTheme.proBgOn(brightness),
                        child: Text('${index + 1}', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w700, color: member.isMe ? AppTheme.positiveOn(brightness) : AppTheme.brassOn(brightness))),
                      ),
                      title: Text(member.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
                      subtitle: Text('${formatDate(preview.roundDate(index))}${member.isMe ? ' · ${context.l10n.scMe}' : ''}${member.phone != null ? ' · ${member.phone}' : ''}', style: muted),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                          tooltip: context.l10n.scThisIsMe,
                          icon: Icon(member.isMe ? Icons.person_rounded : Icons.person_outline_rounded, color: member.isMe ? AppTheme.positiveOn(brightness) : AppTheme.textMutedOn(brightness)),
                          onPressed: () => _toggleMe(index),
                        ),
                        IconButton(
                          tooltip: context.l10n.scRemove,
                          icon: Icon(Icons.close_rounded, color: AppTheme.textMutedOn(brightness)),
                          onPressed: () => setState(() => _members = [..._members]..removeAt(index)),
                        ),
                        ReorderableDragStartListener(index: index, child: Padding(padding: const EdgeInsets.all(8), child: Icon(Icons.drag_indicator_rounded, color: AppTheme.textMutedOn(brightness)))),
                      ]),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _memberName,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (value) {
                    _addMember(value);
                    _memberName.clear();
                  },
                  decoration: InputDecoration(
                    hintText: context.l10n.scNewMemberHint,
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.add_circle_outline_rounded),
                      onPressed: () {
                        _addMember(_memberName.text);
                        _memberName.clear();
                      },
                    ),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              ActionChip(avatar: const Icon(Icons.contacts_outlined, size: 18), label: Text(context.l10n.scFromContacts), onPressed: _pickContact),
              ActionChip(avatar: const Icon(Icons.people_alt_outlined, size: 18), label: Text(context.l10n.scFromPeople), onPressed: _pickFromPeople),
            ]),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _reminders,
              onChanged: (value) => setState(() => _reminders = value),
              title: Text(context.l10n.scRemindMe),
            ),
            TextField(controller: _note, maxLines: 2, decoration: InputDecoration(labelText: context.l10n.scNotesOptional)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_existing == null ? context.l10n.scCreateAction : context.l10n.scSaveChanges),
            ),
          ],
        ),
      ),
    );
  }
}

/// اختصار للترجمات داخل هالملف.
extension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

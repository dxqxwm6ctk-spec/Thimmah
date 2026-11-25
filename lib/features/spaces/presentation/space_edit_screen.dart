import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';

/// تعديل اسم/تاريخ/ميزانية مساحة موجودة — نموذج مختصر، لا يعيد تكرار
/// معالج الإنشاء الكامل (النوع وطريقة العمل ثابتان بعد الإنشاء).
class SpaceEditScreen extends ConsumerStatefulWidget {
  const SpaceEditScreen({super.key, required this.spaceId});
  final String spaceId;
  @override
  ConsumerState<SpaceEditScreen> createState() => _SpaceEditScreenState();
}

class _SpaceEditScreenState extends ConsumerState<SpaceEditScreen> {
  final name = TextEditingController();
  final budget = TextEditingController();
  DateTime? startDate;
  DateTime? endDate;
  bool saving = false;
  bool _initialized = false;

  @override
  void dispose() {
    name.dispose();
    budget.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == widget.spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    if (!_initialized) {
      _initialized = true;
      name.text = space.name;
      budget.text = space.budget == null ? '' : space.budget!.toStringAsFixed(2);
      startDate = space.startDate;
      endDate = space.endDate;
    }
    return Scaffold(
      appBar: AppBar(leading: IconButton(icon: Icon(spaceBackArrow(context)), onPressed: () => context.pop()), title: Text(l.spaceEditTitle, style: AppTheme.titleStyle.copyWith(fontSize: 20))),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(22, 4, 22, 20), children: [
              SpaceFieldLabel(l.spaceName),
              TextField(controller: name),
              const SizedBox(height: 13),
              SpaceFieldLabel(l.spaceDate, optional: true),
              SpacePickerField(
                text: startDate == null ? l.rentOptional : (endDate == null ? spaceShortDate(startDate!) : '${spaceShortDate(startDate!)} – ${spaceShortDate(endDate!)}'),
                placeholder: startDate == null,
                leading: Icons.calendar_month_outlined,
                trailing: null,
                onTap: () async {
                  final range = await showDateRangePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100), initialDateRange: startDate == null ? null : DateTimeRange(start: startDate!, end: endDate ?? startDate!));
                  if (range != null) setState(() { startDate = range.start; endDate = range.end; });
                },
              ),
              const SizedBox(height: 13),
              SpaceFieldLabel(l.spaceBudget, optional: true),
              TextField(controller: budget, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(suffixText: spaceCurrency)),
            ]),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(22, 10, 22, 16), child: SpacePrimaryButton(label: l.spaceSaveShort, busy: saving, onPressed: () => _save(space))),
        ]),
      ),
    );
  }

  Future<void> _save(Space space) async {
    setState(() => saving = true);
    try {
      await ref.read(spaceControllerProvider.notifier).updateSpace(space.copyWith(name: name.text, startDate: startDate, endDate: endDate, budget: double.tryParse(budget.text.trim().replaceAll(',', '.')), clearBudget: budget.text.trim().isEmpty));
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) showSpaceError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/presentation/finance_controller.dart';
import '../domain/installment.dart';
import 'installment_controller.dart';
import 'installments_screen.dart' show installmentVisual;

/// جهات تقسيط شائعة كاختيار سريع — المستخدم بيقدر يكتب أي جهة.
const _providers = ['Tabby', 'Tamara', 'ValU', 'Souhoola', 'Klarna'];

class InstallmentFormScreen extends ConsumerStatefulWidget {
  const InstallmentFormScreen({super.key, this.installmentId});
  final String? installmentId;

  @override
  ConsumerState<InstallmentFormScreen> createState() => _InstallmentFormScreenState();
}

class _InstallmentFormScreenState extends ConsumerState<InstallmentFormScreen> {
  final _name = TextEditingController();
  final _provider = TextEditingController();
  final _amount = TextEditingController();
  final _total = TextEditingController(text: '12');
  final _paid = TextEditingController(text: '0');
  final _note = TextEditingController();
  DateTime _firstDue = DateTime.now();
  String? _accountId;
  bool _reminders = true;
  bool _saving = false;
  Installment? _existing;

  @override
  void initState() {
    super.initState();
    final existing = widget.installmentId == null ? null : ref.read(installmentControllerProvider.notifier).byId(widget.installmentId!);
    _existing = existing;
    if (existing != null) {
      _name.text = existing.name;
      _provider.text = existing.provider;
      _amount.text = existing.monthlyAmount.toStringAsFixed(existing.monthlyAmount.truncateToDouble() == existing.monthlyAmount ? 0 : 2);
      _total.text = '${existing.totalPayments}';
      _paid.text = '${existing.paidPayments}';
      _note.text = existing.note;
      _firstDue = existing.firstDueDate;
      _accountId = existing.accountId;
      _reminders = existing.reminders;
    }
  }

  @override
  void dispose() {
    for (final controller in [_name, _provider, _amount, _total, _paid, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? get _amountValue => double.tryParse(_amount.text.trim().replaceAll(',', '.'));
  int? get _totalValue => int.tryParse(_total.text.trim());
  int? get _paidValue => int.tryParse(_paid.text.trim());

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final amount = _amountValue;
    final total = _totalValue;
    final paid = _paidValue ?? 0;
    if (amount == null || total == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.pcInvalidAmount)));
      return;
    }
    setState(() => _saving = true);
    final controller = ref.read(installmentControllerProvider.notifier);
    try {
      if (_existing == null) {
        final id = await controller.create(name: _name.text, provider: _provider.text, monthlyAmount: amount, totalPayments: total, paidPayments: paid, firstDueDate: _firstDue, accountId: _accountId, note: _note.text, reminders: _reminders);
        if (mounted) context.pushReplacement('/installments/$id');
      } else {
        await controller.update(_existing!.copyWith(name: _name.text.trim(), provider: _provider.text.trim(), monthlyAmount: amount, totalPayments: total, paidPayments: paid, firstDueDate: _firstDue, accountId: _accountId, note: _note.text.trim(), reminders: _reminders));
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
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final accounts = ref.watch(financeControllerProvider).valueOrNull?.accounts.where((account) => account.active).toList() ?? const [];
    final amount = _amountValue ?? 0;
    final total = _totalValue ?? 0;
    final preview = Installment(id: '', name: _name.text, provider: _provider.text, monthlyAmount: amount, totalPayments: total.clamp(1, 600), paidPayments: (_paidValue ?? 0).clamp(0, total.clamp(1, 600)), firstDueDate: _firstDue);
    final visual = installmentVisual(preview, brightness);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(backgroundColor: AppTheme.screenBgOn(brightness), title: Text(_existing == null ? l10n.instAdd : l10n.instEdit)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.instWhatFor,
                hintText: l10n.instWhatForHint,
                prefixIcon: Padding(padding: const EdgeInsets.all(8), child: Container(decoration: BoxDecoration(color: visual.background, borderRadius: BorderRadius.circular(9)), child: Icon(visual.icon, size: 18, color: visual.color))),
              ),
            ),
            const SizedBox(height: 12),
            TextField(controller: _provider, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l10n.instProvider, hintText: l10n.instProviderHint)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, children: [
              for (final provider in _providers)
                ChoiceChip(
                  label: Text(provider),
                  selected: _provider.text.trim().toLowerCase() == provider.toLowerCase(),
                  onSelected: (_) => setState(() => _provider.text = provider),
                ),
            ]),
            const SizedBox(height: 12),
            TextField(controller: _amount, onChanged: (_) => setState(() {}), keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.instMonthlyAmount)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(controller: _total, onChanged: (_) => setState(() {}), keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l10n.instTotalPayments))),
              const SizedBox(width: 12),
              Expanded(child: TextField(controller: _paid, onChanged: (_) => setState(() {}), keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l10n.instAlreadyPaid))),
            ]),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: _firstDue, firstDate: DateTime(2010), lastDate: DateTime(2100));
                if (picked != null) setState(() => _firstDue = picked);
              },
              child: InputDecorator(decoration: InputDecoration(labelText: l10n.instFirstPayment, suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18)), child: Text(formatDate(_firstDue))),
            ),
            if (amount > 0 && total > 0) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppTheme.neutralBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
                child: Row(children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: AppTheme.neutralOn(brightness)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.instFormSummary(formatMoney(preview.totalAmount), formatMoney(preview.remainingAmount), formatDate(preview.endDate)), style: AppTheme.labelStyle.copyWith(color: AppTheme.textPrimaryOn(brightness)))),
                ]),
              ),
            ],
            if (accounts.isNotEmpty) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: accounts.any((account) => account.id == _accountId) ? _accountId : null,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.instPaysFrom),
                items: [
                  DropdownMenuItem<String?>(value: null, child: Text(l10n.instNoAccount)),
                  for (final account in accounts) DropdownMenuItem<String?>(value: account.id, child: Text(account.name)),
                ],
                onChanged: (value) => setState(() => _accountId = value),
              ),
            ],
            SwitchListTile(contentPadding: EdgeInsets.zero, value: _reminders, onChanged: (value) => setState(() => _reminders = value), title: Text(l10n.instRemindMe)),
            TextField(controller: _note, maxLines: 2, decoration: InputDecoration(labelText: l10n.scNotesOptional)),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_existing == null ? l10n.instAdd : l10n.scSaveChanges),
            ),
          ],
        ),
      ),
    );
  }
}

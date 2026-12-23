import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/entitlement/feature_gate.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/domain/smart_categorization.dart';
import '../../finance/presentation/finance_controller.dart';
import '../data/payment_capture_channel.dart';
import '../domain/captured_payment.dart';
import '../domain/payment_message_parser.dart';
import 'payment_capture_controller.dart';
import '../../../l10n/app_localizations.dart';

/// صندوق «رسائل الدفع» — العمليات اللي اكتشفناها من رسائل البنك وتنتظر
/// تأكيد. ما في شي بينسجّل بالمال قبل ما المستخدم يضغط «سجّل».
class CapturedPaymentsScreen extends ConsumerStatefulWidget {
  const CapturedPaymentsScreen({super.key});

  @override
  ConsumerState<CapturedPaymentsScreen> createState() => _CapturedPaymentsScreenState();
}

class _CapturedPaymentsScreenState extends ConsumerState<CapturedPaymentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(paymentCaptureControllerProvider.notifier).refresh());
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final capture = ref.watch(paymentCaptureControllerProvider);
    final finance = ref.watch(financeControllerProvider).valueOrNull;
    final allowed = ref.watch(autoCaptureAllowedProvider);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: Text(context.l10n.paymentMessages),
        actions: [
          IconButton(icon: const Icon(Icons.content_paste_rounded), tooltip: context.l10n.pcPasteTooltip, onPressed: () => _pasteMessage(context)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(paymentCaptureControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (capture.pending.isEmpty) ...[
              _CaptureHero(access: capture.access, bankApps: capture.bankApps, allowed: allowed == true),
              const SizedBox(height: 14),
            ],
            if (allowed == true)
              _SetupCard(access: capture.access, expanded: capture.pending.isEmpty, bankApps: capture.bankApps)
            else if (allowed == false) ...[
              const LockedFeatureCard(feature: PremiumFeature.autoCapture),
              const SizedBox(height: 10),
              // المجاني: نفس الصندوق والتحليل، بس اللصق يدوي.
              OutlinedButton.icon(onPressed: () => _pasteMessage(context), icon: const Icon(Icons.content_paste_rounded, size: 18), label: Text(context.l10n.pcPasteFree)),
            ],
            const SizedBox(height: 18),
            if (capture.pending.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(children: [
                  Icon(Icons.mark_chat_read_outlined, size: 40, color: AppTheme.textMutedOn(brightness)),
                  const SizedBox(height: 10),
                  Text(context.l10n.pcEmptyTitle, style: AppTheme.sectionStyle),
                  const SizedBox(height: 4),
                  Text(allowed == false ? context.l10n.pcEmptyBodyFree : context.l10n.pcEmptyBody, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                ]),
              )
            else ...[
              Text(context.l10n.pcPendingCount(capture.pending.length), style: AppTheme.sectionStyle),
              const SizedBox(height: 10),
              for (final payment in capture.pending)
                _PaymentCard(
                  payment: payment,
                  matchedBill: finance == null ? null : matchUnpaidBill(payment, finance.bills),
                  onConfirm: () => _openConfirm(context, payment),
                  onDismiss: () => ref.read(paymentCaptureControllerProvider.notifier).dismiss(payment),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pasteMessage(BuildContext context) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.pcPasteTitle),
        content: TextField(controller: controller, autofocus: true, minLines: 3, maxLines: 8, decoration: InputDecoration(hintText: context.l10n.pcPasteHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(context.l10n.pcAnalyze)),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.trim().isEmpty) return;
    final added = await ref.read(paymentCaptureControllerProvider.notifier).ingest([RawPaymentMessage(text: text, receivedAt: DateTime.now())]);
    if (!context.mounted) return;
    if (added == 0) {
      final parsed = parsePaymentMessage(text);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(parsed == null ? context.l10n.pcNoPaymentFound : context.l10n.pcAlreadyAdded)));
    }
  }

  Future<void> _openConfirm(BuildContext context, CapturedPayment payment) async {
    final finance = ref.read(financeControllerProvider).valueOrNull;
    if (finance == null) return;
    if (finance.accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.pcAddAccountFirst)));
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) {
        final bill = matchUnpaidBill(payment, finance.bills);
        return _ConfirmSheet(payment: payment, finance: finance, initialNote: bill != null ? context.l10n.pcBillNote(bill.name) : payment.title);
      },
    );
  }
}

class _SetupCard extends ConsumerWidget {
  const _SetupCard({required this.access, required this.expanded, required this.bankApps});
  final CaptureAccess access;
  final bool expanded;
  final bool bankApps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final (icon, title, color, bg) = switch (access) {
      CaptureAccess.granted => (Icons.check_circle_rounded, context.l10n.pcStatusGranted, AppTheme.positiveOn(brightness), AppTheme.positiveBgOn(brightness)),
      CaptureAccess.notGranted => (Icons.notifications_off_outlined, context.l10n.pcStatusNotGranted, AppTheme.brassOn(brightness), AppTheme.proBgOn(brightness)),
      CaptureAccess.shortcuts => (Icons.auto_awesome_rounded, context.l10n.pcStatusShortcuts, AppTheme.neutralOn(brightness), AppTheme.neutralBgOn(brightness)),
      CaptureAccess.unsupported => (Icons.info_outline_rounded, context.l10n.pcStatusUnsupported, AppTheme.textMutedOn(brightness), AppTheme.neutralBgOn(brightness)),
    };
    // Material لا Container ملوّن: البطاقة فيها SwitchListTile، وهاد بيرسم
    // خلفيته وتموّج اللمس على أقرب Material — Container ملوّن بيخفيهم
    // وبيرمي تحذير «ListTile background color or ink splashes may be invisible».
    return Material(
      color: AppTheme.cardBgOn(brightness),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
      child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Icon(icon, size: 19, color: color)),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 10),
        ..._body(context, ref, brightness),
        const SizedBox(height: 12),
        Row(children: [
          Icon(Icons.lock_outline, size: 14, color: AppTheme.textMutedOn(brightness)),
          const SizedBox(width: 6),
          Expanded(child: Text(context.l10n.pcPrivacy, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness)))),
        ]),
      ]),
      ),
    );
  }

  List<Widget> _body(BuildContext context, WidgetRef ref, Brightness brightness) {
    final muted = AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness), height: 1.5);
    switch (access) {
      case CaptureAccess.granted:
        return [
          Text(context.l10n.pcGrantedBody, style: muted),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: bankApps,
            onChanged: (value) => ref.read(paymentCaptureControllerProvider.notifier).setBankApps(value),
            title: Text(context.l10n.pcBankAppsToggle, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
            subtitle: Text(context.l10n.pcBankAppsHint, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
          ),
        ];
      case CaptureAccess.notGranted:
        return [
          Text(context.l10n.pcNotGrantedBody, style: muted),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.settings_outlined, size: 18),
              label: Text(context.l10n.pcEnableInSettings),
              onPressed: () => ref.read(paymentCaptureControllerProvider.notifier).openAccessSettings(),
            ),
          ),
        ];
      case CaptureAccess.shortcuts:
        if (!expanded) {
          return [
            Text(context.l10n.pcShortcutsCollapsed, style: muted),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(context.l10n.pcGuideCta),
                onPressed: () => context.push('/captures/setup-guide'),
              ),
            ),
          ];
        }
        return [
          Text(context.l10n.pcShortcutsIntro, style: muted),
          const SizedBox(height: 10),
          // الخطوات صارت بدليل مصوّر بشاشة لحالها — أوضح بكثير من نص.
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: Text(context.l10n.pcGuideCta),
              onPressed: () => context.push('/captures/setup-guide'),
            ),
          ),
          const SizedBox(height: 10),
          Text(context.l10n.pcShortcutsFooter, style: muted.copyWith(fontSize: 12)),
          const SizedBox(height: 14),
          // أتمتة «المعاملة» (iOS 17+) بتعطي المبلغ والتاجر مباشرة لأي دفعة Apple Pay.
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.neutralBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusInput)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.wallet_rounded, size: 18, color: AppTheme.neutralOn(brightness)),
                const SizedBox(width: 8),
                Expanded(child: Text(context.l10n.pcApplePayTitle, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700))),
              ]),
              const SizedBox(height: 6),
              Text(context.l10n.pcGuideApplePayShort, style: muted.copyWith(fontSize: 12.5)),
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(context.l10n.pcGuideApplePayCta),
                  onPressed: () => context.push('/captures/setup-guide?flow=applePay'),
                ),
              ),
            ]),
          ),
        ];
      case CaptureAccess.unsupported:
        return [Text(context.l10n.pcUnsupportedBody, style: muted)];
    }
  }
}

class _PaymentCard extends StatefulWidget {
  const _PaymentCard({required this.payment, required this.matchedBill, required this.onConfirm, required this.onDismiss});
  final CapturedPayment payment;
  final Bill? matchedBill;
  final VoidCallback onConfirm;
  final VoidCallback onDismiss;

  @override
  State<_PaymentCard> createState() => _PaymentCardState();
}

class _PaymentCardState extends State<_PaymentCard> {
  bool _showRaw = false;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final payment = widget.payment;
    final isExpense = payment.direction == PaymentDirection.expense;
    final amountColor = isExpense ? AppTheme.negativeOn(brightness) : AppTheme.positiveOn(brightness);
    final time = TimeOfDay.fromDateTime(payment.receivedAt).format(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBgOn(brightness),
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppTheme.cardBorderOn(brightness)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(payment.title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('${formatDate(payment.receivedAt)} · $time${payment.sender != null && payment.merchant != null ? ' · ${payment.sender}' : ''}', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
            ]),
          ),
          const SizedBox(width: 10),
          Text(
            '${isExpense ? '−' : '+'}${payment.amount.toStringAsFixed(payment.amount.truncateToDouble() == payment.amount ? 0 : 2)}${payment.currency != null ? ' ${payment.currency}' : ''}',
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: amountColor, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ]),
        if (widget.matchedBill != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.receipt_long_outlined, size: 14, color: AppTheme.brassOn(brightness)),
              const SizedBox(width: 6),
              Flexible(child: Text(context.l10n.pcMatchesBill(widget.matchedBill!.name), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.brassOn(brightness)), overflow: TextOverflow.ellipsis)),
            ]),
          ),
        ],
        InkWell(
          onTap: () => setState(() => _showRaw = !_showRaw),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              payment.rawText,
              maxLines: _showRaw ? null : 2,
              overflow: _showRaw ? null : TextOverflow.ellipsis,
              style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness), height: 1.45),
            ),
          ),
        ),
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: widget.onDismiss, child: Text(context.l10n.pcDismiss))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton(onPressed: widget.onConfirm, child: Text(context.l10n.pcRecord))),
        ]),
      ]),
    );
  }
}

class _ConfirmSheet extends ConsumerStatefulWidget {
  const _ConfirmSheet({required this.payment, required this.finance, required this.initialNote});
  final CapturedPayment payment;
  final FinanceSnapshot finance;
  final String initialNote;

  @override
  ConsumerState<_ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends ConsumerState<_ConfirmSheet> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late FinanceTransactionType _type;
  late String _accountId;
  String? _categoryId;
  String? _billId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final payment = widget.payment;
    final finance = widget.finance;
    _amount = TextEditingController(text: payment.amount.toStringAsFixed(payment.amount.truncateToDouble() == payment.amount ? 0 : 2));
    _type = payment.direction == PaymentDirection.income ? FinanceTransactionType.income : FinanceTransactionType.expense;
    final bill = matchUnpaidBill(payment, finance.bills);
    _billId = bill?.id;
    _accountId = (bill != null && finance.accounts.any((item) => item.id == bill.accountId)) ? bill.accountId : finance.accounts.first.id;
    // النص جاهز من الشاشة الأم — الترجمة ما بتنقرأ بـinitState.
    _note = TextEditingController(text: widget.initialNote);
    _categoryId = bill?.categoryId ?? suggestCategoryFor(note: _note.text, type: _type, history: finance.transactions);
    if (!_categories.any((item) => item.id == _categoryId)) _categoryId = null;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  List<FinanceCategory> get _categories => widget.finance.categories
      .where((item) => item.active && (item.type == FinanceCategoryType.both || item.type == (_type == FinanceTransactionType.income ? FinanceCategoryType.income : FinanceCategoryType.expense)))
      .toList();

  List<Bill> get _unpaidBills => widget.finance.bills.where((item) => !item.paid).toList();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final categories = _categories;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(context.l10n.pcConfirmTitle, style: AppTheme.sectionStyle),
          const SizedBox(height: 14),
          SegmentedButton<FinanceTransactionType>(
            segments: [
              ButtonSegment(value: FinanceTransactionType.expense, label: Text(context.l10n.calendarExpenseLabel)),
              ButtonSegment(value: FinanceTransactionType.income, label: Text(context.l10n.calendarIncomeLabel)),
            ],
            selected: {_type},
            onSelectionChanged: (value) => setState(() {
              _type = value.first;
              if (_type == FinanceTransactionType.income) _billId = null;
              if (!_categories.any((item) => item.id == _categoryId)) _categoryId = null;
            }),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: context.l10n.pcAmount, suffixText: widget.payment.currency),
          ),
          const SizedBox(height: 12),
          TextField(controller: _note, decoration: InputDecoration(labelText: context.l10n.pcDescription)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _accountId,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l10n.commonAccount),
            items: [for (final account in widget.finance.accounts.where((item) => item.active || item.id == _accountId)) DropdownMenuItem(value: account.id, child: Text(account.name))],
            onChanged: (value) => setState(() => _accountId = value ?? _accountId),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('category-$_type'),
            initialValue: _categoryId,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l10n.commonCategory),
            items: [for (final category in categories) DropdownMenuItem(value: category.id, child: Text(category.name))],
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          if (_type == FinanceTransactionType.expense && _unpaidBills.isNotEmpty) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _billId,
              isExpanded: true,
              decoration: InputDecoration(labelText: context.l10n.pcPayBillOptional),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(context.l10n.pcNoBill)),
                for (final bill in _unpaidBills) DropdownMenuItem<String?>(value: bill.id, child: Text('${bill.name} · ${formatMoney(bill.amount)}', overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (value) => setState(() {
                _billId = value;
                final bill = _unpaidBills.where((item) => item.id == value).firstOrNull;
                if (bill != null) {
                  _note.text = context.l10n.pcBillNote(bill.name);
                  if (categories.any((item) => item.id == bill.categoryId)) _categoryId = bill.categoryId;
                }
              }),
            ),
            if (_billId != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(context.l10n.pcBillWillBePaid, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
              ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(context.l10n.pcRecordInMoney),
          ),
        ]),
      ),
    );
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.pcInvalidAmount)));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(paymentCaptureControllerProvider.notifier).confirm(
        widget.payment,
        amount: amount,
        type: _type,
        accountId: _accountId,
        // تصنيف فاضي بيخلّي FinanceController يحطه تحت «Other».
        categoryId: _categoryId ?? '',
        note: _note.text,
        billId: _type == FinanceTransactionType.expense ? _billId : null,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_billId != null ? context.l10n.pcRecordedBillPaid : context.l10n.pcRecorded)));
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }
}

/// اختصار للترجمات داخل هالملف.
extension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// رأس الشاشة لما الصندوق فاضي: الفكرة بسطر، والمصادر اللي بنلتقط منها.
class _CaptureHero extends StatelessWidget {
  const _CaptureHero({required this.access, required this.bankApps, required this.allowed});
  final CaptureAccess access;
  final bool bankApps;
  final bool allowed;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final heroText = AppTheme.heroOnSurfaceOn(brightness);
    final heroMuted = AppTheme.heroMutedOn(brightness);
    final brass = AppTheme.brassOn(brightness);
    final isIos = access == CaptureAccess.shortcuts;
    final sources = <(IconData, String, bool)>[
      (Icons.sms_outlined, context.l10n.pcSourceSms, allowed && (access == CaptureAccess.granted || isIos)),
      if (!isIos) (Icons.account_balance_outlined, context.l10n.pcSourceBankApps, allowed && access == CaptureAccess.granted && bankApps),
      if (isIos) (Icons.wallet_rounded, context.l10n.pcSourceApplePay, allowed),
      (Icons.content_paste_rounded, context.l10n.pcSourcePaste, true),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.l10n.pcHeroEyebrow, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: brass)),
        const SizedBox(height: 8),
        Text(context.l10n.pcHeroLine1, style: AppTheme.titleStyle.copyWith(fontSize: 26, height: 1.15, color: heroText)),
        Text(context.l10n.pcHeroLine2, style: AppTheme.titleStyle.copyWith(fontSize: 26, height: 1.15, color: brass)),
        const SizedBox(height: 8),
        Text(context.l10n.pcHeroBody, style: AppTheme.labelStyle.copyWith(color: heroMuted, height: 1.5)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (icon, label, on) in sources)
            Container(
              padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
              decoration: BoxDecoration(
                color: on ? heroText.withValues(alpha: .1) : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                border: Border.all(color: heroMuted.withValues(alpha: on ? .25 : .4)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(on ? Icons.check_circle_rounded : icon, size: 15, color: on ? AppTheme.positiveOn(brightness) : heroMuted),
                const SizedBox(width: 6),
                Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600, color: on ? heroText : heroMuted)),
              ]),
            ),
        ]),
      ]),
    );
  }
}

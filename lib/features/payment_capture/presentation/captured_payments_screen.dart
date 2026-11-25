import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: const Text('رسائل الدفع'),
        actions: [
          IconButton(icon: const Icon(Icons.content_paste_rounded), tooltip: 'لصق رسالة', onPressed: () => _pasteMessage(context)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(paymentCaptureControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _SetupCard(access: capture.access, expanded: capture.pending.isEmpty),
            const SizedBox(height: 18),
            if (capture.pending.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(children: [
                  Icon(Icons.mark_chat_read_outlined, size: 40, color: AppTheme.textMutedOn(brightness)),
                  const SizedBox(height: 10),
                  Text('ما في عمليات جديدة', style: AppTheme.sectionStyle),
                  const SizedBox(height: 4),
                  Text('لما توصلك رسالة دفع من البنك رح تظهر هون لتأكّدها.', textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                ]),
              )
            else ...[
              Text('بانتظار التأكيد (${capture.pending.length})', style: AppTheme.sectionStyle),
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
        title: const Text('لصق رسالة من البنك'),
        content: TextField(controller: controller, autofocus: true, minLines: 3, maxLines: 8, decoration: const InputDecoration(hintText: 'تم خصم 25.500 د.أ من بطاقتك لدى …')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('تحليل')),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.trim().isEmpty) return;
    final added = await ref.read(paymentCaptureControllerProvider.notifier).ingest([RawPaymentMessage(text: text, receivedAt: DateTime.now())]);
    if (!context.mounted) return;
    if (added == 0) {
      final parsed = parsePaymentMessage(text);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(parsed == null ? 'ما قدرنا نلاقي عملية دفع واضحة بهالرسالة' : 'هالرسالة انضافت قبل هيك')));
    }
  }

  Future<void> _openConfirm(BuildContext context, CapturedPayment payment) async {
    final finance = ref.read(financeControllerProvider).valueOrNull;
    if (finance == null) return;
    if (finance.accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أضف حساباً أولاً من شاشة المال')));
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ConfirmSheet(payment: payment, finance: finance),
    );
  }
}

class _SetupCard extends ConsumerWidget {
  const _SetupCard({required this.access, required this.expanded});
  final CaptureAccess access;
  final bool expanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final (icon, title, color, bg) = switch (access) {
      CaptureAccess.granted => (Icons.check_circle_rounded, 'الالتقاط التلقائي مفعّل', AppTheme.positiveOn(brightness), AppTheme.positiveBgOn(brightness)),
      CaptureAccess.notGranted => (Icons.notifications_off_outlined, 'الالتقاط التلقائي غير مفعّل', AppTheme.brassOn(brightness), AppTheme.proBgOn(brightness)),
      CaptureAccess.shortcuts => (Icons.auto_awesome_rounded, 'الالتقاط عبر الاختصارات', AppTheme.neutralOn(brightness), AppTheme.neutralBgOn(brightness)),
      CaptureAccess.unsupported => (Icons.info_outline_rounded, 'الالتقاط التلقائي غير متاح هنا', AppTheme.textMutedOn(brightness), AppTheme.neutralBgOn(brightness)),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBgOn(brightness),
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppTheme.cardBorderOn(brightness)),
      ),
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
          Expanded(child: Text('الرسائل تُقرأ على جهازك فقط ولا تُرفع لأي خادم.', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness)))),
        ]),
      ]),
    );
  }

  List<Widget> _body(BuildContext context, WidgetRef ref, Brightness brightness) {
    final muted = AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness), height: 1.5);
    switch (access) {
      case CaptureAccess.granted:
        return [Text('أي رسالة دفع من البنك بتوصل لهاتفك رح تظهر هون، ومعها إشعار لتأكيدها.', style: muted)];
      case CaptureAccess.notGranted:
        return [
          Text('اسمح لذمّتي بقراءة إشعارات تطبيق الرسائل حتى نلتقط رسائل البنك أول ما توصل. منقرأ بس الرسائل اللي فيها مبلغ وكلمات دفع، والباقي ما بينحفظ.', style: muted),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.settings_outlined, size: 18),
              label: const Text('فعّل من الإعدادات'),
              onPressed: () => ref.read(paymentCaptureControllerProvider.notifier).openAccessSettings(),
            ),
          ),
        ];
      case CaptureAccess.shortcuts:
        if (!expanded) return [Text('أتمتة الاختصارات بتبعتلنا رسائل البنك تلقائياً.', style: muted)];
        return [
          Text('iPhone ما بيسمح للتطبيقات تقرأ الرسائل، بس فيك تخلّي تطبيق «الاختصارات» يبعتها لذمّتي تلقائياً (مرة وحدة بس):', style: muted),
          const SizedBox(height: 10),
          for (final (index, step) in const [
            'افتح تطبيق «الاختصارات» ← «الأتمتة» ← «أتمتة جديدة».',
            'اختر «رسالة»، وبخانة «تحتوي على» اكتب كلمة بتتكرر برسائل البنك (مثلاً: خصم أو شراء)، أو اختر المرسل.',
            'اختر «تشغيل فوراً».',
            'أضف إجراء «سجّل رسالة دفع» من ذمّتي، وخلّي «الرسالة» = «مدخل الاختصار».',
          ].indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${index + 1}.', style: muted.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(width: 6),
                Expanded(child: Text(step, style: muted)),
              ]),
            ),
          Text('كرّر الأتمتة لكل كلمة أو بنك بدك ياه. يحتاج iOS 17 أو أحدث للتشغيل بلا تأكيد.', style: muted.copyWith(fontSize: 12)),
        ];
      case CaptureAccess.unsupported:
        return [Text('الالتقاط التلقائي متاح على Android وiPhone (iOS 16+). فيك تلصق نص رسالة البنك يدوياً من الزر فوق.', style: muted)];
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
              Flexible(child: Text('تطابق فاتورة: ${widget.matchedBill!.name}', style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.brassOn(brightness)), overflow: TextOverflow.ellipsis)),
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
          Expanded(child: OutlinedButton(onPressed: widget.onDismiss, child: const Text('تجاهل'))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton(onPressed: widget.onConfirm, child: const Text('سجّل'))),
        ]),
      ]),
    );
  }
}

class _ConfirmSheet extends ConsumerStatefulWidget {
  const _ConfirmSheet({required this.payment, required this.finance});
  final CapturedPayment payment;
  final FinanceSnapshot finance;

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
    _note = TextEditingController(text: bill != null ? 'فاتورة: ${bill.name}' : payment.title);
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
          Text('تأكيد العملية', style: AppTheme.sectionStyle),
          const SizedBox(height: 14),
          SegmentedButton<FinanceTransactionType>(
            segments: const [
              ButtonSegment(value: FinanceTransactionType.expense, label: Text('مصروف')),
              ButtonSegment(value: FinanceTransactionType.income, label: Text('دخل')),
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
            decoration: InputDecoration(labelText: 'المبلغ', suffixText: widget.payment.currency),
          ),
          const SizedBox(height: 12),
          TextField(controller: _note, decoration: const InputDecoration(labelText: 'الوصف')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _accountId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'الحساب'),
            items: [for (final account in widget.finance.accounts.where((item) => item.active || item.id == _accountId)) DropdownMenuItem(value: account.id, child: Text(account.name))],
            onChanged: (value) => setState(() => _accountId = value ?? _accountId),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('category-$_type'),
            initialValue: _categoryId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'التصنيف'),
            items: [for (final category in categories) DropdownMenuItem(value: category.id, child: Text(category.name))],
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          if (_type == FinanceTransactionType.expense && _unpaidBills.isNotEmpty) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _billId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'تسديد فاتورة (اختياري)'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('بدون فاتورة')),
                for (final bill in _unpaidBills) DropdownMenuItem<String?>(value: bill.id, child: Text('${bill.name} · ${formatMoney(bill.amount)}', overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (value) => setState(() {
                _billId = value;
                final bill = _unpaidBills.where((item) => item.id == value).firstOrNull;
                if (bill != null) {
                  _note.text = 'فاتورة: ${bill.name}';
                  if (categories.any((item) => item.id == bill.categoryId)) _categoryId = bill.categoryId;
                }
              }),
            ),
            if (_billId != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('رح تتعلّم الفاتورة مدفوعة.', style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
              ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('سجّل بالمال'),
          ),
        ]),
      ),
    );
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخل مبلغاً صحيحاً أكبر من صفر')));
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_billId != null ? 'تم التسجيل وتعليم الفاتورة مدفوعة' : 'تم تسجيل العملية')));
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }
}

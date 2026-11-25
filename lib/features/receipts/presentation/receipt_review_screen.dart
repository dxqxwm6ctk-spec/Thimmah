import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/domain/smart_categorization.dart';
import '../../finance/presentation/finance_controller.dart';
import '../domain/receipt_text_parser.dart';
import 'receipt_controller.dart';

/// شاشة "نقرأ الفاتورة…" — تشغّل OCR فعلياً على الصورة الملتقطة وتنتقل
/// تلقائياً للمراجعة عند الانتهاء (نجاحاً أو فشلاً — الفشل بيروح بنفس
/// مسار الإدخال اليدوي، بلا شاشة خطأ منفصلة).
class ReceiptProcessingScreen extends StatefulWidget {
  const ReceiptProcessingScreen({
    super.key,
    required this.imageFile,
    this.transactionId,
  });
  final File imageFile;
  final String? transactionId;

  @override
  State<ReceiptProcessingScreen> createState() =>
      _ReceiptProcessingScreenState();
}

class _ReceiptProcessingScreenState extends State<ReceiptProcessingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweepController;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _sweepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _runOcr();
  }

  Future<void> _runOcr() async {
    ParsedReceipt parsed = const ParsedReceipt();
    try {
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final result = await recognizer.processImage(
        InputImage.fromFile(widget.imageFile),
      );
      await recognizer.close();
      parsed = parseReceiptText(result.text);
    } catch (_) {
      // فشل القراءة الضوئية يُعامل متل الإدخال اليدوي — نكمل بحقول فاضية.
      parsed = const ParsedReceipt();
    }
    _goToReview(parsed);
  }

  void _goToReview(ParsedReceipt parsed) {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ReceiptReviewScreen(
          imageFile: widget.imageFile,
          parsed: parsed,
          transactionId: widget.transactionId,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _sweepController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0D0C0A),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _silhouette(),
              const SizedBox(height: 28),
              const Text(
                'نقرأ الفاتورة…',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'نستخرج التاجر، والتاريخ، والمجموع، والبنود.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 13),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, color: Colors.white70, size: 15),
                    SizedBox(width: 6),
                    Text(
                      'تتم القراءة على جهازك. الصورة لا تغادره.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              TextButton(
                onPressed: () => _goToReview(const ParsedReceipt()),
                child: const Text(
                  'إدخال يدوي بدلاً من ذلك',
                  style: TextStyle(
                    color: AppTheme.darkBrass,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _silhouette() => SizedBox(
    width: 160,
    height: 210,
    child: Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1B17),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF332D24)),
          ),
        ),
        AnimatedBuilder(
          animation: _sweepController,
          builder: (context, child) => Positioned(
            top: 8 + _sweepController.value * 190,
            left: 8,
            right: 8,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: AppTheme.darkBrass,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.darkBrass.withValues(alpha: 0.6),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// شاشة "راجع القراءة" — تعديل الحقول المستخرجة وحفظها مباشرة كعملية
/// مصروف مع إرفاق صورة الفاتورة. بلا شاشة تأكيد وسيطة.
class ReceiptReviewScreen extends ConsumerStatefulWidget {
  const ReceiptReviewScreen({
    super.key,
    required this.imageFile,
    required this.parsed,
    this.transactionId,
  });
  final File imageFile;
  final ParsedReceipt parsed;

  /// لو انفتحت الشاشة لإضافة صفحة ثانية لعملية موجودة، منتخطى الحفظ
  /// كعملية جديدة ومنربط الفاتورة الجديدة بنفس المعرّف.
  final String? transactionId;

  @override
  ConsumerState<ReceiptReviewScreen> createState() =>
      _ReceiptReviewScreenState();
}

class _ReceiptReviewScreenState extends ConsumerState<ReceiptReviewScreen> {
  late final TextEditingController _merchant;
  late final TextEditingController _total;
  late final TextEditingController _tax;
  late DateTime _date;
  String? _categoryId;
  String? _suggestedCategoryId;
  bool _saving = false;
  int _fileSizeBytes = 0;

  @override
  void initState() {
    super.initState();
    _merchant = TextEditingController(text: widget.parsed.merchantName ?? '');
    _total = TextEditingController(
      text: widget.parsed.total != null
          ? widget.parsed.total!.toStringAsFixed(2)
          : '',
    );
    _tax = TextEditingController();
    _date = widget.parsed.date ?? DateTime.now();
    widget.imageFile.length().then((value) {
      if (mounted) setState(() => _fileSizeBytes = value);
    });
  }

  @override
  void dispose() {
    _merchant.dispose();
    _total.dispose();
    _tax.dispose();
    super.dispose();
  }

  int get _fieldsRead {
    var count = 0;
    if (_merchant.text.trim().isNotEmpty) count++;
    if (_total.text.trim().isNotEmpty) count++;
    count++; // التاريخ دايماً معبّأ (افتراضي اليوم لو ما انقرأ).
    if (_tax.text.trim().isNotEmpty) count++;
    if (_categoryId != null) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final finance = ref.watch(financeControllerProvider).valueOrNull;
    final categories =
        finance?.categories
            .where(
              (item) => item.active && item.type != FinanceCategoryType.income,
            )
            .toList() ??
        const <FinanceCategory>[];

    // اقتراح الفئة مرة واحدة بناءً على اسم التاجر — نفس منطق `suggestCategoryFor`
    // المستعمل بشاشة إضافة العملية العادية، بس هون الملاحظة هي اسم التاجر.
    if (_categoryId == null &&
        finance != null &&
        _merchant.text.trim().isNotEmpty) {
      final suggestion = suggestCategoryFor(
        note: _merchant.text,
        type: FinanceTransactionType.expense,
        history: finance.transactions,
      );
      if (suggestion != null &&
          categories.any((item) => item.id == suggestion)) {
        _categoryId = suggestion;
        _suggestedCategoryId = suggestion;
      }
    }

    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('راجع القراءة'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إعادة التصوير'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _sourceCard(brightness),
            const SizedBox(height: 18),
            _merchantAndDate(brightness),
            const SizedBox(height: 14),
            _totalField(brightness),
            const SizedBox(height: 14),
            _taxField(brightness),
            const SizedBox(height: 14),
            _categoryField(brightness, categories),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : () => _save(context, finance),
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('حفظ المصروف وإرفاق الصورة'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sourceCard(Brightness brightness) {
    final sizeMb = _fileSizeBytes / (1024 * 1024);
    final readCount = _fieldsRead;
    final good = readCount >= 4;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBgOn(brightness),
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        border: Border.all(color: AppTheme.cardBorderOn(brightness)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              widget.imageFile,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'فاتورة مقروءة',
                  style: AppTheme.bodyStyle.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'صفحة واحدة · ${sizeMb.toStringAsFixed(1)} ميغابايت',
                  style: AppTheme.labelStyle.copyWith(
                    color: AppTheme.textMutedOn(brightness),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: good
                  ? AppTheme.positiveBgOn(brightness)
                  : AppTheme.proBgOn(brightness),
              borderRadius: BorderRadius.circular(AppTheme.radiusPill),
            ),
            child: Text(
              'قُرئت $readCount من 5',
              style: AppTheme.labelStyle.copyWith(
                color: good
                    ? AppTheme.positiveOn(brightness)
                    : AppTheme.brassOn(brightness),
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _merchantAndDate(Brightness brightness) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        flex: 3,
        child: TextField(
          controller: _merchant,
          decoration: const InputDecoration(labelText: 'التاجر'),
          onChanged: (_) => setState(() {}),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        flex: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.radiusInput),
          onTap: _pickDate,
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'التاريخ'),
            child: Text(formatDate(_date)),
          ),
        ),
      ),
    ],
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Widget _totalField(Brightness brightness) => TextField(
    controller: _total,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      color: AppTheme.negativeOn(brightness),
    ),
    decoration: InputDecoration(
      labelText: 'المجموع',
      suffixText: 'د.أ',
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusInput),
        borderSide: BorderSide(
          color: AppTheme.cardBorderOn(brightness),
          width: 1.6,
        ),
      ),
    ),
    onChanged: (_) => setState(() {}),
  );

  /// الضريبة: بلا إشارة ثقة حقيقية من ML Kit (نص مسطّح بلا تصنيف
  /// حقول)، فبنعرضها دايماً كحقل اختياري عادي الحدود بدل اختلاق مؤشر
  /// "غير واضحة" وهمي.
  Widget _taxField(Brightness brightness) => TextField(
    controller: _tax,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: 'الضريبة', suffixText: 'د.أ'),
    onChanged: (_) => setState(() {}),
  );

  Widget _categoryField(
    Brightness brightness,
    List<FinanceCategory> categories,
  ) {
    final isSuggested =
        _categoryId != null && _categoryId == _suggestedCategoryId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSuggested)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: _chip('مقترحة تلقائياً', brightness),
          ),
        DropdownButtonFormField<String>(
          initialValue: _categoryId,
          decoration: InputDecoration(
            labelText: 'الفئة',
            enabledBorder: isSuggested
                ? OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                    borderSide: BorderSide(
                      color: AppTheme.brassOn(brightness),
                      width: 1.4,
                    ),
                  )
                : null,
          ),
          items: categories
              .map(
                (item) =>
                    DropdownMenuItem(value: item.id, child: Text(item.name)),
              )
              .toList(),
          onChanged: (value) => setState(() {
            _categoryId = value;
            if (value != _suggestedCategoryId) _suggestedCategoryId = null;
          }),
        ),
      ],
    );
  }

  Widget _chip(String label, Brightness brightness) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppTheme.proBgOn(brightness),
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
    ),
    child: Text(
      label,
      style: AppTheme.labelStyle.copyWith(
        color: AppTheme.brassOn(brightness),
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Future<void> _save(BuildContext context, FinanceSnapshot? finance) async {
    if (finance == null || finance.accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('لا يوجد حساب. أضف حساباً أولاً للمتابعة.'),
          action: SnackBarAction(
            label: 'إضافة حساب',
            onPressed: () => context.push('/money?addAccount=true'),
          ),
        ),
      );
      return;
    }
    final amount = double.tryParse(_total.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل مجموعاً صحيحاً أكبر من صفر')),
      );
      return;
    }
    if (!await widget.imageFile.exists()) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('صورة الفاتورة غير متاحة، أعد التصوير')),
        );
      }
      return;
    }
    setState(() => _saving = true);
    try {
      final note = _merchant.text.trim();
      final financeController = ref.read(financeControllerProvider.notifier);
      final receiptController = ref.read(receiptControllerProvider.notifier);
      final categoryId = _categoryId ?? await financeController.ensureCategoryId(name: 'Other', type: FinanceCategoryType.expense);

      String? linkedTransactionId = widget.transactionId;
      if (linkedTransactionId == null) {
        await financeController.addTransaction(
          amount: amount,
          type: FinanceTransactionType.expense,
          categoryId: categoryId,
          accountId: finance.accounts.first.id,
          date: _date,
          note: note,
        );
        linkedTransactionId = ref
            .read(financeControllerProvider)
            .valueOrNull
            ?.transactions
            .firstOrNull
            ?.id;
      }

      await receiptController.capture(
        imageFile: widget.imageFile,
        transactionId: linkedTransactionId,
        merchantName: note.isEmpty ? null : note,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ المصروف وإرفاق الفاتورة')),
        );
        context.go('/money');
      }
    } catch (error, stackTrace) {
      debugPrint('Receipt save failed: $error\n$stackTrace');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingError(error))),
        );
        setState(() => _saving = false);
      }
    }
  }
}

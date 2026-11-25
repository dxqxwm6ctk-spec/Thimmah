import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import 'company_controller.dart';

/// نموذج بيانات المنشأة — يُستعمل بخطوتين مختلفتين: كخطوة 2 من 3
/// بتدفق الترحيب (`fromOnboarding: true`، فيها تخطّي وزر "متابعة" ينقل
/// لخطوة الفريق)، وكشاشة تعديل مستقلة من الإعدادات لاحقاً
/// (`fromOnboarding: false`، زر "حفظ" عادي يرجع للخلف).
class CompanyProfileFormScreen extends ConsumerStatefulWidget {
  const CompanyProfileFormScreen({super.key, this.fromOnboarding = false});
  final bool fromOnboarding;

  @override
  ConsumerState<CompanyProfileFormScreen> createState() => _CompanyProfileFormScreenState();
}

const _sectors = ['تجارة تجزئة', 'تجارة جملة', 'خدمات', 'مقاولات وإنشاءات', 'صناعة وتصنيع', 'تقنية معلومات', 'مطاعم وضيافة', 'أخرى'];
const _currencies = ['JOD', 'USD', 'EUR', 'SAR'];
const _taxRates = [0.0, 0.05, 0.10, 0.16];

class _CompanyProfileFormScreenState extends ConsumerState<CompanyProfileFormScreen> {
  final _nameController = TextEditingController();
  final _taxIdController = TextEditingController();
  final _crController = TextEditingController();
  String? _sector;
  String _currency = 'JOD';
  double _taxRate = 0.16;
  String? _logoPath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final company = ref.read(companyControllerProvider).valueOrNull;
    if (company != null) {
      _nameController.text = company.name;
      _taxIdController.text = company.taxId ?? '';
      _crController.text = company.commercialRegistration ?? '';
      _sector = company.sector;
      _currency = company.currency;
      _taxRate = company.salesTaxRate;
      _logoPath = company.logoPath;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taxIdController.dispose();
    _crController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final body = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.fromOnboarding) ...[
          Text('الخطوة 2 من 3', style: AppTheme.eyebrowStyle.copyWith(color: AppTheme.brassOn(brightness))),
          const SizedBox(height: 12),
        ],
        Text('بيانات المنشأة', style: AppTheme.titleStyle.copyWith(fontSize: 26)),
        const SizedBox(height: 6),
        Text('تظهر هذه البيانات على كل فاتورة وكشف حساب تصدره.', style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        const SizedBox(height: 22),
        Center(child: _logoPicker(brightness)),
        const SizedBox(height: 22),
        Text('اسم المنشأة', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        const SizedBox(height: 6),
        TextField(
          controller: _nameController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'مثال: مؤسسة الأمانة للتجارة',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radiusInput), borderSide: BorderSide(color: AppTheme.brassOn(brightness), width: 1.4)),
          ),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _labeledField('الرقم الضريبي (اختياري)', TextField(controller: _taxIdController, keyboardType: TextInputType.number), brightness)),
          const SizedBox(width: 12),
          Expanded(child: _labeledField('رقم السجل التجاري (اختياري)', TextField(controller: _crController), brightness)),
        ]),
        const SizedBox(height: 16),
        _labeledField('القطاع', DropdownButtonFormField<String>(
          initialValue: _sector,
          decoration: const InputDecoration(hintText: 'اختر القطاع'),
          items: _sectors.map((sector) => DropdownMenuItem(value: sector, child: Text(sector))).toList(),
          onChanged: (value) => setState(() => _sector = value),
        ), brightness),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _labeledField('العملة', DropdownButtonFormField<String>(
            initialValue: _currency,
            items: _currencies.map((code) => DropdownMenuItem(value: code, child: Text(code == 'JOD' ? 'دينار أردني' : code))).toList(),
            onChanged: (value) => setState(() => _currency = value ?? 'JOD'),
          ), brightness)),
          const SizedBox(width: 12),
          Expanded(child: _labeledField('نسبة ضريبة المبيعات', DropdownButtonFormField<double>(
            initialValue: _taxRate,
            items: _taxRates.map((rate) => DropdownMenuItem(value: rate, child: Text('${(rate * 100).toStringAsFixed(0)}%'))).toList(),
            onChanged: (value) => setState(() => _taxRate = value ?? 0.16),
          ), brightness)),
        ]),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator()) : Text(widget.fromOnboarding ? 'حفظ ومتابعة' : 'حفظ'),
        ),
        if (widget.fromOnboarding) ...[
          const SizedBox(height: 10),
          Center(child: TextButton(onPressed: _saving ? null : _skip, child: const Text('تخطّي'))),
        ],
      ]),
    );

    if (!widget.fromOnboarding) {
      return Scaffold(appBar: AppBar(title: const Text('بيانات المنشأة')), body: body);
    }
    return Scaffold(backgroundColor: AppTheme.screenBgOn(brightness), body: SafeArea(child: body));
  }

  Widget _labeledField(String label, Widget field, Brightness brightness) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
    const SizedBox(height: 6),
    field,
  ]);

  Widget _logoPicker(Brightness brightness) => GestureDetector(
    onTap: _pickLogo,
    child: DashedRoundedBorder(
      color: AppTheme.dashedPillBorder,
      radius: AppTheme.radiusCard,
      child: Container(
        width: 96,
        height: 96,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
        child: _logoPath == null
            ? Icon(Icons.add_photo_alternate_outlined, color: AppTheme.brassOn(brightness), size: 30)
            : ClipRRect(borderRadius: BorderRadius.circular(AppTheme.radiusCard), child: Image.file(File(_logoPath!), width: 96, height: 96, fit: BoxFit.cover)),
      ),
    ),
  );

  Future<void> _pickLogo() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, maxHeight: 800);
      if (picked == null) return;
      final storedPath = await ref.read(companyControllerProvider.notifier).storeLogo(File(picked.path));
      if (mounted) setState(() => _logoPath = storedPath);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر اختيار الشعار')));
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(companyControllerProvider.notifier).saveProfile(
        name: _nameController.text.isEmpty ? 'منشأتي' : _nameController.text,
        logoPath: _logoPath,
        taxId: _taxIdController.text.trim().isEmpty ? null : _taxIdController.text.trim(),
        commercialRegistration: _crController.text.trim().isEmpty ? null : _crController.text.trim(),
        sector: _sector,
        currency: _currency,
        salesTaxRate: _taxRate,
      );
      if (!mounted) return;
      if (widget.fromOnboarding) {
        context.go('/onboarding/team-invite');
      } else {
        context.pop();
      }
    } on FormatException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _skip() {
    if (widget.fromOnboarding) context.go('/onboarding/team-invite');
  }
}

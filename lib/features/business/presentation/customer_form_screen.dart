import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/customer.dart';
import 'customer_controller.dart';

/// نموذج إضافة عميل/مورّد — مبسّط، على نمط `person_form_screen.dart`
/// بالوضع الفردي، بس مع حقلَي نوع ورقم ضريبي اختياري إضافيين.
class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key, this.initialType = CustomerType.customer});
  final CustomerType initialType;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _nameController = TextEditingController();
  final _taxIdController = TextEditingController();
  late CustomerType _type = widget.initialType;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _taxIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_type == CustomerType.customer ? 'عميل جديد' : 'مورّد جديد')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      SegmentedButton<CustomerType>(
        segments: const [ButtonSegment(value: CustomerType.customer, label: Text('عميل')), ButtonSegment(value: CustomerType.vendor, label: Text('مورّد'))],
        selected: {_type},
        onSelectionChanged: (value) => setState(() => _type = value.first),
      ),
      const SizedBox(height: 18),
      TextField(controller: _nameController, autofocus: true, decoration: const InputDecoration(labelText: 'الاسم', hintText: 'مثال: شركة النور للتجارة')),
      const SizedBox(height: 12),
      TextField(controller: _taxIdController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الرقم الضريبي (اختياري)')),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Padding(padding: const EdgeInsets.all(14), child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator()) : const Text('حفظ')),
      ),
    ]),
  );

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(customerControllerProvider.notifier).addCustomer(name: _nameController.text, type: _type, taxId: _taxIdController.text);
      if (mounted) context.pop();
    } on FormatException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدث خطأ، حاول مرة أخرى')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

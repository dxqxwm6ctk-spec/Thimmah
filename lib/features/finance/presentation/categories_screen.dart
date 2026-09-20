import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/finance_models.dart';
import 'finance_controller.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});
  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  bool showArchived = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeControllerProvider);
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: const Text('التصنيفات')),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(userFacingError(error))),
        data: (snapshot) {
          final categories = snapshot.categories.where((item) => showArchived || item.active).toList();
          return Column(children: [
            SwitchListTile(title: const Text('إظهار التصنيفات المؤرشفة'), value: showArchived, onChanged: (value) => setState(() => showArchived = value)),
            Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: _addCategoryButton(brightness)),
            Expanded(
              child: categories.isEmpty
                  ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('لا توجد تصنيفات بعد — أضف أول تصنيف لك.')))
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      children: categories.map((category) => ListTile(
                        // مقبض السحب يظهر بس لو إعادة الترتيب مفعّلة فعلياً بالقائمة —
                        // حالياً القائمة غير قابلة لإعادة الترتيب، فما منعرضه.
                        leading: Icon(category.icon, color: category.active ? null : AppTheme.iconInactive),
                        title: Text(category.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, color: category.active ? null : AppTheme.textMutedOn(brightness), decoration: category.active ? null : TextDecoration.lineThrough)),
                        subtitle: Text(_typeLabel(category.type), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _editCategory(category), tooltip: 'تعديل'),
                          IconButton(
                            icon: Icon(category.active ? Icons.archive_outlined : Icons.unarchive_outlined),
                            onPressed: () => category.active ? _archive(category.id) : _unarchive(category.id),
                            tooltip: category.active ? 'أرشفة' : 'إلغاء الأرشفة',
                          ),
                        ]),
                      )).toList(),
                    ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _addCategoryButton(Brightness brightness) => DashedRoundedBorder(
    color: AppTheme.brassOn(brightness),
    radius: AppTheme.radiusButton,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radiusButton),
        onTap: _addCategory,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add, color: AppTheme.brassOn(brightness), size: 20),
            const SizedBox(width: 8),
            Text('إضافة تصنيف', style: AppTheme.bodyStyle.copyWith(color: AppTheme.brassOn(brightness), fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    ),
  );

  String _typeLabel(FinanceCategoryType type) => switch (type) {
    FinanceCategoryType.income => 'دخل',
    FinanceCategoryType.expense => 'مصروف',
    FinanceCategoryType.both => 'دخل ومصروف',
  };

  Future<void> _archive(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).archiveCategory(id);
    } catch (error) {
      _message(userFacingError(error));
    }
  }

  Future<void> _unarchive(String id) async {
    try {
      await ref.read(financeControllerProvider.notifier).unarchiveCategory(id);
    } catch (error) {
      _message(userFacingError(error));
    }
  }

  Future<void> _addCategory() async {
    final name = TextEditingController();
    var type = FinanceCategoryType.expense;
    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('إضافة تصنيف'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
            const SizedBox(height: 12),
            SegmentedButton<FinanceCategoryType>(
              segments: const [
                ButtonSegment(value: FinanceCategoryType.expense, label: Text('مصروف')),
                ButtonSegment(value: FinanceCategoryType.income, label: Text('دخل')),
                ButtonSegment(value: FinanceCategoryType.both, label: Text('كلاهما')),
              ],
              selected: {type},
              onSelectionChanged: (value) => setDialogState(() => type = value.first),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                try {
                  await ref.read(financeControllerProvider.notifier).addCategory(name: name.text, type: type);
                  if (dialog.mounted) Navigator.pop(dialog);
                } catch (error) {
                  _message(userFacingError(error));
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _editCategory(FinanceCategory category) async {
    final name = TextEditingController(text: category.name);
    var type = category.type;
    await showDialog<void>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('تعديل التصنيف'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
            const SizedBox(height: 12),
            SegmentedButton<FinanceCategoryType>(
              segments: const [
                ButtonSegment(value: FinanceCategoryType.expense, label: Text('مصروف')),
                ButtonSegment(value: FinanceCategoryType.income, label: Text('دخل')),
                ButtonSegment(value: FinanceCategoryType.both, label: Text('كلاهما')),
              ],
              selected: {type},
              onSelectionChanged: (value) => setDialogState(() => type = value.first),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                try {
                  await ref.read(financeControllerProvider.notifier).updateCategory(FinanceCategory(id: category.id, name: name.text.trim(), iconCode: category.iconCode, type: type, parentId: category.parentId, active: category.active));
                  if (dialog.mounted) Navigator.pop(dialog);
                } catch (error) {
                  _message(userFacingError(error));
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _message(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
}

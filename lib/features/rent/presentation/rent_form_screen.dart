import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../people/presentation/people_controller.dart';
import '../domain/rent_models.dart';
import 'rent_controller.dart';
import 'rent_ui.dart';

/// إيجار جديد / تعديل عقد — خطوتان: العقار والطرف الآخر (T4)، ثم
/// تفاصيل العقد (T5). المدة ليست حقلاً: تُشتق من البداية والنهاية،
/// والسطر الرمادي يؤكّد ما سيُولَّد قبل الحفظ.
class RentFormScreen extends ConsumerStatefulWidget {
  const RentFormScreen({super.key, this.role = RentRole.landlord, this.contractId});
  final RentRole role;
  final String? contractId;
  @override
  ConsumerState<RentFormScreen> createState() => _RentFormScreenState();
}

class _RentFormScreenState extends ConsumerState<RentFormScreen> {
  int step = 0;
  bool saving = false;
  late RentRole role = widget.role;
  final name = TextEditingController();
  final address = TextEditingController();
  final unit = TextEditingController();
  final counterparty = TextEditingController();
  final phone = TextEditingController();
  final rent = TextEditingController();
  final deposit = TextEditingController();
  PropertyType type = PropertyType.apartment;
  String? photoPath;
  String? contractFilePath;
  late DateTime start = DateTime(DateTime.now().year, DateTime.now().month);
  late DateTime end = DateTime(start.year + 1, start.month, 0);
  int dueDay = 1;
  bool variable = false;
  RentContract? editing;

  @override
  void initState() {
    super.initState();
    final contract = widget.contractId == null ? null : ref.read(rentControllerProvider.notifier).byId(widget.contractId!);
    if (contract != null) {
      editing = contract;
      role = contract.role;
      name.text = contract.propertyName;
      address.text = contract.address;
      unit.text = contract.unit;
      counterparty.text = contract.counterpartyName;
      phone.text = contract.counterpartyPhone;
      rent.text = contract.monthlyRent.toStringAsFixed(2);
      deposit.text = contract.deposit > 0 ? contract.deposit.toStringAsFixed(2) : '';
      type = contract.propertyType;
      photoPath = contract.photoPath;
      contractFilePath = contract.contractFilePath;
      start = contract.startDate;
      end = contract.endDate;
      dueDay = contract.dueDay;
      variable = contract.variableRent;
    }
    rent.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final controller in [name, address, unit, counterparty, phone, rent, deposit]) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get isLandlord => role == RentRole.landlord;
  AppLocalizations get l => AppLocalizations.of(context);
  String get counterpartyTitle => isLandlord ? l.rentTheTenant : l.rentTheLandlord;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => step = 0);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(editing != null ? l.rentEditContract : l.rentStepOf('${step + 1}', '2'), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: rentMutedText(b))),
        ),
        body: SafeArea(
          child: Column(children: [
            Expanded(child: step == 0 ? _propertyStep(context, b) : _contractStep(context, b)),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
              child: step == 0
                  ? RentPrimaryButton(label: l.rentNextContractDetails, onPressed: _next)
                  : RentPrimaryButton(label: editing != null ? l.rentSaveChanges : l.rentSave, busy: saving, onPressed: _save),
            ),
          ]),
        ),
      ),
    );
  }

  // ── T4 العقار والطرف الآخر ──────────────────────────────────────

  Widget _propertyStep(BuildContext context, Brightness b) => ListView(
    padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
    children: [
      Text(isLandlord ? l.rentPropertyAndTenant : l.rentPropertyAndLandlord, style: AppTheme.titleStyle.copyWith(fontSize: 24)),
      const SizedBox(height: 16),
      RentFieldLabel(l.rentPropertyName),
      TextField(controller: name, textInputAction: TextInputAction.next, decoration: InputDecoration(hintText: l.rentPropertyNameHint)),
      const SizedBox(height: 13),
      RentFieldLabel(l.rentPropertyType),
      RentChoicePills<PropertyType>(values: PropertyType.values, selected: type, label: propertyTypeLabel, onSelected: (value) => setState(() => type = value)),
      const SizedBox(height: 13),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [RentFieldLabel(l.rentAddress), TextField(controller: address, decoration: InputDecoration(hintText: l.rentAddressHint))])),
        const SizedBox(width: 9),
        SizedBox(width: 92, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [RentFieldLabel(l.rentUnit), TextField(controller: unit, decoration: InputDecoration(hintText: l.rentUnitHint))])),
      ]),
      const SizedBox(height: 13),
      RentDashedAttach(icon: Icons.add_photo_alternate_outlined, label: l.rentPropertyPhoto, hint: photoPath == null ? l.rentOptional : l.rentAdded, done: photoPath != null, onTap: _pickPhoto),
      const SizedBox(height: 18),
      Row(children: [
        Text(counterpartyTitle, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: AppTheme.cardBorderOn(b))),
        Flexible(child: TextButton(onPressed: _pickContact, child: Text(l.rentFromContacts, maxLines: 1, overflow: TextOverflow.ellipsis))),
      ]),
      RentFieldLabel(l.rentName),
      TextField(controller: counterparty, textInputAction: TextInputAction.next, decoration: InputDecoration(hintText: isLandlord ? l.rentTenantNameHint : l.rentLandlordNameHint)),
      const SizedBox(height: 13),
      RentFieldLabel(l.rentPhone, optional: true),
      TextField(
        controller: phone,
        keyboardType: TextInputType.phone,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(prefixIcon: Icon(Icons.call_outlined, size: 18), hintText: '07X XXX XXXX'),
      ),
    ],
  );

  // ── T5 تفاصيل العقد ─────────────────────────────────────────────

  Widget _contractStep(BuildContext context, Brightness b) {
    final amount = double.tryParse(rent.text.trim());
    final months = monthsBetween(start, end);
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
      children: [
        Text(l.rentContractDetails, style: AppTheme.titleStyle.copyWith(fontSize: 24)),
        const SizedBox(height: 16),
        RentFieldLabel(variable ? l.rentMonthlyExpected : l.rentMonthly),
        RentAmountField(controller: rent),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RentFieldLabel(l.rentStartDate),
            RentPickerField(text: '${rentDayMonth(start)} ${start.year}', leading: Icons.event_outlined, trailing: null, onTap: () async {
              final picked = await pickRentDate(context, start);
              if (picked == null) return;
              setState(() {
                start = picked;
                if (!end.isAfter(start)) end = DateTime(start.year + 1, start.month, start.day - 1);
              });
            }),
          ])),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RentFieldLabel(l.rentEndDate),
            RentPickerField(text: '${rentDayMonth(end)} ${end.year}', leading: Icons.event_outlined, trailing: null, onTap: () async {
              final picked = await pickRentDate(context, end, first: start.add(const Duration(days: 1)));
              if (picked != null) setState(() => end = picked);
            }),
          ])),
        ]),
        const SizedBox(height: 13),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RentFieldLabel(l.rentDueDate),
            RentPickerField(text: l.rentDueDayOfMonth('$dueDay'), onTap: _pickDueDay),
          ])),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            RentFieldLabel(l.rentDeposit),
            TextField(controller: deposit, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(hintText: '0.00', suffixText: rentCurrency, isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14))),
          ])),
        ]),
        const SizedBox(height: 13),
        RentFieldLabel(l.rentAmountType),
        RentSegmented<bool>(
          values: const [false, true],
          selected: variable,
          onSelected: (value) => setState(() => variable = value),
          builder: (value, selected) => Text(value ? l.rentVariable : l.rentFixed, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: selected ? null : rentMutedText(b))),
        ),
        const SizedBox(height: 13),
        RentDashedAttach(icon: Icons.attach_file_rounded, label: contractFilePath == null ? l.rentAttachContract : contractFilePath!.split(Platform.pathSeparator).last, hint: contractFilePath == null ? l.rentImageOrPdf : null, done: contractFilePath != null, onTap: _pickContractFile),
        const SizedBox(height: 13),
        if (months > 0)
          RentInfoNote(
            icon: Icons.calendar_month_outlined,
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: editing != null ? l.rentScheduleWillBecome : l.rentScheduleWillCreate),
                TextSpan(text: rentPaymentsLabel(months), style: const TextStyle(fontWeight: FontWeight.w600)),
                TextSpan(text: amount == null || amount <= 0 ? '' : l.rentScheduleAmount('${rentAmount(amount)} $rentCurrency')),
                TextSpan(text: l.rentScheduleRange(rentMonthName(start), rentMonthName(end))),
                if (variable) TextSpan(text: l.rentScheduleVariableHint),
              ]),
              style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w400, height: 1.7, color: rentSecondaryText(b)),
            ),
          ),
      ],
    );
  }

  Future<void> _pickDueDay() async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            for (var day = 1; day <= 28; day++)
              InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: () => Navigator.pop(sheetContext, day),
                child: Center(
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: day == dueDay ? AppTheme.textPrimaryOn(Theme.of(sheetContext).brightness) : null),
                    child: Text('$day', style: TextStyle(fontWeight: FontWeight.w600, color: day == dueDay ? AppTheme.cardBgOn(Theme.of(sheetContext).brightness) : null)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null) setState(() => dueDay = picked);
  }

  Future<void> _pickPhoto() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80, maxWidth: 1600);
      if (image == null) return;
      final stored = await ref.read(rentRepositoryProvider).storeFile(File(image.path));
      setState(() => photoPath = stored);
    } catch (error) {
      if (mounted) showRentError(context, error);
    }
  }

  Future<void> _pickContractFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'heic']);
      final path = result?.files.single.path;
      if (path == null) return;
      final stored = await ref.read(rentRepositoryProvider).storeFile(File(path));
      setState(() => contractFilePath = stored);
    } catch (error) {
      if (mounted) showRentError(context, error);
    }
  }

  static bool get _hasNativeContacts => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// "من جهات الاتصال" — منتقي جهات الاتصال الأصلي بالنظام (بلا إذن
  /// قراءة كل جهات الاتصال: التطبيق يستلم الجهة المختارة فقط). لو عند
  /// المستخدم أشخاص بتبويب «الناس» نعرض الخيارين.
  Future<void> _pickContact() async {
    final people = ref.read(peopleControllerProvider).valueOrNull ?? const [];
    if (!_hasNativeContacts) return _pickFromPeople();
    if (people.isEmpty) return _pickFromPhone();
    final source = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.contacts_outlined), title: Text(l.rentPhoneContacts), onTap: () => Navigator.pop(sheetContext, 'phone')),
          ListTile(leading: const Icon(Icons.people_alt_outlined), title: Text(l.rentFromPeople), onTap: () => Navigator.pop(sheetContext, 'people')),
        ]),
      ),
    );
    if (source == 'phone') await _pickFromPhone();
    if (source == 'people') await _pickFromPeople();
  }

  Future<void> _pickFromPhone() async {
    try {
      final contact = await FlutterNativeContactPicker().selectPhoneNumber();
      if (contact == null || !mounted) return;
      setState(() {
        final name = contact.fullName?.trim() ?? '';
        if (name.isNotEmpty) counterparty.text = name;
        final number = contact.selectedPhoneNumber ?? contact.phoneNumbers?.firstOrNull;
        if (number != null && number.trim().isNotEmpty) phone.text = number.trim();
      });
    } catch (error) {
      if (mounted) showRentError(context, FormatException(l.rentContactsFailed));
    }
  }

  /// الأشخاص المسجّلين أصلاً بذمّة (تبويب الناس).
  Future<void> _pickFromPeople() async {
    final people = ref.read(peopleControllerProvider).valueOrNull ?? const [];
    if (people.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.rentNoPeopleYet)));
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (final person in people)
            ListTile(leading: CircleAvatar(child: Text(person.name.isEmpty ? '?' : String.fromCharCode(person.name.runes.first))), title: Text(person.name), onTap: () => Navigator.pop(sheetContext, person.name)),
        ]),
      ),
    );
    if (picked != null) setState(() => counterparty.text = picked);
  }

  void _next() {
    if (name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.rentEnterPropertyName)));
      return;
    }
    setState(() => step = 1);
  }

  Future<void> _save() async {
    final amount = double.tryParse(rent.text.trim().replaceAll(',', ''));
    final depositValue = double.tryParse(deposit.text.trim().replaceAll(',', '')) ?? 0;
    if (amount == null || amount <= 0) {
      showRentError(context, FormatException(l.rentEnterMonthly));
      return;
    }
    setState(() => saving = true);
    final controller = ref.read(rentControllerProvider.notifier);
    try {
      final current = editing;
      if (current != null) {
        await controller.updateContract(current.copyWith(
          propertyName: name.text,
          propertyType: type,
          address: address.text.trim(),
          unit: unit.text.trim(),
          photoPath: photoPath,
          counterpartyName: counterparty.text.trim(),
          counterpartyPhone: phone.text.trim(),
          monthlyRent: amount,
          startDate: start,
          endDate: end,
          dueDay: dueDay,
          deposit: depositValue,
          variableRent: variable,
          contractFilePath: contractFilePath,
        ));
        if (mounted) context.pop();
      } else {
        final contract = await controller.createContract(
          role: role,
          propertyName: name.text,
          propertyType: type,
          counterpartyName: counterparty.text,
          monthlyRent: amount,
          startDate: start,
          endDate: end,
          dueDay: dueDay,
          address: address.text,
          unit: unit.text,
          photoPath: photoPath,
          counterpartyPhone: phone.text,
          deposit: depositValue,
          variableRent: variable,
          contractFilePath: contractFilePath,
        );
        if (mounted) context.pushReplacement('/rent/${contract.id}');
      }
    } catch (error) {
      if (mounted) showRentError(context, error);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}

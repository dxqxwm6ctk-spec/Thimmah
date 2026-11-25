import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import 'people_controller.dart';

class PersonFormScreen extends ConsumerStatefulWidget {
  const PersonFormScreen({super.key, this.personId});
  final String? personId;
  @override
  ConsumerState<PersonFormScreen> createState() => _PersonFormScreenState();
}

class _PersonFormScreenState extends ConsumerState<PersonFormScreen> {
  final _nameController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final id = widget.personId;
    if (id != null) {
      final person = ref.read(peopleControllerProvider).valueOrNull?.where((item) => item.id == id).firstOrNull;
      _nameController.text = person?.name ?? '';
    }
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: Text(widget.personId == null ? AppLocalizations.of(context).addPerson : AppLocalizations.of(context).editPerson)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        _avatarPreview(brightness),
        const SizedBox(height: 22),
        TextField(controller: _nameController, autofocus: true, textInputAction: TextInputAction.done, decoration: InputDecoration(labelText: AppLocalizations.of(context).personName, hintText: AppLocalizations.of(context).personNameHint)),
        const SizedBox(height: 18),
        FilledButton(onPressed: _saving ? null : _save, child: Padding(padding: const EdgeInsets.all(14), child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator()) : Text(AppLocalizations.of(context).savePerson))),
      ]),
    );
  }

  /// صورة رمزية محورة من الاسم المكتوب — تتحدّث حيّاً أثناء الكتابة،
  /// وتحتها توضيح إنها مشتقة من أول حرفين.
  Widget _avatarPreview(Brightness brightness) {
    final derivedInitials = _deriveInitials(_nameController.text);
    return Column(children: [
      CircleAvatar(
        radius: 36,
        backgroundColor: AppTheme.brassOn(brightness).withValues(alpha: .16),
        child: Text(derivedInitials, style: AppTheme.figureStyle.copyWith(fontSize: 26, color: AppTheme.brassOn(brightness))),
      ),
      const SizedBox(height: 8),
      Text(AppLocalizations.of(context).initialsHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
    ]);
  }

  String _deriveInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return '؟';
    final runes = clean.runes.toList();
    return String.fromCharCodes(runes.take(2));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final controller = ref.read(peopleControllerProvider.notifier);
      if (widget.personId == null) {
        await controller.addPerson(_nameController.text);
      } else {
        await controller.updatePerson(widget.personId!, _nameController.text);
      }
      if (mounted) context.go('/people');
    } on FormatException catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).loadingError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

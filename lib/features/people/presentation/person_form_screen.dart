import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.personId == null ? AppLocalizations.of(context).addPerson : AppLocalizations.of(context).editPerson)),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      TextField(controller: _nameController, autofocus: true, textInputAction: TextInputAction.done, decoration: InputDecoration(labelText: AppLocalizations.of(context).personName, hintText: 'مثال: أحمد')),
      const SizedBox(height: 18),
      FilledButton(onPressed: _saving ? null : _save, child: Padding(padding: const EdgeInsets.all(14), child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator()) : Text(AppLocalizations.of(context).savePerson))),
    ]),
  );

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

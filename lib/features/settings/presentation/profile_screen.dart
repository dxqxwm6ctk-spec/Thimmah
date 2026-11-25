import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/account_avatar.dart';
import '../../people/data/user_profile_repository.dart';

/// شاشة الملف الشخصي — اسم، صورة، رقم هاتف.
///
/// الاسم والصورة مرتبطين بـFirebase (`user.displayName`/`photoURL`)
/// عشان يضلّوا هم مصدر الحقيقة لباقي التطبيق (الأفاتار بشاشة
/// الإعدادات، إلخ)، ورقم الهاتف بسجل Supabase المرافق فقط — Google/Apple
/// ما بيرجّعوا رقم هاتف قابل للتحديث. صورة مرفوعة يدوياً (عكس صورة
/// جوجل الجاهزة) بتُخزّن بـSupabase Storage وبيُحدَّث `photoURL`
/// عندFirebase لرابطها العام الدائم حتى تظهر بكل مكان بالتطبيق.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _photoUrl;
  bool _loading = true;
  bool _saving = false;
  bool _uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final user = ref.read(authControllerProvider).user;
    _nameController.text = user?.displayName ?? '';
    _photoUrl = user?.photoURL;
    if (user != null) {
      final profile = await SupabaseUserProfileRepository().fetch(user.uid);
      if (profile != null) _phoneController.text = profile.phone;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final user = ref.watch(authControllerProvider).user;
    final email = user?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileScreenTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(child: _photoPicker(brightness, user?.displayName ?? email)),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      l10n.profilePhotoHint,
                      style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(l10n.profileNameLabel, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(hintText: l10n.profileNameHint),
                    validator: (value) => (value == null || value.trim().isEmpty) ? l10n.profileNameRequiredMessage : null,
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.profilePhoneLabel, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(hintText: l10n.profilePhoneHint),
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.profileEmailLabel, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                  const SizedBox(height: 6),
                  TextFormField(
                    initialValue: email,
                    enabled: false,
                    decoration: InputDecoration(helperText: l10n.profileEmailReadOnlyHint),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    child: _saving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator())
                        : Text(l10n.profileSaveAction),
                  ),
                ]),
              ),
            ),
    );
  }

  Widget _photoPicker(Brightness brightness, String fallbackLabel) => GestureDetector(
        onTap: _uploadingPhoto ? null : _pickPhoto,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AccountAvatar(photoUrl: _photoUrl, fallbackLabel: fallbackLabel, radius: 48),
            if (_uploadingPhoto)
              CircleAvatar(
                radius: 48,
                backgroundColor: Colors.black.withValues(alpha: .35),
                child: const CircularProgressIndicator(color: Colors.white),
              )
            else
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: AppTheme.brassOn(brightness),
                  child: const Icon(Icons.edit, size: 15, color: Colors.white),
                ),
              ),
          ],
        ),
      );

  Future<void> _pickPhoto() async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 800, maxHeight: 800);
      if (picked == null) return;
      setState(() => _uploadingPhoto = true);
      final url = await SupabaseUserProfileRepository().uploadAvatar(user.uid, File(picked.path));
      await user.updatePhotoURL(url);
      await user.reload();
      if (!mounted) return;
      setState(() {
        _photoUrl = url;
        _uploadingPhoto = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _uploadingPhoto = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profilePhotoUploadFailedMessage)));
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref.read(authControllerProvider.notifier).updateProfile(
            displayName: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileSavedMessage)));
      context.pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileSaveFailedMessage)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

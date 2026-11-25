import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../data/shared_circle_repository.dart';
import '../domain/savings_circle.dart';
import 'savings_circle_controller.dart';
import 'savings_circles_screen.dart' show circleFrequencyLabel;

/// الانضمام لجمعية مشتركة برمز دعوة (أو رابط thimmah://app/circles/join?code=…):
/// معاينة الجمعية ← اختيار «أنا مين» من الأعضاء ← انضمام.
class SavingsCircleJoinScreen extends ConsumerStatefulWidget {
  const SavingsCircleJoinScreen({super.key, this.initialCode});
  final String? initialCode;

  @override
  ConsumerState<SavingsCircleJoinScreen> createState() => _SavingsCircleJoinScreenState();
}

class _SavingsCircleJoinScreenState extends ConsumerState<SavingsCircleJoinScreen> {
  late final TextEditingController _code = TextEditingController(text: widget.initialCode ?? '');
  CircleInvitePreview? _preview;
  String? _memberId;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if ((widget.initialCode ?? '').trim().length >= 6) WidgetsBinding.instance.addPostFrameCallback((_) => _lookup());
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final code = _code.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
      _preview = null;
      _memberId = null;
    });
    try {
      final preview = await ref.read(savingsCircleControllerProvider.notifier).previewInvite(code);
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _error = preview == null ? 'الرمز غير صحيح أو انتهت صلاحيته' : null;
      });
    } catch (error) {
      if (mounted) setState(() => _error = error is FormatException ? error.message : userFacingError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join() async {
    final memberId = _memberId;
    if (memberId == null) return;
    setState(() => _busy = true);
    try {
      final localId = await ref.read(savingsCircleControllerProvider.notifier).acceptInvite(_code.text.trim(), memberId);
      if (!mounted) return;
      if (localId != null) {
        context.pushReplacement('/circles/$localId');
      } else {
        context.pop();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error is FormatException ? error.message : userFacingError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final canShare = ref.watch(savingsCircleControllerProvider.notifier).canShare;
    final preview = _preview;
    final muted = AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness));
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(backgroundColor: AppTheme.screenBgOn(brightness), title: const Text('انضم لجمعية')),
      body: SafeArea(
        child: !canShare
            ? Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.lock_outline_rounded, size: 40, color: AppTheme.textMutedOn(brightness)),
                  const SizedBox(height: 12),
                  Text('سجّل دخولك حتى تنضم لجمعية وتشوف دفعاتها.', textAlign: TextAlign.center, style: muted),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: () => context.go('/auth'), child: const Text('تسجيل الدخول')),
                ]),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  Text('اكتب رمز الدعوة اللي بعتلك ياه منظّم الجمعية.', style: muted),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    textAlign: TextAlign.center,
                    style: AppTheme.sectionStyle.copyWith(letterSpacing: 4),
                    decoration: InputDecoration(
                      hintText: 'ABC234',
                      suffixIcon: IconButton(icon: const Icon(Icons.search_rounded), onPressed: _busy ? null : _lookup),
                    ),
                    onSubmitted: (_) => _lookup(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: AppTheme.labelStyle.copyWith(color: AppTheme.negativeOn(brightness))),
                  ],
                  if (_busy && preview == null) const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                  if (preview != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
                      child: Row(children: [
                        Icon(Icons.diversity_3_rounded, color: AppTheme.brassOn(brightness)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(preview.name, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
                            Text(
                              '${formatMoney(preview.contribution)} ${circleFrequencyLabel(CircleFrequency.values.asNameMap()[preview.frequency] ?? CircleFrequency.monthly)} · ${preview.members.length} أعضاء${preview.creatorName.isNotEmpty ? ' · المنظّم ${preview.creatorName}' : ''}',
                              style: AppTheme.labelStyle.copyWith(fontSize: 12),
                            ),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    Text('إنت مين بالجمعية؟', style: AppTheme.sectionStyle),
                    const SizedBox(height: 8),
                    RadioGroup<String>(
                      groupValue: _memberId,
                      onChanged: (value) => setState(() => _memberId = value),
                      child: Column(children: [
                        for (final (index, (id, name)) in preview.members.indexed)
                          RadioListTile<String>(
                            value: id,
                            enabled: !preview.claimed.contains(id),
                            title: Text(name),
                            subtitle: Text(preview.claimed.contains(id) ? 'انضم مسبقاً' : 'الدور ${index + 1}', style: AppTheme.labelStyle.copyWith(fontSize: 12)),
                          ),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _memberId == null || _busy ? null : _join,
                      child: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('انضم للجمعية'),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

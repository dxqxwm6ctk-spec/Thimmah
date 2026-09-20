import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../settings/settings_controller.dart';
import '../supabase/supabase_client.dart';
import '../theme/app_theme.dart';
import '../../features/finance/data/local_finance_repository.dart';
import '../../features/finance/data/supabase_finance_repository.dart';
import '../../features/finance/presentation/finance_controller.dart';
import '../../features/people/data/local_people_repository.dart';
import '../../features/people/data/supabase_people_repository.dart';
import '../../features/people/presentation/people_controller.dart';
import 'local_data_migration.dart';

/// بطاقة إعدادات «مكان حفظ بياناتك» — تظهر بس للمستخدم المسجّل دخوله
/// (ضيف بلا حساب أصلاً محلي دايماً، ما في خيار يعرضه).
///
/// **قرار مقصود**: التبديل هون بيغيّر مستقبل الكتابة فقط (عبر
/// `SettingsController.setLocalStorageOnly` → `syncPolicyProvider` →
/// `peopleRepositoryProvider`/`financeRepositoryProvider`) — **ما
/// بينقل ولا بيحذف أي بيانات لحاله**. نقل البيانات الفعلي (محلي↔سحاب)
/// مسؤولية زر «مزامنة الآن» تحت، اللي بيستعمل نفس
/// `SupabaseLocalDataMigration` المستعملة بـ`LocalDataMigrationGate`
/// عند أول تسجيل دخول — منطق واحد، مسارين لاستدعائه (تلقائي مرة وحدة،
/// أو يدوي بأي وقت).
class StorageLocationCard extends ConsumerStatefulWidget {
  const StorageLocationCard({super.key});

  @override
  ConsumerState<StorageLocationCard> createState() => _StorageLocationCardState();
}

class _StorageLocationCardState extends ConsumerState<StorageLocationCard> {
  bool _syncing = false;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    if (auth.status != AuthStatus.authenticated) return const SizedBox.shrink();

    final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
    final settings = ref.watch(settingsControllerProvider);
    final localOnly = settings.localStorageOnly;
    final brightness = Theme.of(context).brightness;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.storage_outlined, color: AppTheme.brassOn(brightness)),
            const SizedBox(width: 10),
            Expanded(child: Text('مكان حفظ بياناتك', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 4),
          Text(
            'اختر إذا بدك بياناتك تتزامن مع حسابك وتظهر على أي جهاز تسجّل دخولك فيه، أو تبقى محلية على هذا الجهاز بس.',
            style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
          ),
          const SizedBox(height: 14),
          if (!cloudReady) ...[
            Text('المزامنة السحابية غير متاحة حالياً على هذا الإصدار.', style: AppTheme.labelStyle.copyWith(color: AppTheme.negativeOn(brightness))),
          ] else ...[
            _optionTile(
              brightness: brightness,
              title: 'مزامنة مع حسابي',
              subtitle: 'بياناتك تُحفظ وتُقرأ من حسابك السحابي — نفسها على أي جهاز.',
              icon: Icons.cloud_sync_outlined,
              selected: !localOnly,
              onTap: () => ref.read(settingsControllerProvider.notifier).setLocalStorageOnly(false),
            ),
            const SizedBox(height: 8),
            _optionTile(
              brightness: brightness,
              title: 'محلي فقط على هذا الجهاز',
              subtitle: 'بياناتك تبقى على هذا الجهاز بس، حتى لو حسابك مسجّل دخوله.',
              icon: Icons.smartphone_outlined,
              selected: localOnly,
              onTap: () => ref.read(settingsControllerProvider.notifier).setLocalStorageOnly(true),
            ),
            if (!localOnly) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _syncing ? null : _syncNow,
                  icon: _syncing
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.sync_rounded, size: 18),
                  label: Text(_syncing ? 'جاري المزامنة...' : 'مزامنة الآن'),
                ),
              ),
            ],
          ],
        ]),
      ),
    );
  }

  Widget _optionTile({
    required Brightness brightness,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusInput),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? AppTheme.brassOn(brightness) : AppTheme.cardBorderOn(brightness), width: selected ? 1.5 : 1),
            borderRadius: BorderRadius.circular(AppTheme.radiusInput),
            color: selected ? AppTheme.proBgOn(brightness) : null,
          ),
          child: Row(children: [
            Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: selected ? AppTheme.brassOn(brightness) : AppTheme.textMutedOn(brightness)),
            const SizedBox(width: 10),
            Icon(icon, size: 18, color: AppTheme.textMutedOn(brightness)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
              ]),
            ),
          ]),
        ),
      );

  Future<void> _syncNow() async {
    final auth = ref.read(authControllerProvider);
    final uid = auth.user?.uid;
    if (uid == null) return;

    setState(() => _syncing = true);
    final preferences = ref.read(sharedPreferencesProvider);
    final migration = SupabaseLocalDataMigration(
      localPeople: LocalPeopleRepository(preferences),
      localFinance: LocalFinanceRepository(preferences),
      cloudPeople: SupabasePeopleRepository(uid),
      cloudFinance: SupabaseFinanceRepository(uid),
    );

    try {
      final cloudCheck = await migration.checkCloudData();
      // دمج بمعرّف السجل دايماً هون (لا استبدال كامل): المستخدم ضغط
      // الزر بوعي وهو أصلاً بوضع المزامنة — ما بدنا نخاطر نمسح شي
      // سحابي موجود من جهاز تاني حتى لو الفحص قال «فاضي» فعلاً (نفس
      // نتيجة الدمج وقتها، بس أسلم لو الفحص نفسه تأخّر/تعارض).
      if (cloudCheck.hasCloudData) {
        await migration.mergeIntoCloud();
      } else {
        await migration.migrateToCloud();
      }
      ref.invalidate(peopleControllerProvider);
      ref.invalidate(financeControllerProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تمت المزامنة بنجاح')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذّرت المزامنة، حاول مرة أخرى ($error)')));
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }
}

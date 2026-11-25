import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../entitlement/sync_policy.dart';
import '../settings/settings_controller.dart';
import '../supabase/supabase_client.dart';
import '../../features/finance/data/local_finance_repository.dart';
import '../../features/finance/data/supabase_finance_repository.dart';
import '../../features/finance/presentation/finance_controller.dart';
import '../../features/people/data/local_people_repository.dart';
import '../../features/people/data/supabase_people_repository.dart';
import '../../features/people/presentation/people_controller.dart';
import 'local_data_migration.dart';

/// يراقب تسجيل الدخول ويعرض تأكيد ترحيل البيانات المحلية للسحاب مرة
/// وحدة لكل مستخدم — يحل عطل «بيانات الضيف بتختفي بعد تسجيل الدخول».
///
/// **العطل الأصلي**: `peopleRepositoryProvider`/`financeRepositoryProvider`
/// بيتبدّلوا تلقائياً لمستودع Supabase (فاضي لأي حساب جديد) بمجرد ما
/// `AuthController` توصل `authenticated` — بلا أي نقل لما كان محفوظاً
/// محلياً كضيف. `LocalDataMigration` كانت واجهة موثّقة بلا أي تنفيذ
/// (شوف `sync_policy.dart`) — هذا الودجت أول مستهلك حقيقي إلها.
///
/// **آلية المرة-الوحدة**: مفتاح `thimmah.migration.offered.<uid>` بيُكتب
/// فور ما ينعرض التأكيد (قبول أو رفض)، حتى ما يرجع يزعج المستخدم بنفس
/// السؤال بكل فتحة تطبيق. مربوط بالـuid تحديداً — حساب تاني على نفس
/// الجهاز بيشوف سؤاله الخاص لو عنده بيانات محلية.
class LocalDataMigrationGate extends ConsumerStatefulWidget {
  const LocalDataMigrationGate({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<LocalDataMigrationGate> createState() => _LocalDataMigrationGateState();
}

class _LocalDataMigrationGateState extends ConsumerState<LocalDataMigrationGate> {
  String? _handledForUid;
  bool _dialogShowing = false;

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;

    if (auth.status == AuthStatus.authenticated && cloudReady && auth.user != null) {
      final uid = auth.user!.uid;
      if (_handledForUid != uid && !_dialogShowing) {
        _handledForUid = uid;
        WidgetsBinding.instance.addPostFrameCallback((_) => _maybeOfferMigration(uid));
      }
    } else if (auth.status != AuthStatus.authenticated) {
      // خروج أو تبديل حساب — نسمح نعيد الفحص لو دخل من جديد (بنفس
      // الجلسة أو بحساب مختلف).
      _handledForUid = null;
    }

    return widget.child;
  }

  Future<void> _maybeOfferMigration(String uid) async {
    if (!mounted) return;
    final preferences = ref.read(sharedPreferencesProvider);
    final offeredKey = 'thimmah.migration.offered.$uid';
    if (preferences.getBool(offeredKey) ?? false) return;

    final hasLocalData = ref.read(hasLocalDataProvider);
    if (!hasLocalData) {
      // ما في شي ينترحّل — نعلّمها متعامل معها حتى ما نعيد الفحص كل مرة.
      await preferences.setBool(offeredKey, true);
      return;
    }

    final migration = SupabaseLocalDataMigration(
      localPeople: LocalPeopleRepository(preferences),
      localFinance: LocalFinanceRepository(preferences),
      cloudPeople: SupabasePeopleRepository(uid),
      cloudFinance: SupabaseFinanceRepository(uid),
    );

    _dialogShowing = true;
    try {
      final cloudCheck = await migration.checkCloudData();
      if (!mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('نقل بياناتك لحسابك'),
          content: Text(
            cloudCheck.hasCloudData
                ? 'عندك بيانات محفوظة على هذا الجهاز من قبل تسجيل الدخول، وحسابك عنده بيانات سحابية من جهاز تاني أيضاً. بدنا ندمج بيانات هذا الجهاز مع حسابك — أي بيانات موجودة أصلاً بالسحاب بتضل زي ما هي.'
                : 'عندك بيانات محفوظة على هذا الجهاز من قبل تسجيل الدخول (أشخاص، ديون، عمليات مالية). بدنا نرفعها لحسابك حتى تظهر على أي جهاز تسجّل دخولك فيه.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('لاحقاً'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('نقل البيانات'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await _runMigration(migration, cloudCheck);
        await preferences.setBool(offeredKey, true);
      }
      // "لاحقاً" (أو إغلاق الحوار) ما بيكتب العلم عمداً — منرجع نسأل
      // بأول تسجيل دخول جاي، لأن البيانات المحلية بتضل موجودة وما
      // انترحّلت فعلياً.
    } finally {
      _dialogShowing = false;
    }
  }

  Future<void> _runMigration(SupabaseLocalDataMigration migration, CloudDataCheck cloudCheck) async {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(children: [
          CircularProgressIndicator(),
          SizedBox(width: 20),
          Expanded(child: Text('جاري نقل بياناتك...')),
        ]),
      ),
    );
    try {
      if (cloudCheck.hasCloudData) {
        await migration.mergeIntoCloud();
      } else {
        await migration.migrateToCloud();
      }
      // نجبر إعادة تحميل المتحكّمين حتى تظهر البيانات المنقولة فوراً —
      // لو كانا حمّلا أصلاً مستودعاً سحابياً فاضياً قبل ما يخلص الترحيل
      // (نفس لحظة `authenticated`)، ما رح يعيدوا القراءة لحالهم.
      ref.invalidate(hasLocalDataProvider);
      ref.invalidate(peopleControllerProvider);
      ref.invalidate(financeControllerProvider);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم نقل بياناتك بنجاح')),
      );
    } catch (error) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذّر نقل بياناتك، حاول لاحقاً من الإعدادات ($error)')),
      );
    }
  }
}

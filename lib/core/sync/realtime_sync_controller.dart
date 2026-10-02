import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_controller.dart';
import '../entitlement/sync_policy.dart';
import '../supabase/supabase_client.dart';
import '../../features/finance/presentation/finance_controller.dart';
import '../../features/people/presentation/people_controller.dart';
import '../../features/shared_debt/presentation/shared_debt_controller.dart';

/// فترة التجميع بين حدث تغيير ونداء `load()` الفعلي — لو وصل أكثر من
/// حدث بهالفترة، بنجمعهم بتحميل واحد بدل ما نعيد التحميل لكل حدث.
/// مفيد خصوصاً مع استيراد جماعي أو تحديث دفعة عمليات من جهاز آخر.
const realtimeReloadDebounce = Duration(milliseconds: 800);

/// فترة الفحص الاحتياطي — لو القناة ماتت بصمت (شبكة انقطعت بلا حدث
/// إغلاق واضح)، هاد التايمر بيضمن رجوع البيانات لحالة صحيحة خلال هالمدة
/// كحد أقصى، بدل ما تضل الشاشة قديمة إلى ما إلها نهاية. تكلفته خفيفة —
/// نفس تحميل فتح الشاشة العادي، مش استعلام إضافي حقيقي.
const realtimeFallbackPollInterval = Duration(minutes: 5);

/// الجداول اللي بيهمنا نسمع تغييراتها لحظياً — نفس الجداول اللي بتقرأ
/// منها `SupabasePeopleRepository`/`SupabaseFinanceRepository`.
const peopleRealtimeTables = ['people'];
const financeRealtimeTables = [
  'accounts',
  'finance_categories',
  'finance_transactions',
  'bills',
  'subscriptions',
  'budgets',
  'goals',
  'templates',
  'recurring_transactions',
];

/// جداول الدَّين المشترك — **بلا فلتر `user_id`** (بعكس الجداول فوق):
/// الطرف الثاني موجود بـ`counterparty_user_id` لا `user_id`، وPostgres
/// Realtime ما بيدعم فلتر `column = A or column = B` مباشرة. RLS على
/// القراءة الفعلية (`load()` بعد الحدث) هي اللي تحصر البيانات، لا فلتر
/// القناة — راجع وثيقة التصميم لتفصيل هالقرار.
const sharedDebtRealtimeTables = [
  'shared_debts',
  'shared_debt_payments',
  'shared_debt_invitations',
];

/// طبقة رفيعة فوق قنوات Supabase Realtime — موجودة حتى نقدر نختبر
/// منطق [RealtimeSyncController] (متى يشترك/يلغي الاشتراك) بلا اتصال
/// شبكة فعلي، عبر تعويضها بتطبيق وهمي بالاختبار.
abstract interface class RealtimeChannelFactory {
  /// يشترك بقناة تسمع كل الجداول المذكورة لصف المستخدم [uid]، وبينادي
  /// [onChange] عند أي حدث. بيرجّع مقبض إلغاء الاشتراك.
  Object subscribeToTables({required String channelName, required List<String> tables, required String uid, required VoidCallback onChange});

  /// نفس [subscribeToTables] بلا فلتر عمود — للجداول اللي ملكية الصف
  /// فيها موزّعة على أكثر من عمود (`created_by_user_id`/
  /// `counterparty_user_id` بالدَّين المشترك)، حيث فلتر `eq` وحيد ما
  /// بيغطّي الحالتين. RLS بتحصر القراءة الفعلية، لا فلتر القناة.
  Object subscribeToTablesUnfiltered({required String channelName, required List<String> tables, required VoidCallback onChange});

  void unsubscribe(Object handle);
}

class SupabaseRealtimeChannelFactory implements RealtimeChannelFactory {
  @override
  Object subscribeToTables({required String channelName, required List<String> tables, required String uid, required VoidCallback onChange}) {
    var channel = supabaseClient.channel(channelName);
    for (final table in tables) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'user_id', value: uid),
        callback: (payload) => onChange(),
      );
    }
    channel.subscribe();
    return channel;
  }

  @override
  Object subscribeToTablesUnfiltered({required String channelName, required List<String> tables, required VoidCallback onChange}) {
    var channel = supabaseClient.channel(channelName);
    for (final table in tables) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        callback: (payload) => onChange(),
      );
    }
    channel.subscribe();
    return channel;
  }

  @override
  void unsubscribe(Object handle) => supabaseClient.removeChannel(handle as RealtimeChannel);
}

/// يفعّل مزامنة Supabase Realtime لمستخدمي Pro المسجّلين دخولهم فقط،
/// حسب [SyncPolicy.realtimeSyncEnabled].
///
/// **قرار التنفيذ**: عند أي حدث تغيير بجدول، بنعيد تحميل الكونترولر
/// المعني بالكامل (`load()`) بدل ترقيع الحالة محلياً سطراً بسطر. أبسط
/// وأقل عرضة للتعارض من دمج جزئي، والحمل خفيف أصلاً (حسابات شخص واحد
/// مش آلاف السجلات).
///
/// بيشترك بقناة واحدة لكل مجموعة جداول (أشخاص/مالية) بدل قناة لكل
/// جدول — أبسط لإدارة الاشتراك/الإلغاء عند تغيّر السياسة.
class RealtimeSyncController with WidgetsBindingObserver {
  RealtimeSyncController(
    this._ref, {
    RealtimeChannelFactory? channelFactory,
    String? Function()? uidReader,
    Duration? debounce,
    Duration? fallbackPollInterval,
  })  : _channels = channelFactory ?? SupabaseRealtimeChannelFactory(),
        _uidReader = uidReader ?? (() => _ref.read(authControllerProvider).user?.uid),
        _debounce = debounce ?? realtimeReloadDebounce,
        _fallbackPollInterval = fallbackPollInterval ?? realtimeFallbackPollInterval {
    try {
      WidgetsBinding.instance.addObserver(this);
      _lifecycleObserverRegistered = true;
    } on FlutterError {
      // Pure controller tests may not initialize a Flutter binding.
    }
    _ref.listen<SyncPolicy>(syncPolicyProvider, (previous, next) {
      if (next.realtimeSyncEnabled == previous?.realtimeSyncEnabled) return;
      if (next.realtimeSyncEnabled) {
        _subscribe();
      } else {
        _unsubscribe();
      }
    }, fireImmediately: true);
  }

  final Ref _ref;
  final RealtimeChannelFactory _channels;
  final String? Function() _uidReader;
  final Duration _debounce;
  final Duration _fallbackPollInterval;
  Object? _peopleChannel;
  Object? _financeChannel;
  Object? _sharedDebtChannel;
  Timer? _peopleDebounce;
  Timer? _financeDebounce;
  Timer? _sharedDebtDebounce;
  Timer? _fallbackPoll;
  bool _disposed = false;
  bool _lifecycleObserverRegistered = false;

  bool get isSubscribed => _peopleChannel != null || _financeChannel != null;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      _unsubscribe();
    } else if (state == AppLifecycleState.resumed && _ref.read(syncPolicyProvider).realtimeSyncEnabled) {
      _subscribe();
    }
  }

  void _subscribe() {
    if (isSubscribed) return;
    final uid = _uidReader();
    if (uid == null) return;

    _peopleChannel = _channels.subscribeToTables(
      channelName: 'realtime:people:$uid',
      tables: peopleRealtimeTables,
      uid: uid,
      // نجمّع الأحداث المتتالية بمؤقّت واحد بدل ما نعيد التحميل لكل
      // حدث على حدة — دفعة تغييرات من جهاز آخر (استيراد، مزامنة أولية)
      // بتصير تحميلاً واحداً لا عشرات.
      onChange: () => _debounced(_peopleDebounce, (timer) => _peopleDebounce = timer, () => _ref.read(peopleControllerProvider.notifier).load()),
    );
    _financeChannel = _channels.subscribeToTables(
      channelName: 'realtime:finance:$uid',
      tables: financeRealtimeTables,
      uid: uid,
      onChange: () => _debounced(_financeDebounce, (timer) => _financeDebounce = timer, () => _ref.read(financeControllerProvider.notifier).load()),
    );

    // بلا فلتر عمود عمداً (راجع تعليق sharedDebtRealtimeTables فوق) —
    // القناة بتوصل حدث لأي تغيير على الجداول الثلاثة لأي مستخدم، لكن
    // RLS بتمنع `load()` من قراءة أي شي المستخدم مش طرف فيه. يعني
    // "ضوضاء" حدث زيادة أحياناً (إعادة تحميل بلا تغيير فعلي ملموس)،
    // بس ما في تسريب بيانات — الأمان الحقيقي بالقاعدة لا بفلتر القناة.
    _sharedDebtChannel = _channels.subscribeToTablesUnfiltered(
      channelName: 'realtime:shared-debts:$uid',
      tables: sharedDebtRealtimeTables,
      onChange: () => _debounced(_sharedDebtDebounce, (timer) => _sharedDebtDebounce = timer, () => _ref.read(sharedDebtControllerProvider.notifier).load()),
    );

    // شبكة القناة نفسها بتتعافى تلقائياً (السلوك المدمج بـsupabase_flutter)،
    // بس ما في ضمان إنها تنجح دايماً بصمت — هالمؤقّت شبكة أمان مستقلة
    // عنها: تحديث دوري خفيف يضمن إنه أي انقطاع غير محسوس ما بيضل البيانات
    // قديمة إلى الأبد.
    _fallbackPoll = Timer.periodic(_fallbackPollInterval, (_) => _safeFallbackTick());
  }

  void _debounced(Timer? current, void Function(Timer?) setTimer, void Function() action) {
    current?.cancel();
    setTimer(Timer(_debounce, () {
      if (_disposed) return;
      _guarded(action);
    }));
  }

  void _safeFallbackTick() {
    if (_disposed) return;
    _guarded(() {
      _ref.read(peopleControllerProvider.notifier).load();
      _ref.read(financeControllerProvider.notifier).load();
      if (_sharedDebtChannel != null) _ref.read(sharedDebtControllerProvider.notifier).load();
    });
  }

  /// ينفّذ [action] ويبلع أي فشل قراءة سببه إن الحاوية انسكّرت بين لحظة
  /// جدولة المؤقّت وتنفيذه (سباق طبيعي بين `Timer` وتصريف Riverpod عند
  /// التخلّص — `cancel()` ما بيضمن دايماً إن نداء مجدوَل مسبقاً ما رح
  /// ينفّذ). فحص `_disposed` وحده مش كافٍ لأنه بيتحدّث بترتيب متزامن مع
  /// تصريف الحاوية نفسها، فممكن نوصل هالسطر قبل ما ينعكس التحديث.
  void _guarded(void Function() action) {
    try {
      action();
    } catch (error) {
      if (error is StateError && error.message.contains('disposed')) return;
      rethrow;
    }
  }

  void _unsubscribe() {
    if (_peopleChannel != null) _channels.unsubscribe(_peopleChannel!);
    if (_financeChannel != null) _channels.unsubscribe(_financeChannel!);
    if (_sharedDebtChannel != null) _channels.unsubscribe(_sharedDebtChannel!);
    _peopleChannel = null;
    _financeChannel = null;
    _sharedDebtChannel = null;
    _peopleDebounce?.cancel();
    _financeDebounce?.cancel();
    _sharedDebtDebounce?.cancel();
    _peopleDebounce = null;
    _financeDebounce = null;
    _sharedDebtDebounce = null;
    _fallbackPoll?.cancel();
    _fallbackPoll = null;
  }

  void dispose() {
    _disposed = true;
    if (_lifecycleObserverRegistered) WidgetsBinding.instance.removeObserver(this);
    _unsubscribe();
  }
}

/// بينبني مرة عند أول قراءة ويضل حياً طول عمر التطبيق — بيدير اشتراك
/// القنوات لحاله حسب `syncPolicyProvider`، فما بيحتاج أي واجهة تستدعيه.
final realtimeSyncControllerProvider = Provider<RealtimeSyncController>((ref) {
  final controller = RealtimeSyncController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});

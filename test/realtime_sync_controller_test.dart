import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:thimmah/core/entitlement/sync_policy.dart';
import 'package:thimmah/core/sync/realtime_sync_controller.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/people/domain/people_repository.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';
import 'package:thimmah/features/people/domain/person.dart';
import 'package:thimmah/features/shared_debt/domain/shared_debt.dart';
import 'package:thimmah/features/shared_debt/domain/shared_debt_repository.dart';
import 'package:thimmah/features/shared_debt/presentation/shared_debt_controller.dart';

/// قناة وهمية — بتسجّل كل اشتراك/إلغاء بلا أي اتصال شبكة فعلي، حتى
/// نقدر نختبر **متى** بيقرر [RealtimeSyncController] يشترك أو يلغي.
class FakeRealtimeChannelFactory implements RealtimeChannelFactory {
  final List<String> subscribedChannels = [];
  final List<String> unsubscribedChannels = [];
  final Map<Object, String> _handleNames = {};
  final Map<String, VoidCallback> onChangeByChannel = {};
  var _nextHandle = 0;

  @override
  Object subscribeToTables({required String channelName, required List<String> tables, required String uid, required VoidCallback onChange}) {
    subscribedChannels.add(channelName);
    onChangeByChannel[channelName] = onChange;
    final handle = _nextHandle++;
    _handleNames[handle] = channelName;
    return handle;
  }

  @override
  Object subscribeToTablesUnfiltered({required String channelName, required List<String> tables, required VoidCallback onChange}) {
    subscribedChannels.add(channelName);
    onChangeByChannel[channelName] = onChange;
    final handle = _nextHandle++;
    _handleNames[handle] = channelName;
    return handle;
  }

  @override
  void unsubscribe(Object handle) {
    final name = _handleNames.remove(handle);
    if (name != null) unsubscribedChannels.add(name);
  }
}

class MemoryPeopleRepository implements PeopleRepository {
  MemoryPeopleRepository(this.people);
  List<Person> people;
  int loadCount = 0;

  @override
  Future<List<Person>> loadPeople() async { loadCount++; return people; }
  @override
  Future<void> savePeople(List<Person> people) async => this.people = people;
  @override
  Future<void> upsertPerson(Person person) async {}
  @override
  Future<void> deletePerson(String personId) async {}
  @override
  Future<void> upsertTransaction(String personId, DebtTransaction transaction, {DateTime? expectedUpdatedAt}) async {}
  @override
  Future<void> deleteTransaction(String personId, String transactionId) async {}
}

class MemoryFinanceRepository implements FinanceRepository {
  int loadCount = 0;
  @override
  Future<FinanceSnapshot> load() async { loadCount++; return const FinanceSnapshot(); }
  @override
  Future<void> save(FinanceSnapshot s) async {}
  @override
  Future<void> saveMeta(FinanceSnapshot s) async {}
  @override
  Future<void> upsertRecord(FinanceCollection c, String id, Map<String, dynamic> d, {DateTime? expectedUpdatedAt}) async {}
  @override
  Future<void> deleteRecord(FinanceCollection c, String id) async {}
}

class MemorySharedDebtRepository implements SharedDebtRepository {
  int loadCount = 0;
  @override
  Future<List<SharedDebt>> loadSharedDebts() async { loadCount++; return const []; }
  @override
  Future<List<SharedDebtPayment>> loadPayments(String sharedDebtId) async => const [];
  @override
  Future<List<SharedDebtInvitation>> loadInvitations() async => const [];
  @override
  Future<SharedDebt> createSharedDebt({required double originalAmount, String currency = 'JOD', String description = '', String? ownerPersonId}) async =>
      SharedDebt(id: 'x', createdByUserId: 'u', originalAmount: originalAmount);
  @override
  Future<({String uid, String displayName})?> findUserByEmail(String email) async => null;
  @override
  Future<String?> findInviterName(String inviterUid) async => null;
  @override
  Future<SharedDebtInvitation> sendInvitation({required String sharedDebtId, required String inviteeUserId}) async =>
      SharedDebtInvitation(id: 'x', sharedDebtId: sharedDebtId, inviterUserId: 'u', inviteeUserId: inviteeUserId);
  @override
  Future<void> acceptInvitation(String invitationId) async {}
  @override
  Future<void> declineInvitation(String invitationId) async {}
  @override
  Future<void> cancelInvitation(String invitationId) async {}
  @override
  Future<SharedDebtPayment> addPayment({required String sharedDebtId, required double amount, String note = '', required String idempotencyKey}) async =>
      SharedDebtPayment(id: 'x', sharedDebtId: sharedDebtId, createdByUserId: 'u', amount: amount);
  @override
  Future<void> settle(String sharedDebtId) async {}
  @override
  Future<void> cancel(String sharedDebtId) async {}
}

/// بيلف `syncPolicyProvider` الحقيقي بحيث نقدر نبدّل قيمته يدوياً
/// بالاختبار (محاكاة انقطاع/عودة الشبكة أو تغيّر الاشتراك)، بلا ما
/// نحتاج نركّب حالة Firebase Auth حقيقية.
final _policyOverride = StateProvider<SyncPolicy>((ref) => const SyncPolicy(mode: StorageMode.local, realtimeSyncEnabled: false));

ProviderContainer _buildContainer({
  required FakeRealtimeChannelFactory channels,
  String? uid = 'user-1',
  MemoryPeopleRepository? peopleRepo,
  MemoryFinanceRepository? financeRepo,
  MemorySharedDebtRepository? sharedDebtRepo,
  Duration debounce = Duration.zero,
  Duration fallbackPollInterval = const Duration(days: 999),
}) {
  SharedPreferences.setMockInitialValues({});
  final testControllerProvider = Provider<RealtimeSyncController>((ref) => RealtimeSyncController(
        ref,
        channelFactory: channels,
        uidReader: () => uid,
        debounce: debounce,
        fallbackPollInterval: fallbackPollInterval,
      ));
  final container = ProviderContainer(overrides: [
    syncPolicyProvider.overrideWith((ref) => ref.watch(_policyOverride)),
    peopleControllerProvider.overrideWith((ref) => PeopleController(peopleRepo ?? MemoryPeopleRepository([]))),
    financeControllerProvider.overrideWith((ref) => FinanceController(financeRepo ?? MemoryFinanceRepository())),
    sharedDebtControllerProvider.overrideWith((ref) => SharedDebtController(sharedDebtRepo ?? MemorySharedDebtRepository())),
  ]);
  addTearDown(container.dispose);
  // بنفس الطريقة اللي `ThimmahApp` بتخلي فيها `syncPolicyProvider` حياً
  // (عبر `ref.watch` بشجرة الواجهة) — هون `ProviderContainer` مجرّد بلا
  // شجرة widgets، فلازم نستمع له صراحةً حتى يتحدّث مع كل تغيير بالسياسة.
  container.listen(syncPolicyProvider, (_, _) {}, fireImmediately: true);
  container.read(testControllerProvider); // بينبني الكونترولر ويربط الاستماع لـsyncPolicyProvider.
  return container;
}

void main() {
  group('RealtimeSyncController subscription lifecycle', () {
    test('does not subscribe when realtime sync is disabled', () {
      final channels = FakeRealtimeChannelFactory();
      _buildContainer(channels: channels);
      expect(channels.subscribedChannels, isEmpty);
    });

    test('subscribes to people, finance, and shared-debt channels once enabled', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);

      expect(channels.subscribedChannels, hasLength(3));
      expect(channels.subscribedChannels.any((name) => name.startsWith('realtime:people:')), isTrue);
      expect(channels.subscribedChannels.any((name) => name.startsWith('realtime:finance:')), isTrue);
      expect(channels.subscribedChannels.any((name) => name.startsWith('realtime:shared-debts:')), isTrue);
    });

    test('does not subscribe when enabled but no uid is available yet', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels, uid: null);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);

      expect(channels.subscribedChannels, isEmpty);
    });

    test('unsubscribes all channels when sync is disabled again (offline / signed out)', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);
      expect(channels.subscribedChannels, hasLength(3));

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.local, realtimeSyncEnabled: false);
      await Future<void>.delayed(Duration.zero);
      expect(channels.unsubscribedChannels, hasLength(3));
    });

    test('reconnect after being disabled subscribes fresh channels without duplicates', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels);

      // اتصال أول (تفعيل).
      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);
      // انقطاع (مثلاً الشبكة راحت أو المستخدم خرج).
      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.local, realtimeSyncEnabled: false);
      await Future<void>.delayed(Duration.zero);
      // عودة الاتصال.
      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);

      expect(channels.subscribedChannels, hasLength(6), reason: 'مرتين تفعيل × 3 قنوات = 6 اشتراكات، بلا تكرار زائد بنفس الحالة');
      expect(channels.unsubscribedChannels, hasLength(3));
    });

    test('flipping to the same enabled state twice does not resubscribe (no duplicate channels)', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);
      // نفس القيمة تماماً — انبثاق provider ثاني بلا تغيير فعلي بالقيمة.
      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);

      expect(channels.subscribedChannels, hasLength(3));
    });

    test('a remote change event reloads the corresponding controller', () async {
      final channels = FakeRealtimeChannelFactory();
      final peopleRepo = MemoryPeopleRepository([]);
      final financeRepo = MemoryFinanceRepository();
      final sharedDebtRepo = MemorySharedDebtRepository();
      final container = _buildContainer(channels: channels, peopleRepo: peopleRepo, financeRepo: financeRepo, sharedDebtRepo: sharedDebtRepo);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);
      await container.read(peopleControllerProvider.notifier).load();
      await container.read(financeControllerProvider.notifier).load();
      await container.read(sharedDebtControllerProvider.notifier).load();
      peopleRepo.loadCount = 0;
      financeRepo.loadCount = 0;
      sharedDebtRepo.loadCount = 0;

      final peopleChannelName = channels.subscribedChannels.firstWhere((name) => name.startsWith('realtime:people:'));
      channels.onChangeByChannel[peopleChannelName]!();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(peopleRepo.loadCount, 1, reason: 'حدث تغيير بجدول الأشخاص لازم يعيد تحميل PeopleController فقط');
      expect(financeRepo.loadCount, 0);
      expect(sharedDebtRepo.loadCount, 0);

      final financeChannelName = channels.subscribedChannels.firstWhere((name) => name.startsWith('realtime:finance:'));
      channels.onChangeByChannel[financeChannelName]!();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(financeRepo.loadCount, 1, reason: 'حدث تغيير بجدول مالي لازم يعيد تحميل FinanceController فقط');
      expect(sharedDebtRepo.loadCount, 0);

      final sharedDebtChannelName = channels.subscribedChannels.firstWhere((name) => name.startsWith('realtime:shared-debts:'));
      channels.onChangeByChannel[sharedDebtChannelName]!();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(sharedDebtRepo.loadCount, 1, reason: 'حدث تغيير بجدول الدَّين المشترك لازم يعيد تحميل SharedDebtController فقط');
      expect(peopleRepo.loadCount, 1);
      expect(financeRepo.loadCount, 1);
    });

    test('multiple rapid change events on the same channel are debounced into a single reload', () async {
      final channels = FakeRealtimeChannelFactory();
      final peopleRepo = MemoryPeopleRepository([]);
      final container = _buildContainer(
        channels: channels,
        peopleRepo: peopleRepo,
        debounce: const Duration(milliseconds: 50),
      );

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await container.read(peopleControllerProvider.notifier).load();
      peopleRepo.loadCount = 0;

      final peopleChannelName = channels.subscribedChannels.firstWhere((name) => name.startsWith('realtime:people:'));
      // خمس أحداث متتالية سريعة (أقل من فترة التجميع) — يحاكي دفعة
      // تغييرات من استيراد أو مزامنة أولية على جهاز آخر.
      for (var i = 0; i < 5; i++) {
        channels.onChangeByChannel[peopleChannelName]!();
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      // قبل ما تخلص فترة التجميع، ما لازم ينفّذ أي تحميل بعد.
      expect(peopleRepo.loadCount, 0);

      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(peopleRepo.loadCount, 1, reason: '5 أحداث سريعة لازم تتجمّع بتحميل واحد، لا 5');
    });

    test('events spaced further apart than the debounce window each trigger their own reload', () async {
      final channels = FakeRealtimeChannelFactory();
      final peopleRepo = MemoryPeopleRepository([]);
      final container = _buildContainer(
        channels: channels,
        peopleRepo: peopleRepo,
        debounce: const Duration(milliseconds: 20),
      );

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await container.read(peopleControllerProvider.notifier).load();
      peopleRepo.loadCount = 0;

      final peopleChannelName = channels.subscribedChannels.firstWhere((name) => name.startsWith('realtime:people:'));
      channels.onChangeByChannel[peopleChannelName]!();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(peopleRepo.loadCount, 1);

      channels.onChangeByChannel[peopleChannelName]!();
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(peopleRepo.loadCount, 2, reason: 'حدث وصل بعد ما خلصت فترة التجميع السابقة لازم يعيد تحميلاً مستقلاً');
    });
  });

  group('RealtimeSyncController fallback poll', () {
    test('periodically reloads all controllers as a safety net independent of channel events', () async {
      final channels = FakeRealtimeChannelFactory();
      final peopleRepo = MemoryPeopleRepository([]);
      final financeRepo = MemoryFinanceRepository();
      final sharedDebtRepo = MemorySharedDebtRepository();
      final container = _buildContainer(
        channels: channels,
        peopleRepo: peopleRepo,
        financeRepo: financeRepo,
        sharedDebtRepo: sharedDebtRepo,
        fallbackPollInterval: const Duration(milliseconds: 30),
      );

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await container.read(peopleControllerProvider.notifier).load();
      await container.read(financeControllerProvider.notifier).load();
      await container.read(sharedDebtControllerProvider.notifier).load();
      peopleRepo.loadCount = 0;
      financeRepo.loadCount = 0;
      sharedDebtRepo.loadCount = 0;

      // بلا أي حدث قناة إطلاقاً — فقط التايمر الدوري.
      await Future<void>.delayed(const Duration(milliseconds: 45));
      expect(peopleRepo.loadCount, greaterThanOrEqualTo(1), reason: 'الفحص الاحتياطي لازم يشتغل حتى بلا أي حدث Realtime');
      expect(financeRepo.loadCount, greaterThanOrEqualTo(1));
      expect(sharedDebtRepo.loadCount, greaterThanOrEqualTo(1));

      // نسكّر الحاوية صراحةً (بدل ما نعتمد على addTearDown فقط) حتى
      // نضمن إلغاء التايمر الدوري قبل ما يبلش الاختبار التالي — وإلا
      // ممكن يطلق التايمر المعلّق بمنتصف اختبار تاني على حاوية سكّرت.
      container.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 40));
    });

    test('stops firing once realtime sync is disabled', () async {
      final channels = FakeRealtimeChannelFactory();
      final peopleRepo = MemoryPeopleRepository([]);
      final container = _buildContainer(
        channels: channels,
        peopleRepo: peopleRepo,
        fallbackPollInterval: const Duration(milliseconds: 20),
      );

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await container.read(peopleControllerProvider.notifier).load();

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.local, realtimeSyncEnabled: false);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      peopleRepo.loadCount = 0;

      // لو التايمر ما انلغى صح، رح يستمر يطلق بعد إلغاء الاشتراك.
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(peopleRepo.loadCount, 0, reason: 'الفحص الاحتياطي لازم يتوقف مع إلغاء اشتراك Realtime');
    });
  });
}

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

/// بيلف `syncPolicyProvider` الحقيقي بحيث نقدر نبدّل قيمته يدوياً
/// بالاختبار (محاكاة انقطاع/عودة الشبكة أو تغيّر الاشتراك)، بلا ما
/// نحتاج نركّب حالة Firebase Auth حقيقية.
final _policyOverride = StateProvider<SyncPolicy>((ref) => const SyncPolicy(mode: StorageMode.local, realtimeSyncEnabled: false));

ProviderContainer _buildContainer({
  required FakeRealtimeChannelFactory channels,
  String? uid = 'user-1',
  MemoryPeopleRepository? peopleRepo,
  MemoryFinanceRepository? financeRepo,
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

    test('subscribes to people and finance channels once enabled', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);

      expect(channels.subscribedChannels, hasLength(2));
      expect(channels.subscribedChannels.any((name) => name.startsWith('realtime:people:')), isTrue);
      expect(channels.subscribedChannels.any((name) => name.startsWith('realtime:finance:')), isTrue);
    });

    test('does not subscribe when enabled but no uid is available yet', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels, uid: null);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);

      expect(channels.subscribedChannels, isEmpty);
    });

    test('unsubscribes both channels when sync is disabled again (offline / signed out)', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);
      expect(channels.subscribedChannels, hasLength(2));

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.local, realtimeSyncEnabled: false);
      await Future<void>.delayed(Duration.zero);
      expect(channels.unsubscribedChannels, hasLength(2));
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

      expect(channels.subscribedChannels, hasLength(4), reason: 'مرتين تفعيل × قناتين = 4 اشتراكات، بلا تكرار زائد بنفس الحالة');
      expect(channels.unsubscribedChannels, hasLength(2));
    });

    test('flipping to the same enabled state twice does not resubscribe (no duplicate channels)', () async {
      final channels = FakeRealtimeChannelFactory();
      final container = _buildContainer(channels: channels);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);
      // نفس القيمة تماماً — انبثاق provider ثاني بلا تغيير فعلي بالقيمة.
      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);

      expect(channels.subscribedChannels, hasLength(2));
    });

    test('a remote change event reloads the corresponding controller', () async {
      final channels = FakeRealtimeChannelFactory();
      final peopleRepo = MemoryPeopleRepository([]);
      final financeRepo = MemoryFinanceRepository();
      final container = _buildContainer(channels: channels, peopleRepo: peopleRepo, financeRepo: financeRepo);

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(Duration.zero);
      await container.read(peopleControllerProvider.notifier).load();
      await container.read(financeControllerProvider.notifier).load();
      peopleRepo.loadCount = 0;
      financeRepo.loadCount = 0;

      final peopleChannelName = channels.subscribedChannels.firstWhere((name) => name.startsWith('realtime:people:'));
      channels.onChangeByChannel[peopleChannelName]!();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(peopleRepo.loadCount, 1, reason: 'حدث تغيير بجدول الأشخاص لازم يعيد تحميل PeopleController فقط');
      expect(financeRepo.loadCount, 0);

      final financeChannelName = channels.subscribedChannels.firstWhere((name) => name.startsWith('realtime:finance:'));
      channels.onChangeByChannel[financeChannelName]!();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(financeRepo.loadCount, 1, reason: 'حدث تغيير بجدول مالي لازم يعيد تحميل FinanceController فقط');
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
    test('periodically reloads both controllers as a safety net independent of channel events', () async {
      final channels = FakeRealtimeChannelFactory();
      final peopleRepo = MemoryPeopleRepository([]);
      final financeRepo = MemoryFinanceRepository();
      final container = _buildContainer(
        channels: channels,
        peopleRepo: peopleRepo,
        financeRepo: financeRepo,
        fallbackPollInterval: const Duration(milliseconds: 30),
      );

      container.read(_policyOverride.notifier).state = const SyncPolicy(mode: StorageMode.cloud, realtimeSyncEnabled: true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await container.read(peopleControllerProvider.notifier).load();
      await container.read(financeControllerProvider.notifier).load();
      peopleRepo.loadCount = 0;
      financeRepo.loadCount = 0;

      // بلا أي حدث قناة إطلاقاً — فقط التايمر الدوري.
      await Future<void>.delayed(const Duration(milliseconds: 45));
      expect(peopleRepo.loadCount, greaterThanOrEqualTo(1), reason: 'الفحص الاحتياطي لازم يشتغل حتى بلا أي حدث Realtime');
      expect(financeRepo.loadCount, greaterThanOrEqualTo(1));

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

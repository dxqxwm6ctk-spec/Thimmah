import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/entitlement/entitlement_controller.dart';
import 'package:thimmah/core/entitlement/entitlement_state.dart';
import 'package:thimmah/core/entitlement/pro_plans.dart';
import 'package:thimmah/core/entitlement/store_service.dart';
import 'package:thimmah/core/entitlement/supabase_entitlement_source.dart';

const _plan = ProPlan(id: 'y', isYearly: true, price: 19.99, priceString: '', currencyCode: 'USD');
const _pro = EntitlementState(status: EntitlementStatus.pro, productId: appleYearlyProductId);

class FakeStore extends StoreService {
  EntitlementState? result = const EntitlementState.free();
  PurchaseFailure? failure;
  final events = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => events.stream;
  @override
  Future<void> start() async {}
  @override
  Future<EntitlementState?> entitlement() async => result;
  @override
  Future<void> purchase(ProPlan plan) async {
    if (failure != null) throw failure!;
    result = _pro;
  }

  @override
  Future<void> restore() async {}
}

class FakeEntitlementSource implements EntitlementSource {
  int readCount = 0;
  @override
  Future<EntitlementState?> read(String uid) async {
    readCount++;
    return null;
  }
}

void main() {
  const auth = AuthState(status: AuthStatus.unauthenticated);

  Future<(EntitlementController, FakeStore, FakeEntitlementSource)> build([FakeStore? store]) async {
    final fake = store ?? FakeStore();
    final source = FakeEntitlementSource();
    final controller = EntitlementController(fake, auth, source);
    addTearDown(controller.dispose);
    await pumpEventQueue();
    return (controller, fake, source);
  }

  test('guest without a subscription resolves to free, not stuck loading', () async {
    final (controller, _, source) = await build();
    expect(controller.state.status, EntitlementStatus.free);
    expect(source.readCount, 0);
  });

  test('an unreadable store on launch is free, never Pro', () async {
    final (controller, _, _) = await build(FakeStore()..result = null);
    expect(controller.state.status, EntitlementStatus.free);
  });

  test('purchase unlocks Pro', () async {
    final (controller, _, _) = await build();
    expect(await controller.purchase(_plan), isTrue);
    expect(controller.state.isPro, isTrue);
  });

  test('a cancelled purchase throws and stays free', () async {
    final (controller, store, _) = await build();
    store.failure = const PurchaseFailure(PurchaseFailureKind.cancelled);
    await expectLater(controller.purchase(_plan), throwsA(isA<PurchaseFailure>()));
    expect(controller.state.isPro, isFalse);
  });

  test('a transient read error keeps a subscriber Pro; a real expiry does not', () async {
    final (controller, store, _) = await build(FakeStore()..result = _pro);
    expect(controller.state.isPro, isTrue);
    store.result = null;
    store.events.add(null);
    await pumpEventQueue();
    expect(controller.state.isPro, isTrue);
    store.result = const EntitlementState.free();
    store.events.add(null);
    await pumpEventQueue();
    expect(controller.state.isPro, isFalse);
  });

  test('the real store service is inert off-device', () async {
    final service = StoreService();
    await service.start();
    expect((await service.entitlement())!.isPro, isFalse);
    expect(await service.plans(), isEmpty);
  });

  test('SupabaseEntitlementSource returns null when Supabase is not ready', () async {
    expect(await SupabaseEntitlementSource().read('any-uid'), isNull);
  });
}

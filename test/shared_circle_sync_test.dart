import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/notifications/reminder_service.dart';
import 'package:thimmah/features/savings_circles/data/shared_circle_repository.dart';
import 'package:thimmah/features/savings_circles/domain/savings_circle.dart';
import 'package:thimmah/features/savings_circles/presentation/savings_circle_controller.dart';

/// خادم وهمي بنفس قواعد 023: نسخة لكل صف، العضو بيعلّم دفعته بس،
/// حفظ المنظّم بنسخة قديمة بيفشل.
class _FakeServer {
  final rows = <String, Map<String, dynamic>>{};
  final versions = <String, int>{};
  final memberships = <String, Map<String, (String?, bool)>>{}; // circle → uid → (memberId, isAdmin)
  final invites = <String, String>{}; // code → circle
  var _next = 0;
}

class _FakeRemote implements SharedCircleRemote {
  _FakeRemote(this.server, this.uid);
  final _FakeServer server;
  final String uid;

  @override
  Future<List<SharedCircleRow>> loadMine() async => [
    for (final entry in server.memberships.entries)
      if (entry.value.containsKey(uid))
        SharedCircleRow(id: entry.key, payload: Map<String, dynamic>.from(server.rows[entry.key]!), version: server.versions[entry.key]!, myMemberId: entry.value[uid]!.$1, isOrganizer: entry.value[uid]!.$2),
  ];

  @override
  Future<SharedCircleRow> create(Map<String, dynamic> payload, {required String? myMemberId, required String displayName}) async {
    final id = 'srv-${server._next++}';
    server.rows[id] = payload;
    server.versions[id] = 1;
    server.memberships[id] = {uid: (myMemberId, true)};
    return SharedCircleRow(id: id, payload: payload, version: 1, myMemberId: myMemberId, isOrganizer: true);
  }

  @override
  Future<int> save(String circleId, Map<String, dynamic> payload, {required int expectedVersion}) async {
    if (!(server.memberships[circleId]?[uid]?.$2 ?? false)) throw const FormatException('admin only');
    if (server.versions[circleId] != expectedVersion) throw const CircleVersionConflict();
    server.rows[circleId] = payload;
    return server.versions[circleId] = expectedVersion + 1;
  }

  @override
  Future<int> setMyPayment(String circleId, int round, bool paid) async {
    final memberId = server.memberships[circleId]?[uid]?.$1 ?? (throw const FormatException('not a member'));
    final row = server.rows[circleId]!;
    final keys = {...(row['paid'] as List).cast<String>()}..remove('$round:$memberId');
    if (paid) keys.add('$round:$memberId');
    server.rows[circleId] = {...row, 'paid': keys.toList()};
    return server.versions[circleId] = server.versions[circleId]! + 1;
  }

  @override
  Future<(String, DateTime)> refreshInvite(String circleId) async {
    const code = 'ABC234';
    server.invites[code] = circleId;
    return (code, DateTime.now().add(const Duration(days: 7)));
  }

  @override
  Future<CircleInvitePreview?> previewInvite(String code) async {
    final id = server.invites[code];
    if (id == null) return null;
    final row = server.rows[id]!;
    return CircleInvitePreview(
      circleId: id,
      name: row['name'] as String,
      contribution: (row['contribution'] as num).toDouble(),
      frequency: row['frequency'] as String,
      members: [for (final member in row['members'] as List) ((member as Map)['id'] as String, member['name'] as String)],
      claimed: {for (final value in server.memberships[id]!.values) ?value.$1},
      creatorName: '',
    );
  }

  @override
  Future<String> acceptInvite(String code, {required String memberId, required String displayName}) async {
    final id = server.invites[code] ?? (throw const FormatException('bad code'));
    server.memberships[id]![uid] = (memberId, false);
    return id;
  }

  @override
  Future<void> leave(String circleId) async => server.memberships[circleId]!.remove(uid);

  @override
  Future<void> delete(String circleId) async {
    server.rows.remove(circleId);
    server.memberships.remove(circleId);
  }
}

Future<SavingsCircleController> _device(_FakeServer server, String uid) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  final controller = SavingsCircleController(preferences: preferences, reminders: NoopReminderService(), finance: () => throw UnimplementedError(), remote: _FakeRemote(server, uid), observeLifecycle: false);
  await controller.syncRemote();
  return controller;
}

const _members = [CircleMember(id: 'm1', name: 'حسن', isMe: true), CircleMember(id: 'm2', name: 'سارة'), CircleMember(id: 'm3', name: 'أحمد')];

void main() {
  late _FakeServer server;
  setUp(() => server = _FakeServer());

  Future<(SavingsCircleController, SavingsCircleController, String, String)> sharedPair() async {
    final organizer = await _device(server, 'user_a');
    final localId = await organizer.create(name: 'جمعية', contribution: 100, frequency: CircleFrequency.monthly, startDate: DateTime(2026, 12, 1), members: _members);
    final code = await organizer.share(localId);
    final member = await _device(server, 'user_b');
    final memberLocalId = (await member.acceptInvite(code, 'm2'))!;
    return (organizer, member, localId, memberLocalId);
  }

  test('sharing uploads a payload without device-only fields', () async {
    final organizer = await _device(server, 'user_a');
    final id = await organizer.create(name: 'جمعية', contribution: 100, frequency: CircleFrequency.monthly, startDate: DateTime(2026, 12, 1), members: _members);
    expect(await organizer.share(id), 'ABC234');
    final payload = server.rows.values.single;
    expect((payload['members'] as List).every((member) => !(member as Map).containsKey('isMe')), isTrue);
    expect(payload.containsKey('sharedId'), isFalse);
    expect(organizer.byId(id)!.isShared, isTrue);
    expect(organizer.byId(id)!.isOrganizer, isTrue);
  });

  test('joining shows the circle with my claimed slot as "me"', () async {
    final (_, member, _, memberLocalId) = await sharedPair();
    final circle = member.byId(memberLocalId)!;
    expect(circle.me?.id, 'm2');
    expect(circle.isOrganizer, isFalse);
    expect(circle.canEdit, isFalse);
    expect(circle.myRound, 1);
  });

  test('member marks own payment through the server and organizer sees it', () async {
    final (organizer, member, localId, memberLocalId) = await sharedPair();
    await member.togglePaid(memberLocalId, 0, 'm2');
    expect(member.byId(memberLocalId)!.isPaid(0, 'm2'), isTrue);
    await organizer.syncRemote();
    expect(organizer.byId(localId)!.isPaid(0, 'm2'), isTrue);
  });

  test('member cannot mark someone else or edit the circle', () async {
    final (_, member, _, memberLocalId) = await sharedPair();
    expect(() => member.togglePaid(memberLocalId, 0, 'm3'), throwsFormatException);
    expect(() => member.togglePayout(memberLocalId, 0), throwsFormatException);
    expect(() => member.update(member.byId(memberLocalId)!.copyWith(name: 'x')), throwsFormatException);
  });

  test('organizer save after a member write conflicts, then resyncs', () async {
    final (organizer, member, localId, memberLocalId) = await sharedPair();
    await member.togglePaid(memberLocalId, 0, 'm2'); // version bumps on server
    await expectLater(organizer.togglePayout(localId, 0), throwsA(isA<CircleVersionConflict>()));
    // بعد التعارض النسخة المحلية صارت محدّثة، والمحاولة التانية بتنجح بدون ما تمحي دفعة العضو.
    expect(organizer.byId(localId)!.isPaid(0, 'm2'), isTrue);
    await organizer.togglePayout(localId, 0);
    expect(organizer.byId(localId)!.isRoundComplete(0), isTrue);
    expect((server.rows.values.single['paid'] as List), contains('0:m2'));
  });

  test('member leaving removes the circle locally; organizer delete removes it for everyone', () async {
    final (organizer, member, localId, memberLocalId) = await sharedPair();
    await member.delete(memberLocalId);
    expect(member.state, isEmpty);
    expect(server.rows, isNotEmpty, reason: 'leaving must not delete the shared circle');

    final again = await _device(server, 'user_b');
    expect(again.state, isEmpty);

    await organizer.delete(localId);
    expect(server.rows, isEmpty);
  });

  test('circles deleted on the server disappear on sync, local ones stay', () async {
    final (_, member, _, _) = await sharedPair();
    await member.create(name: 'محلية', contribution: 10, frequency: CircleFrequency.weekly, startDate: DateTime(2026, 12, 1), members: _members);
    server.rows.clear();
    server.memberships.clear();
    await member.syncRemote();
    expect(member.state.map((circle) => circle.name), ['محلية']);
  });
}

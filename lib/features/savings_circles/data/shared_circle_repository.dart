import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/supabase/supabase_client.dart';

/// صف جمعية مشتركة كما يراه المستخدم الحالي.
class SharedCircleRow {
  const SharedCircleRow({required this.id, required this.payload, required this.version, required this.myMemberId, required this.isOrganizer, this.inviteCode, this.inviteExpiresAt});
  final String id;
  final Map<String, dynamic> payload;
  final int version;
  final String? myMemberId;
  final bool isOrganizer;
  final String? inviteCode;
  final DateTime? inviteExpiresAt;
}

class CircleInvitePreview {
  const CircleInvitePreview({required this.circleId, required this.name, required this.contribution, required this.frequency, required this.members, required this.claimed, required this.creatorName});
  final String circleId;
  final String name;
  final double contribution;
  final String frequency;

  /// (id, name) لكل خانة عضو بترتيب القبض.
  final List<(String, String)> members;

  /// خانات محجوزة من أعضاء انضموا قبل.
  final Set<String> claimed;
  final String creatorName;
}

/// المنظّم حفظ بنسخة قديمة — عضو عدّل بنفس اللحظة.
class CircleVersionConflict implements Exception {
  const CircleVersionConflict();
  @override
  String toString() => 'تحدّثت الجمعية من عضو ثاني — حدّثنا البيانات، جرّب مرة ثانية';
}

/// الوصول للجمعيات المشتركة (راجع `023_shared_circles.sql`).
abstract interface class SharedCircleRemote {
  Future<List<SharedCircleRow>> loadMine();
  Future<SharedCircleRow> create(Map<String, dynamic> payload, {required String? myMemberId, required String displayName});
  /// يرجّع النسخة الجديدة، أو يرمي [CircleVersionConflict].
  Future<int> save(String circleId, Map<String, dynamic> payload, {required int expectedVersion});
  Future<int> setMyPayment(String circleId, int round, bool paid);
  Future<(String code, DateTime expiresAt)> refreshInvite(String circleId);
  Future<CircleInvitePreview?> previewInvite(String code);
  Future<String> acceptInvite(String code, {required String memberId, required String displayName});
  Future<void> leave(String circleId);
  Future<void> delete(String circleId);
}

class SupabaseSharedCircleRepository implements SharedCircleRemote {
  SupabaseSharedCircleRepository(this.uid, {SupabaseClient? client}) : _client = client ?? supabaseClient;

  final String uid;
  final SupabaseClient _client;

  @override
  Future<List<SharedCircleRow>> loadMine() async {
    final memberships = await _client.from('shared_circle_members').select('circle_id, member_id, is_admin').eq('user_id', uid).eq('status', 'active');
    if (memberships.isEmpty) return const [];
    final byCircle = {for (final row in memberships) row['circle_id'] as String: row};
    final circles = await _client.from('shared_circles').select().inFilter('id', byCircle.keys.toList());
    return [
      for (final row in circles)
        SharedCircleRow(
          id: row['id'] as String,
          payload: Map<String, dynamic>.from(row['payload'] as Map),
          version: (row['version'] as num).toInt(),
          myMemberId: byCircle[row['id']]!['member_id'] as String?,
          isOrganizer: byCircle[row['id']]!['is_admin'] as bool? ?? false,
          inviteCode: row['invite_code'] as String?,
          inviteExpiresAt: row['invite_expires_at'] == null ? null : DateTime.tryParse(row['invite_expires_at'] as String),
        ),
    ];
  }

  @override
  Future<SharedCircleRow> create(Map<String, dynamic> payload, {required String? myMemberId, required String displayName}) async {
    try {
      final row = await _client.from('shared_circles').insert({'created_by_user_id': uid, 'payload': payload}).select().single();
      final id = row['id'] as String;
      await _client.from('shared_circle_members').insert({'circle_id': id, 'user_id': uid, 'member_id': myMemberId, 'display_name': displayName, 'is_admin': true});
      return SharedCircleRow(id: id, payload: payload, version: (row['version'] as num).toInt(), myMemberId: myMemberId, isOrganizer: true);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedCircleRepository.create', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<int> save(String circleId, Map<String, dynamic> payload, {required int expectedVersion}) async {
    try {
      final result = await _client.rpc('save_shared_circle', params: {'circle': circleId, 'new_payload': payload, 'expected_version': expectedVersion});
      if (result == null) throw const CircleVersionConflict();
      return (result as num).toInt();
    } on CircleVersionConflict {
      rethrow;
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedCircleRepository.save', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<int> setMyPayment(String circleId, int round, bool paid) async {
    try {
      final result = await _client.rpc('set_circle_payment', params: {'circle': circleId, 'round_index': round, 'paid': paid});
      return (result as num).toInt();
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedCircleRepository.setMyPayment', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<(String, DateTime)> refreshInvite(String circleId) async {
    final code = _inviteCode();
    final expires = DateTime.now().toUtc().add(const Duration(days: 7));
    await _client.from('shared_circles').update({'invite_code': code, 'invite_expires_at': expires.toIso8601String()}).eq('id', circleId);
    return (code, expires);
  }

  @override
  Future<CircleInvitePreview?> previewInvite(String code) async {
    final rows = await _client.rpc('get_circle_invite', params: {'code': code.trim()}) as List;
    if (rows.isEmpty) return null;
    final row = Map<String, dynamic>.from(rows.first as Map);
    return CircleInvitePreview(
      circleId: row['id'] as String,
      name: row['name'] as String? ?? '',
      contribution: (row['contribution'] as num?)?.toDouble() ?? 0,
      frequency: row['frequency'] as String? ?? 'monthly',
      members: [for (final member in (row['members'] as List? ?? const [])) ((member as Map)['id'] as String, member['name'] as String? ?? '')],
      claimed: {for (final id in (row['claimed'] as List? ?? const [])) id as String},
      creatorName: row['creator_name'] as String? ?? '',
    );
  }

  @override
  Future<String> acceptInvite(String code, {required String memberId, required String displayName}) async {
    try {
      final result = await _client.rpc('accept_circle_invite', params: {'code': code.trim(), 'member_slot': memberId, 'display_name': displayName});
      return result as String;
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'P0002') throw const FormatException('الدعوة غير صالحة أو انتهت صلاحيتها');
      if (error.code == '23505') throw const FormatException('هذا العضو انضم من حساب ثاني — اختر اسمك الصحيح');
      reportSyncFailure('SupabaseSharedCircleRepository.acceptInvite', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> leave(String circleId) => _client.rpc('leave_shared_circle', params: {'circle': circleId});

  @override
  Future<void> delete(String circleId) => _client.from('shared_circles').delete().eq('id', circleId);
}

String _inviteCode() {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(6, (_) => alphabet[random.nextInt(alphabet.length)]).join();
}

import 'dart:io';
import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../domain/shared_space.dart';

const spaceFilesBucket = 'space-files';

/// الوصول للمساحة المشتركة على Supabase (راجع `019_shared_spaces.sql`).
/// نفس بنية `SupabaseSharedRentRepository` — لا تنفيذ محلي، المشاركة
/// بطبيعتها بين مستخدمين.
class SupabaseSharedSpaceRepository {
  SupabaseSharedSpaceRepository(this.uid, {SupabaseClient? client}) : _client = client ?? supabaseClient;

  final String uid;
  final SupabaseClient _client;

  Future<List<SharedSpace>> loadSpaces() async {
    final rows = await _client.from('shared_spaces').select().order('created_at', ascending: false);
    return rows.map((row) => SharedSpace.fromRow(Map<String, dynamic>.from(row))).toList();
  }

  Future<List<SharedSpaceMember>> loadMembers(String spaceId) async {
    final rows = await _client.from('shared_space_members').select().eq('space_id', spaceId).order('joined_at');
    return rows.map((row) => SharedSpaceMember.fromRow(Map<String, dynamic>.from(row))).toList();
  }

  Future<List<SharedSpaceExpense>> loadExpenses(String spaceId) async {
    final rows = await _client.from('shared_space_expenses').select().eq('space_id', spaceId).isFilter('deleted_at', null).order('date', ascending: false);
    return rows.map((row) => SharedSpaceExpense.fromRow(Map<String, dynamic>.from(row))).toList();
  }

  Future<List<SharedPotEntry>> loadPotEntries(String spaceId) async {
    final rows = await _client.from('shared_space_pot_entries').select().eq('space_id', spaceId).order('created_at', ascending: false);
    return rows.map((row) => SharedPotEntry.fromRow(Map<String, dynamic>.from(row))).toList();
  }

  Future<List<SharedSettlement>> loadSettlements(String spaceId) async {
    final rows = await _client.from('shared_space_settlements').select().eq('space_id', spaceId).order('confirmed_at', ascending: false);
    return rows.map((row) => SharedSettlement.fromRow(Map<String, dynamic>.from(row))).toList();
  }

  // ── إنشاء وعضوية ───────────────────────────────────────────────

  Future<SharedSpace> createSpace({required String name, required String kind, required String mode, DateTime? startDate, DateTime? endDate, double? budget, required String creatorDisplayName}) async {
    try {
      final row = await _client
          .from('shared_spaces')
          .insert({
            'created_by_user_id': uid,
            'name': name,
            'kind': kind,
            'mode': mode,
            'start_date': startDate == null ? null : _dateOnly(startDate),
            'end_date': endDate == null ? null : _dateOnly(endDate),
            'budget': budget,
          })
          .select()
          .single();
      final space = SharedSpace.fromRow(Map<String, dynamic>.from(row));
      await _client.from('shared_space_members').insert({'space_id': space.id, 'user_id': uid, 'display_name': creatorDisplayName, 'status': 'active', 'is_admin': true});
      return space;
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedSpaceRepository.createSpace', error, stackTrace);
      rethrow;
    }
  }

  Future<void> updateSpace(String spaceId, Map<String, dynamic> values) async {
    try {
      await _client.from('shared_spaces').update(values).eq('id', spaceId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedSpaceRepository.updateSpace', error, stackTrace);
      rethrow;
    }
  }

  /// ينشئ/يجدّد رمز دعوة صالح 7 أيام.
  Future<SharedSpace> refreshInvite(String spaceId) async {
    final row = await _client
        .from('shared_spaces')
        .update({'invite_code': _inviteCode(), 'invite_expires_at': DateTime.now().toUtc().add(const Duration(days: 7)).toIso8601String()})
        .eq('id', spaceId)
        .select()
        .single();
    return SharedSpace.fromRow(Map<String, dynamic>.from(row));
  }

  Future<SpaceInvitePreview?> previewInvite(String code) async {
    final rows = await _client.rpc('get_space_invite', params: {'code': code.trim()});
    final list = rows as List;
    if (list.isEmpty) return null;
    return SpaceInvitePreview.fromRow(Map<String, dynamic>.from(list.first as Map));
  }

  Future<String> acceptInvite(String code, String displayName) async {
    try {
      final result = await _client.rpc('accept_space_invite', params: {'code': code.trim(), 'display_name': displayName});
      return result as String;
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'P0002') throw const FormatException('الدعوة غير صالحة أو انتهت صلاحيتها');
      reportSyncFailure('SupabaseSharedSpaceRepository.acceptInvite', error, stackTrace);
      rethrow;
    }
  }

  Future<void> leaveSpace(String spaceId) => _client.rpc('leave_shared_space', params: {'space': spaceId});

  Future<void> updateMember(String memberId, Map<String, dynamic> values) async {
    try {
      await _client.from('shared_space_members').update(values).eq('id', memberId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedSpaceRepository.updateMember', error, stackTrace);
      rethrow;
    }
  }

  // ── المصاريف ────────────────────────────────────────────────────

  Future<SharedSpaceExpense> addExpense({
    required String spaceId,
    required String title,
    required double amount,
    required DateTime date,
    required String category,
    required String splitType,
    required Map<String, double> payers,
    required Map<String, double> shares,
    bool isGift = false,
    Map<String, dynamic> payload = const {},
  }) async {
    try {
      final row = await _client
          .from('shared_space_expenses')
          .insert({
            'space_id': spaceId,
            'title': title,
            'amount': amount,
            'date': _dateOnly(date),
            'category': category,
            'split_type': splitType,
            'payers': payers,
            'shares': shares,
            'is_gift': isGift,
            'created_by': uid,
            'payload': payload,
          })
          .select()
          .single();
      return SharedSpaceExpense.fromRow(Map<String, dynamic>.from(row));
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedSpaceRepository.addExpense', error, stackTrace);
      rethrow;
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    try {
      await _client.from('shared_space_expenses').update({'deleted_at': DateTime.now().toUtc().toIso8601String()}).eq('id', expenseId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedSpaceRepository.deleteExpense', error, stackTrace);
      rethrow;
    }
  }

  // ── الصندوق ─────────────────────────────────────────────────────

  Future<SharedPotEntry> addPotEntry({required String spaceId, required String memberId, required String type, required double amount, String note = '', DateTime? date}) async {
    try {
      final row = await _client
          .from('shared_space_pot_entries')
          .insert({'space_id': spaceId, 'member_id': memberId, 'type': type, 'amount': amount, 'note': note, 'date': _dateOnly(date ?? DateTime.now()), 'created_by': uid})
          .select()
          .single();
      return SharedPotEntry.fromRow(Map<String, dynamic>.from(row));
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedSpaceRepository.addPotEntry', error, stackTrace);
      rethrow;
    }
  }

  // ── التسوية ─────────────────────────────────────────────────────

  Future<SharedSettlement> confirmSettlement({required String spaceId, required String fromMemberId, required String toMemberId, required double amount, String? method, String note = ''}) async {
    try {
      final row = await _client
          .from('shared_space_settlements')
          .insert({'space_id': spaceId, 'from_member_id': fromMemberId, 'to_member_id': toMemberId, 'amount': amount, 'method': method, 'note': note, 'confirmed_by': uid})
          .select()
          .single();
      return SharedSettlement.fromRow(Map<String, dynamic>.from(row));
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedSpaceRepository.confirmSettlement', error, stackTrace);
      rethrow;
    }
  }

  // ── المرفقات ────────────────────────────────────────────────────

  Future<String> uploadFile(String spaceId, File file) async {
    final extension = file.path.contains('.') ? file.path.split('.').last.toLowerCase() : 'jpg';
    final path = '$spaceId/${DateTime.now().millisecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}.$extension';
    try {
      await _client.storage.from(spaceFilesBucket).upload(path, file);
      return path;
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedSpaceRepository.uploadFile', error, stackTrace);
      rethrow;
    }
  }

  Future<String> signedUrl(String path) => _client.storage.from(spaceFilesBucket).createSignedUrl(path, 3600);
}

String _dateOnly(DateTime date) => '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String _inviteCode() {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(6, (_) => alphabet[random.nextInt(alphabet.length)]).join();
}

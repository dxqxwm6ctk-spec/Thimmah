import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../domain/shared_debt.dart';
import '../domain/shared_debt_repository.dart';

/// كود خطأ Postgres اللي trigger `check_shared_debt_payment_amount`
/// يرميه (راجع `supabase/migrations/010_shared_debts.sql`).
const _overpaymentErrorCode = '22003';

class SupabaseSharedDebtRepository implements SharedDebtRepository {
  SupabaseSharedDebtRepository(this.uid, {SupabaseClient? client}) : _client = client ?? supabaseClient;

  final String uid;
  final SupabaseClient _client;

  @override
  Future<List<SharedDebt>> loadSharedDebts() async {
    final rows = await _client.from('shared_debts').select().order('created_at', ascending: false);
    return rows.map((row) => _debtFromRow(Map<String, dynamic>.from(row))).toList();
  }

  @override
  Future<List<SharedDebtPayment>> loadPayments(String sharedDebtId) async {
    final rows = await _client
        .from('shared_debt_payments')
        .select()
        .eq('shared_debt_id', sharedDebtId)
        .order('created_at');
    return rows.map((row) => _paymentFromRow(Map<String, dynamic>.from(row))).toList();
  }

  @override
  Future<List<SharedDebtInvitation>> loadInvitations() async {
    final rows = await _client.from('shared_debt_invitations').select().order('created_at', ascending: false);
    return rows.map((row) => _invitationFromRow(Map<String, dynamic>.from(row))).toList();
  }

  @override
  Future<SharedDebt> createSharedDebt({
    required double originalAmount,
    String currency = 'JOD',
    String description = '',
    String? ownerPersonId,
  }) async {
    if (originalAmount <= 0) {
      throw const FormatException('المبلغ يجب أن يكون أكبر من صفر');
    }
    try {
      final row = await _client
          .from('shared_debts')
          .insert({
            'created_by_user_id': uid,
            'owner_person_id': ownerPersonId,
            'original_amount': originalAmount,
            'currency': currency,
            'description': description,
          })
          .select()
          .single();
      return _debtFromRow(Map<String, dynamic>.from(row));
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedDebtRepository.createSharedDebt', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<({String uid, String displayName})?> findUserByEmail(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return null;
    final rows = await _client.rpc('find_user_by_email', params: {'lookup_email': trimmed});
    final list = rows as List;
    if (list.isEmpty) return null;
    final row = Map<String, dynamic>.from(list.first as Map);
    final foundUid = row['uid'] as String?;
    if (foundUid == null) return null;
    if (foundUid == uid) {
      // لا يوجد فحص UI مانع لمشاركة دَين مع النفس — لازم يُرفض هون
      // لأن RLS ما يفرّق بين منشئ وطرف ثاني بنفس الـuid، وسماح هذا
      // بيخلّي شاشة الدَّين المشترك تعرض نفس المستخدم مرتين.
      throw const FormatException('لا يمكن مشاركة دَين مع نفسك');
    }
    return (uid: foundUid, displayName: row['display_name'] as String? ?? '');
  }

  @override
  Future<String?> findInviterName(String inviterUid) async {
    final result = await _client.rpc('find_inviter_name', params: {'inviter_uid': inviterUid});
    if (result == null) return null;
    final name = result as String;
    return name.isEmpty ? null : name;
  }

  @override
  Future<SharedDebtInvitation> sendInvitation({
    required String sharedDebtId,
    required String inviteeUserId,
  }) async {
    try {
      final row = await _client
          .from('shared_debt_invitations')
          .insert({
            'shared_debt_id': sharedDebtId,
            'inviter_user_id': uid,
            'invitee_user_id': inviteeUserId,
          })
          .select()
          .single();
      return _invitationFromRow(Map<String, dynamic>.from(row));
    } on PostgrestException catch (error, stackTrace) {
      // فهرس shared_debt_invitations_one_pending الجزئي يرفض دعوة
      // تانية لنفس الدَّين وفي وحدة معلّقة أصلاً — نحوّله لرسالة
      // مفهومة بدل رمز قيد خام.
      if (error.code == '23505') {
        throw const FormatException('في دعوة معلّقة لهذا الدَّين أصلاً');
      }
      reportSyncFailure('SupabaseSharedDebtRepository.sendInvitation', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> acceptInvitation(String invitationId) async {
    try {
      final invitationRow = await _client
          .from('shared_debt_invitations')
          .update({'status': 'accepted', 'responded_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', invitationId)
          .eq('invitee_user_id', uid)
          .select()
          .single();
      final invitation = _invitationFromRow(Map<String, dynamic>.from(invitationRow));
      await _client
          .from('shared_debts')
          .update({'counterparty_user_id': uid})
          .eq('id', invitation.sharedDebtId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedDebtRepository.acceptInvitation', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> declineInvitation(String invitationId) => _respondToInvitation(invitationId, 'declined');

  @override
  Future<void> cancelInvitation(String invitationId) => _respondToInvitation(invitationId, 'cancelled');

  Future<void> _respondToInvitation(String invitationId, String status) async {
    try {
      await _client
          .from('shared_debt_invitations')
          .update({'status': status, 'responded_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', invitationId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedDebtRepository._respondToInvitation:$status', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<SharedDebtPayment> addPayment({
    required String sharedDebtId,
    required double amount,
    String note = '',
    required String idempotencyKey,
  }) async {
    if (amount <= 0) {
      throw const FormatException('المبلغ يجب أن يكون أكبر من صفر');
    }
    try {
      final row = await _client
          .from('shared_debt_payments')
          .upsert({
            'shared_debt_id': sharedDebtId,
            'created_by_user_id': uid,
            'amount': amount,
            'note': note,
            'idempotency_key': idempotencyKey,
          }, onConflict: 'shared_debt_id,idempotency_key')
          .select()
          .single();
      return _paymentFromRow(Map<String, dynamic>.from(row));
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == _overpaymentErrorCode) {
        throw const SharedDebtOverpaymentException('المبلغ أكبر من المتبقي');
      }
      reportSyncFailure('SupabaseSharedDebtRepository.addPayment', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> settle(String sharedDebtId) async {
    try {
      await _client
          .from('shared_debts')
          .update({'status': 'settled', 'settled_at': DateTime.now().toUtc().toIso8601String()})
          .eq('id', sharedDebtId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedDebtRepository.settle', error, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> cancel(String sharedDebtId) async {
    try {
      await _client.from('shared_debts').update({'status': 'cancelled'}).eq('id', sharedDebtId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedDebtRepository.cancel', error, stackTrace);
      rethrow;
    }
  }

  SharedDebt _debtFromRow(Map<String, dynamic> row) => SharedDebt(
        id: row['id'] as String,
        createdByUserId: row['created_by_user_id'] as String,
        counterpartyUserId: row['counterparty_user_id'] as String?,
        ownerPersonId: row['owner_person_id'] as String?,
        originalAmount: (row['original_amount'] as num).toDouble(),
        currency: row['currency'] as String? ?? 'JOD',
        description: row['description'] as String? ?? '',
        status: SharedDebtStatus.values.byName(row['status'] as String? ?? 'active'),
        createdAt: _date(row['created_at']),
        updatedAt: _date(row['updated_at']),
        settledAt: _date(row['settled_at']),
      );

  SharedDebtPayment _paymentFromRow(Map<String, dynamic> row) => SharedDebtPayment(
        id: row['id'] as String,
        sharedDebtId: row['shared_debt_id'] as String,
        createdByUserId: row['created_by_user_id'] as String,
        amount: (row['amount'] as num).toDouble(),
        note: row['note'] as String? ?? '',
        status: SharedDebtPaymentStatus.values.byName(row['status'] as String? ?? 'active'),
        idempotencyKey: row['idempotency_key'] as String?,
        createdAt: _date(row['created_at']),
        updatedAt: _date(row['updated_at']),
      );

  SharedDebtInvitation _invitationFromRow(Map<String, dynamic> row) => SharedDebtInvitation(
        id: row['id'] as String,
        sharedDebtId: row['shared_debt_id'] as String,
        inviterUserId: row['inviter_user_id'] as String,
        inviteeUserId: row['invitee_user_id'] as String,
        status: SharedDebtInvitationStatus.values.byName(row['status'] as String? ?? 'pending'),
        createdAt: _date(row['created_at']),
        respondedAt: _date(row['responded_at']),
        expiresAt: _date(row['expires_at']),
      );
}

DateTime? _date(dynamic value) => value == null ? null : DateTime.tryParse(value.toString());

import 'dart:io';
import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../domain/shared_rent.dart';

const rentFilesBucket = 'rent-files';

/// الوصول للعقد المشترك على Supabase (راجع `017_shared_rent.sql`). لا
/// تنفيذ محلي — نفس منطق `SupabaseSharedDebtRepository`: المشاركة
/// بطبيعتها بين مستخدمين.
class SupabaseSharedRentRepository {
  SupabaseSharedRentRepository(this.uid, {SupabaseClient? client}) : _client = client ?? supabaseClient;

  final String uid;
  final SupabaseClient _client;

  Future<List<SharedRentContract>> loadContracts() async {
    final rows = await _client.from('shared_rent_contracts').select().order('created_at', ascending: false);
    return rows.map((row) => SharedRentContract.fromRow(Map<String, dynamic>.from(row))).toList();
  }

  Future<List<SharedRentPayment>> loadPayments(String contractId) async {
    final rows = await _client.from('shared_rent_payments').select().eq('contract_id', contractId).order('created_at', ascending: false);
    return rows.map((row) => SharedRentPayment.fromRow(Map<String, dynamic>.from(row))).toList();
  }

  Future<List<RentRequest>> loadRequests(String contractId) async {
    final rows = await _client.from('shared_rent_requests').select().eq('contract_id', contractId).order('created_at', ascending: false);
    return rows.map((row) => RentRequest.fromRow(Map<String, dynamic>.from(row))).toList();
  }

  // ── الدعوة ──────────────────────────────────────────────────────

  /// ينشئ العقد المشترك (أو يجدّد رمز دعوة عقد موجود لم يُربط بعد).
  Future<SharedRentContract> createInvite({
    String? existingId,
    required String landlordName,
    required String tenantName,
    required String propertyName,
    required String propertyType,
    required String unit,
    required double monthlyRent,
    required DateTime startDate,
    required DateTime endDate,
    required int dueDay,
    required double deposit,
    required bool shareReceipts,
    required bool shareContractFile,
  }) async {
    final values = {
      'landlord_name': landlordName,
      'tenant_name': tenantName,
      'property_name': propertyName,
      'property_type': propertyType,
      'unit': unit,
      'monthly_rent': monthlyRent,
      'start_date': _dateOnly(startDate),
      'end_date': _dateOnly(endDate),
      'due_day': dueDay.clamp(1, 28),
      'deposit': deposit,
      'share_receipts': shareReceipts,
      'share_contract_file': shareContractFile,
      'invite_code': _inviteCode(),
      'invite_expires_at': DateTime.now().toUtc().add(const Duration(days: 7)).toIso8601String(),
      'correction_note': null,
    };
    try {
      final row = existingId == null
          ? await _client.from('shared_rent_contracts').insert({...values, 'landlord_user_id': uid}).select().single()
          : await _client.from('shared_rent_contracts').update(values).eq('id', existingId).select().single();
      return SharedRentContract.fromRow(Map<String, dynamic>.from(row));
    } on PostgrestException catch (error, stackTrace) {
      // تصادم رمز دعوة (نادر جداً) — منعيد المحاولة مرة وحدة برمز جديد.
      if (error.code == '23505') {
        return createInvite(existingId: existingId, landlordName: landlordName, tenantName: tenantName, propertyName: propertyName, propertyType: propertyType, unit: unit, monthlyRent: monthlyRent, startDate: startDate, endDate: endDate, dueDay: dueDay, deposit: deposit, shareReceipts: shareReceipts, shareContractFile: shareContractFile);
      }
      reportSyncFailure('SupabaseSharedRentRepository.createInvite', error, stackTrace);
      rethrow;
    }
  }

  Future<RentInvitePreview?> previewInvite(String code) async {
    final rows = await _client.rpc('get_rent_invite', params: {'code': code.trim()});
    final list = rows as List;
    if (list.isEmpty) return null;
    return RentInvitePreview.fromRow(Map<String, dynamic>.from(list.first as Map));
  }

  Future<String> acceptInvite(String code, String displayName) async {
    try {
      final result = await _client.rpc('accept_rent_invite', params: {'code': code.trim(), 'display_name': displayName});
      return result as String;
    } on PostgrestException catch (error, stackTrace) {
      if (error.code == 'P0002') throw const FormatException('الدعوة غير صالحة أو انتهت صلاحيتها');
      reportSyncFailure('SupabaseSharedRentRepository.acceptInvite', error, stackTrace);
      rethrow;
    }
  }

  Future<void> flagInvite(String code, String note) => _client.rpc('flag_rent_invite', params: {'code': code.trim(), 'note': note});

  Future<void> updateContract(String contractId, Map<String, dynamic> values) async {
    try {
      await _client.from('shared_rent_contracts').update(values).eq('id', contractId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedRentRepository.updateContract', error, stackTrace);
      rethrow;
    }
  }

  // ── الدفعات ─────────────────────────────────────────────────────

  Future<SharedRentPayment> addPayment({
    required String contractId,
    required DateTime period,
    required double amount,
    required String method,
    required String reference,
    required bool confirmed,
    required String idempotencyKey,
    DateTime? paidAt,
    String? proofPath,
    String? receiptNumber,
  }) async {
    try {
      final row = await _client
          .from('shared_rent_payments')
          .upsert({
            'contract_id': contractId,
            'period': _dateOnly(period),
            'amount': amount,
            'method': method,
            'reference': reference,
            'proof_path': proofPath,
            'reported_by': uid,
            'status': confirmed ? 'confirmed' : 'reported',
            'receipt_number': receiptNumber,
            'paid_at': (paidAt ?? DateTime.now()).toUtc().toIso8601String(),
            'confirmed_at': confirmed ? DateTime.now().toUtc().toIso8601String() : null,
            'idempotency_key': idempotencyKey,
          }, onConflict: 'contract_id,idempotency_key')
          .select()
          .single();
      return SharedRentPayment.fromRow(Map<String, dynamic>.from(row));
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedRentRepository.addPayment', error, stackTrace);
      rethrow;
    }
  }

  Future<void> setPaymentStatus(String paymentId, SharedRentPaymentStatus status, {String? receiptNumber}) async {
    try {
      await _client.from('shared_rent_payments').update({
        'status': status.name,
        if (status == SharedRentPaymentStatus.confirmed) 'confirmed_at': DateTime.now().toUtc().toIso8601String(),
        'receipt_number': ?receiptNumber,
      }).eq('id', paymentId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedRentRepository.setPaymentStatus', error, stackTrace);
      rethrow;
    }
  }

  // ── الطلبات ─────────────────────────────────────────────────────

  Future<RentRequest> createRequest({required String contractId, required RentRequestKind kind, String description = '', RentRequestPriority priority = RentRequestPriority.normal, Map<String, dynamic> payload = const {}, List<String> photoPaths = const []}) async {
    try {
      final row = await _client
          .from('shared_rent_requests')
          .insert({
            'contract_id': contractId,
            'created_by': uid,
            'kind': kind.name,
            'description': description,
            'priority': priority.name,
            'payload': payload,
            'photo_paths': photoPaths,
          })
          .select()
          .single();
      return RentRequest.fromRow(Map<String, dynamic>.from(row));
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedRentRepository.createRequest', error, stackTrace);
      rethrow;
    }
  }

  Future<void> respondToRequest(String requestId, {required RentRequestStatus status, String? reply, Map<String, dynamic>? payload}) async {
    try {
      await _client.from('shared_rent_requests').update({
        'status': rentRequestStatusDbName(status),
        'reply': ?reply,
        'payload': ?payload,
        'responded_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', requestId);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedRentRepository.respondToRequest', error, stackTrace);
      rethrow;
    }
  }

  Future<void> leaveContract(String contractId) => _client.rpc('leave_rent_contract', params: {'contract': contractId});

  Future<void> acceptRenewal(String requestId) => _client.rpc('accept_rent_renewal', params: {'request': requestId});

  Future<void> approveDeposit(String requestId) => _client.rpc('approve_rent_deposit', params: {'request': requestId});

  // ── المرفقات ────────────────────────────────────────────────────

  /// يرفع ملفاً لمجلد العقد ويرجّع مساره داخل الحاوية.
  Future<String> uploadFile(String contractId, File file) async {
    final extension = file.path.contains('.') ? file.path.split('.').last.toLowerCase() : 'jpg';
    final path = '$contractId/${DateTime.now().millisecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}.$extension';
    try {
      await _client.storage.from(rentFilesBucket).upload(path, file);
      return path;
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseSharedRentRepository.uploadFile', error, stackTrace);
      rethrow;
    }
  }

  Future<String> signedUrl(String path) => _client.storage.from(rentFilesBucket).createSignedUrl(path, 3600);
}

String _dateOnly(DateTime date) => '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// رمز دعوة قصير سهل الإملاء بالهاتف — بلا 0/O/1/I.
String _inviteCode() {
  const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(6, (_) => alphabet[random.nextInt(alphabet.length)]).join();
}

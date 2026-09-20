import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/settings/settings_controller.dart';
import '../data/receipt_repository.dart';
import '../domain/receipt.dart';

final receiptRepositoryProvider = Provider<ReceiptRepository>((ref) => ReceiptRepository(ref.watch(sharedPreferencesProvider)));

final receiptControllerProvider = StateNotifierProvider<ReceiptController, AsyncValue<List<Receipt>>>(
  (ref) => ReceiptController(ref.watch(receiptRepositoryProvider)),
);

class ReceiptController extends StateNotifier<AsyncValue<List<Receipt>>> {
  ReceiptController(this.repository) : super(const AsyncLoading()) {
    load();
  }
  final ReceiptRepository repository;

  Future<void> load() async {
    try {
      final receipts = await repository.load();
      state = AsyncData(receipts);
    } catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }

  List<Receipt> get _receipts => state.valueOrNull ?? const [];

  /// ينسخ ملف الصورة الملتقطة لمخزن الفواتير الدائم وينشئ سجل فاتورة
  /// جديد — `transactionId` اختياري: `null` يعني فاتورة غير مربوطة
  /// (تُربط لاحقاً، أو تضل بالأرشيف بلا عملية).
  Future<Receipt> capture({required File imageFile, String? transactionId, String? merchantName}) async {
    final id = newId();
    final stored = await repository.storeImage(imageFile, id);
    final receipt = Receipt(id: id, imagePath: stored.path, capturedAt: DateTime.now(), fileSizeBytes: stored.sizeBytes, transactionId: transactionId, merchantName: merchantName);
    await repository.add(receipt);
    state = AsyncData([receipt, ..._receipts]);
    return receipt;
  }

  Future<void> linkToTransaction(String receiptId, String transactionId) async {
    final index = _receipts.indexWhere((item) => item.id == receiptId);
    if (index < 0) return;
    final updated = _receipts[index].copyWith(transactionId: transactionId);
    await repository.update(updated);
    final list = [..._receipts]..[index] = updated;
    state = AsyncData(list);
  }

  /// يحذف فاتورة وملفها على القرص.
  Future<void> delete(String id) async {
    await repository.delete(id);
    state = AsyncData(_receipts.where((item) => item.id != id).toList());
  }

  /// يفكّ ربط كل فواتير عملية محذوفة بدل حذفها — يُستدعى من شاشة
  /// حذف العملية المالية.
  Future<void> unlinkTransaction(String transactionId) async {
    await repository.unlinkTransaction(transactionId);
    state = AsyncData(_receipts.map((item) => item.transactionId == transactionId ? item.copyWith(clearTransactionId: true) : item).toList());
  }

  List<Receipt> forTransaction(String transactionId) => _receipts.where((item) => item.transactionId == transactionId).toList();
}

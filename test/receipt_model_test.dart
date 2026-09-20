import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/receipts/domain/receipt.dart';

void main() {
  group('Receipt toJson/fromJson', () {
    test('round-trips all fields', () {
      final receipt = Receipt(
        id: 'r1',
        imagePath: '/docs/receipts/r1.jpg',
        transactionId: 't1',
        capturedAt: DateTime(2026, 9, 20, 10, 30),
        merchantName: 'سوبرماركت الأمانة',
        fileSizeBytes: 123456,
      );

      final restored = Receipt.fromJson(receipt.toJson());

      expect(restored.id, receipt.id);
      expect(restored.imagePath, receipt.imagePath);
      expect(restored.transactionId, receipt.transactionId);
      expect(restored.capturedAt, receipt.capturedAt);
      expect(restored.merchantName, receipt.merchantName);
      expect(restored.fileSizeBytes, receipt.fileSizeBytes);
    });

    test('round-trips with null optional fields (unlinked, no merchant)', () {
      final receipt = Receipt(id: 'r2', imagePath: '/docs/receipts/r2.jpg', capturedAt: DateTime(2026, 1, 1), fileSizeBytes: 0);

      final restored = Receipt.fromJson(receipt.toJson());

      expect(restored.transactionId, isNull);
      expect(restored.merchantName, isNull);
      expect(restored.fileSizeBytes, 0);
    });

    test('toJson never embeds image bytes, only the path string', () {
      final receipt = Receipt(id: 'r3', imagePath: '/docs/receipts/r3.jpg', capturedAt: DateTime(2026, 1, 1), fileSizeBytes: 10);
      final json = receipt.toJson();
      expect(json['imagePath'], isA<String>());
      expect(json.containsKey('imageBytes'), isFalse);
      expect(json.containsKey('bytes'), isFalse);
    });

    test('fromJson tolerates a missing fileSizeBytes (defaults to 0)', () {
      final json = {'id': 'r4', 'imagePath': '/x.jpg', 'capturedAt': DateTime(2026, 1, 1).toIso8601String()};
      final restored = Receipt.fromJson(json);
      expect(restored.fileSizeBytes, 0);
    });
  });

  group('Receipt.copyWith', () {
    test('clearTransactionId unlinks without touching other fields', () {
      final receipt = Receipt(id: 'r5', imagePath: '/x.jpg', transactionId: 't1', capturedAt: DateTime(2026, 1, 1), fileSizeBytes: 5, merchantName: 'محل');
      final unlinked = receipt.copyWith(clearTransactionId: true);
      expect(unlinked.transactionId, isNull);
      expect(unlinked.merchantName, 'محل');
      expect(unlinked.id, receipt.id);
    });

    test('passing transactionId links a previously unlinked receipt', () {
      final receipt = Receipt(id: 'r6', imagePath: '/x.jpg', capturedAt: DateTime(2026, 1, 1), fileSizeBytes: 5);
      final linked = receipt.copyWith(transactionId: 't9');
      expect(linked.transactionId, 't9');
    });
  });
}

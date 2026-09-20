import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/features/receipts/data/receipt_repository.dart';
import 'package:thimmah/features/receipts/domain/receipt.dart';

/// تنفيذ وهمي لـ`PathProviderPlatform` يشير لمجلد مؤقت خاص بالاختبار،
/// بلا حاجة لقناة منصّة فعلية.
class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.docsPath);
  final String docsPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => docsPath;
}

void main() {
  late Directory tempDir;
  late ReceiptRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('thimmah_receipts_test_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    repository = ReceiptRepository(preferences);
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  Future<File> makeSourceImage(String name) async {
    final file = File('${tempDir.path}/$name');
    await file.writeAsBytes(List<int>.filled(42, 1));
    return file;
  }

  group('ReceiptRepository', () {
    test('load returns empty list when nothing stored yet', () async {
      expect(await repository.load(), isEmpty);
    });

    test('add then load round-trips a receipt', () async {
      final receipt = Receipt(id: 'r1', imagePath: '/x/r1.jpg', capturedAt: DateTime(2026, 9, 20), fileSizeBytes: 10, merchantName: 'بقالة');
      await repository.add(receipt);

      final loaded = await repository.load();
      expect(loaded, hasLength(1));
      expect(loaded.single.id, 'r1');
      expect(loaded.single.merchantName, 'بقالة');
    });

    test('storeImage copies the source file into the receipts directory and reports its size', () async {
      final source = await makeSourceImage('source.jpg');
      final stored = await repository.storeImage(source, 'abc123');

      expect(stored.path, endsWith('abc123.jpg'));
      expect(await File(stored.path).exists(), isTrue);
      expect(stored.sizeBytes, 42);
    });

    test('update replaces a stored receipt by id', () async {
      final receipt = Receipt(id: 'r1', imagePath: '/x/r1.jpg', capturedAt: DateTime(2026, 9, 20), fileSizeBytes: 10);
      await repository.add(receipt);

      await repository.update(receipt.copyWith(transactionId: 't1'));

      final loaded = await repository.load();
      expect(loaded.single.transactionId, 't1');
    });

    test('delete removes the record AND deletes the underlying image file from disk', () async {
      final source = await makeSourceImage('to_delete.jpg');
      final stored = await repository.storeImage(source, 'del1');
      final receipt = Receipt(id: 'del1', imagePath: stored.path, capturedAt: DateTime(2026, 9, 20), fileSizeBytes: stored.sizeBytes);
      await repository.add(receipt);
      expect(await File(stored.path).exists(), isTrue);

      await repository.delete('del1');

      expect(await repository.load(), isEmpty);
      expect(await File(stored.path).exists(), isFalse, reason: 'deleting a receipt must not leak its image file');
    });

    test('delete of an unknown id is a no-op and does not throw', () async {
      await repository.add(Receipt(id: 'keep', imagePath: '/x/keep.jpg', capturedAt: DateTime(2026, 9, 20), fileSizeBytes: 1));
      await repository.delete('ghost');
      expect(await repository.load(), hasLength(1));
    });

    test('unlinkTransaction clears transactionId but does NOT delete the receipt (orphaning, not cascading)', () async {
      final linked = Receipt(id: 'r1', imagePath: '/x/r1.jpg', transactionId: 't1', capturedAt: DateTime(2026, 9, 20), fileSizeBytes: 10);
      final other = Receipt(id: 'r2', imagePath: '/x/r2.jpg', transactionId: 't2', capturedAt: DateTime(2026, 9, 20), fileSizeBytes: 10);
      await repository.add(linked);
      await repository.add(other);

      await repository.unlinkTransaction('t1');

      final loaded = await repository.load();
      expect(loaded, hasLength(2), reason: 'unlinking must not delete any receipt records');
      final unlinked = loaded.firstWhere((item) => item.id == 'r1');
      final untouched = loaded.firstWhere((item) => item.id == 'r2');
      expect(unlinked.transactionId, isNull);
      expect(untouched.transactionId, 't2', reason: 'unlinking one transaction must not affect receipts linked to a different one');
    });

    test('unlinkTransaction with no matching receipts is a harmless no-op', () async {
      await repository.add(Receipt(id: 'r1', imagePath: '/x/r1.jpg', transactionId: 't1', capturedAt: DateTime(2026, 9, 20), fileSizeBytes: 10));
      await repository.unlinkTransaction('no-such-transaction');
      final loaded = await repository.load();
      expect(loaded.single.transactionId, 't1');
    });
  });
}

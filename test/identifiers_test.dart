import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/data/identifiers.dart';

void main() {
  test('newId returns RFC 4122 v4 identifiers', () {
    final id = newId();
    expect(id.length, 36);
    expect(id[14], '4', reason: 'version nibble');
    expect('89ab'.contains(id[19]), isTrue, reason: 'variant nibble');
    expect(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$').hasMatch(id), isTrue);
  });

  test('newId does not collide in a tight loop', () {
    // الحلقة السريعة هي بالضبط شكل استيراد نسخة احتياطية، وهي الحالة
    // اللي كان بيفشل فيها المولّد القديم المبني على الطابع الزمني.
    final ids = <String>{};
    for (var i = 0; i < 50000; i++) {
      expect(ids.add(newId()), isTrue, reason: 'duplicate at $i');
    }
  });
}

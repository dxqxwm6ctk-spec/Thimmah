import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/features/splash/presentation/thimmah_splash_screen.dart';

void main() {
  testWidgets('splash finishes after its minimum duration', (tester) async {
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        home: ThimmahSplashScreen(
          minDuration: const Duration(seconds: 3),
          onFinished: () => finished = true,
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 3));

    expect(finished, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

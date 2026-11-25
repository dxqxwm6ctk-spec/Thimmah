import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_flat_screen.dart';
import 'space_home_screen.dart';
import 'space_pot_screen.dart';

/// نقطة الدخول الذكية لأي مساحة — تختار الشاشة الرئيسية المناسبة
/// حسب النوع وطريقة العمل، بلا حاجة للمتصفّح (caller) يعرف الفرق:
///   - وضع الصندوق → `SpacePotScreen` (S10).
///   - سكن مشترك (تقسيم/تسوية) → `SpaceFlatScreen` (S9، فواتير ودورة).
///   - غير ذلك → `SpaceHomeScreen` (S4، دفتر مصاريف عادي).
class SpaceEntryScreen extends ConsumerWidget {
  const SpaceEntryScreen({super.key, required this.spaceId});
  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == spaceId).firstOrNull;
    if (space == null) return SpaceHomeScreen(spaceId: spaceId);
    if (space.isPot) return SpacePotScreen(spaceId: spaceId);
    if (space.kind == SpaceKind.flat) return SpaceFlatScreen(spaceId: spaceId);
    return SpaceHomeScreen(spaceId: spaceId);
  }
}

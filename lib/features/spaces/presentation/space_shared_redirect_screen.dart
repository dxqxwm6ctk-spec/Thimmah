import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'space_controller.dart';
import 'shared_space_controller.dart';

/// هدف إشعارات المساحة المشتركة: `/spaces/shared/<معرّف الخادم>`.
///
/// نفس فكرة `RentSharedRedirectScreen`: كل عضو عنده معرّف محلي مختلف
/// لنفس المساحة، فنحدّث من الخادم أولاً ثم نترجم للمساحة المحلية.
class SpaceSharedRedirectScreen extends ConsumerStatefulWidget {
  const SpaceSharedRedirectScreen({super.key, required this.sharedSpaceId});
  final String sharedSpaceId;
  @override
  ConsumerState<SpaceSharedRedirectScreen> createState() => _SpaceSharedRedirectScreenState();
}

class _SpaceSharedRedirectScreenState extends ConsumerState<SpaceSharedRedirectScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolve());
  }

  Future<void> _resolve() async {
    try {
      await ref.read(sharedSpaceControllerProvider.notifier).load();
    } catch (_) {
      // بلا شبكة: نكمل بالنسخة المحلية لو موجودة أصلاً.
    }
    if (!mounted) return;
    final local = ref.read(spaceControllerProvider.notifier).bySharedId(widget.sharedSpaceId);
    final target = local == null ? '/spaces' : '/spaces/${local.id}';
    if (context.canPop()) {
      context.pushReplacement(target);
    } else {
      context.go(target);
    }
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

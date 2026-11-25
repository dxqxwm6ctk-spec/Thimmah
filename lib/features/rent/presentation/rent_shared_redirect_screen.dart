import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'rent_controller.dart';
import 'shared_rent_controller.dart';

/// هدف إشعارات العقد المشترك: `/rent/shared/<معرّف الخادم>?to=...`.
///
/// الإشعار الواحد يوصل للطرفين بنفس المسار، بس كل طرف عنده عقد محلي
/// بمعرّف مختلف — فهون نحدّث من الخادم أولاً (حتى تنعكس الدفعة/الطلب
/// الجديد اللي سبّب الإشعار)، ثم نترجم للعقد المحلي ونستبدل الشاشة.
class RentSharedRedirectScreen extends ConsumerStatefulWidget {
  const RentSharedRedirectScreen({super.key, required this.sharedContractId, this.to, this.requestId});
  final String sharedContractId;

  /// `requests` | `renewal` | `deposit` — أو `null` لصفحة العقد نفسها.
  final String? to;
  final String? requestId;

  @override
  ConsumerState<RentSharedRedirectScreen> createState() => _RentSharedRedirectScreenState();
}

class _RentSharedRedirectScreenState extends ConsumerState<RentSharedRedirectScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolve());
  }

  Future<void> _resolve() async {
    try {
      await ref.read(sharedRentControllerProvider.notifier).load();
    } catch (_) {
      // بلا شبكة: نكمل بالنسخة المحلية — العقد نفسه موجود عادةً.
    }
    if (!mounted) return;
    final local = ref.read(rentControllerProvider.notifier).bySharedId(widget.sharedContractId);
    final request = widget.requestId;
    final target = local == null
        ? '/rent'
        : switch (widget.to) {
            'requests' => '/rent/${local.id}/requests',
            'renewal' when request != null => '/rent/${local.id}/renewal/$request',
            'deposit' when request != null => '/rent/${local.id}/deposit/$request',
            _ => '/rent/${local.id}',
          };
    if (context.canPop()) {
      context.pushReplacement(target);
    } else {
      context.go(target);
    }
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}

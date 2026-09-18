import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../../../core/entitlement/entitlement_controller.dart';
import '../../../core/entitlement/entitlement_state.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../core/entitlement/revenuecat_service.dart';
import '../../../core/theme/app_theme.dart';

/// شاشة الاشتراك.
///
/// بتستعمل Paywall الجاهز من RevenueCat بدل واجهة مكتوبة يدوياً: التصميم
/// والأسعار والترجمة بتتحكم فيها من لوحة RevenueCat بلا إصدار تحديث
/// للتطبيق، وبتدعم اختبارات A/B جاهزة.
class ProScreen extends ConsumerStatefulWidget {
  const ProScreen({super.key});

  @override
  ConsumerState<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends ConsumerState<ProScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final entitlement = ref.watch(entitlementProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('ذمّتي Pro')),
      body: SafeArea(
        child: entitlement.isLoading
            ? const Center(child: CircularProgressIndicator())
            : entitlement.isPro
                ? _ActiveSubscription(entitlement: entitlement, busy: _busy, onManage: _openCustomerCenter)
                : _Upsell(busy: _busy, onSubscribe: _openPaywall, onRestore: _restore),
      ),
    );
  }

  /// عرض الـPaywall.
  ///
  /// `presentPaywallIfNeeded` بتتحقق من الاستحقاق أولاً وما بتعرض شي
  /// للمشترك أصلاً — أنضف من فحص يدوي قبل العرض.
  Future<void> _openPaywall() async {
    final revenueCat = ref.read(revenueCatServiceProvider);
    if (!revenueCat.isConfigured) {
      _show('الاشتراكات غير متاحة حالياً. تأكد من إعداد RevenueCat وإعادة بناء التطبيق.');
      return;
    }

    setState(() => _busy = true);
    try {
      final result = await RevenueCatUI.presentPaywallIfNeeded(
        thimmahEntitlementId,
        displayCloseButton: true,
      );
      if (!mounted) return;

      switch (result) {
        case PaywallResult.purchased:
        case PaywallResult.restored:
          // نعيد القراءة حتى تنعكس الحالة فوراً بكل الشاشات.
          await ref.read(entitlementProvider.notifier).refresh();
          if (mounted) _show('تم تفعيل اشتراكك، شكراً لك');
        case PaywallResult.error:
          _show('تعذّر إتمام العملية، حاول مرة أخرى');
        case PaywallResult.cancelled:
        case PaywallResult.notPresented:
          break; // تصرّف عادي — بلا رسالة
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// مركز العملاء: إلغاء، استرداد، تغيير الخطة، وتواصل — جاهز من
  /// RevenueCat. وجوده بيقلّل طلبات الدعم وبيغطي متطلبات المتجرين.
  Future<void> _openCustomerCenter() async {
    setState(() => _busy = true);
    try {
      await RevenueCatUI.presentCustomerCenter();
      if (!mounted) return;
      // الحالة ممكن تتغيّر جوا المركز (إلغاء مثلاً).
      await ref.read(entitlementProvider.notifier).refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// آبل بتشترط زر استعادة ظاهر لأي تطبيق فيه اشتراكات.
  Future<void> _restore() async {
    setState(() => _busy = true);
    try {
      final restored = await ref.read(entitlementProvider.notifier).restore();
      if (!mounted) return;
      _show(restored ? 'تمت استعادة اشتراكك' : 'ما لقينا اشتراكاً سابقاً على هذا الحساب');
    } on PurchaseFailure catch (error) {
      if (mounted && !error.cancelled) _show(error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Upsell extends StatelessWidget {
  const _Upsell({required this.busy, required this.onSubscribe, required this.onRestore});
  final bool busy;
  final VoidCallback onSubscribe;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      children: [
        const SizedBox(height: 12),
        const Icon(Icons.workspace_premium_outlined, size: 72, color: AppTheme.navy),
        const SizedBox(height: 20),
        Text('ذمّتي Pro',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text('بياناتك محفوظة ومتزامنة على كل أجهزتك',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey)),
        const SizedBox(height: 32),

        // ملاحظة: الأسعار والخطط بتنعرض داخل الـPaywall تبع RevenueCat،
        // فما منكررها هون حتى ما تتعارض مع اللوحة لو تغيّرت.
        //
        // القائمة بتيجي من `PremiumFeature` وبتستثني غير المبني تلقائياً:
        // ما منقدر نعلن عن ميزة ما انبنت حتى لو انضافت للتعداد.
        for (final feature in advertisablePremiumFeatures)
          _Benefit(icon: feature.icon, title: feature.title, body: feature.description),

        const SizedBox(height: 32),
        FilledButton(
          onPressed: busy ? null : onSubscribe,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            backgroundColor: AppTheme.navy,
          ),
          child: busy
              ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('اشترك الآن', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 8),
        TextButton(onPressed: busy ? null : onRestore, child: const Text('استعادة المشتريات')),
      ],
    );
  }
}

class _ActiveSubscription extends StatelessWidget {
  const _ActiveSubscription({required this.entitlement, required this.busy, required this.onManage});
  final EntitlementState entitlement;
  final bool busy;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final days = entitlement.daysRemaining;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
      children: [
        const Icon(Icons.verified_outlined, size: 72, color: AppTheme.mint),
        const SizedBox(height: 18),
        Text('اشتراكك فعّال',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),

        Card(
          child: Column(children: [
            if (entitlement.isLifetime)
              const ListTile(
                leading: Icon(Icons.all_inclusive, color: AppTheme.mint),
                title: Text('مدى الحياة'),
                subtitle: Text('ما إله تاريخ انتهاء'),
              )
            else ...[
              ListTile(
                leading: const Icon(Icons.event_outlined, color: AppTheme.blue),
                title: Text(entitlement.willRenew ? 'يتجدد تلقائياً' : 'ينتهي ولا يتجدد'),
                subtitle: Text(days != null && days >= 0 ? 'باقي $days يوم' : 'قريباً'),
              ),
            ],
            if (entitlement.isSandbox)
              const ListTile(
                leading: Icon(Icons.science_outlined, color: AppTheme.violet),
                title: Text('اشتراك تجريبي'),
                subtitle: Text('بيئة الاختبار — مش شراء حقيقي'),
              ),
          ]),
        ),

        // تنبيه لطيف لا حاجب: الاشتراك لسا شغّال، بس ما رح يتجدد.
        if (entitlement.isCancelledButActive) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.coral.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'ألغيت التجديد. اشتراكك بيضل شغّال لنهاية المدة، وبياناتك بتضل محفوظة بعدها.',
              textAlign: TextAlign.center,
            ),
          ),
        ],

        const SizedBox(height: 28),
        OutlinedButton.icon(
          onPressed: busy ? null : onManage,
          icon: const Icon(Icons.manage_accounts_outlined),
          label: const Text('إدارة الاشتراك'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
      ],
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: AppTheme.blue),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 3),
              Text(body, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ]),
          ),
        ]),
      );
}

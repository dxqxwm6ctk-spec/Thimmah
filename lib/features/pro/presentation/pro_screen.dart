import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../../../core/entitlement/entitlement_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/entitlement/entitlement_state.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../core/entitlement/revenuecat_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../receipts/presentation/receipt_controller.dart';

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
  AppLocalizations get l10n => AppLocalizations.of(context);

  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final entitlement = ref.watch(entitlementProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.proTitle)),
      body: SafeArea(
        child: entitlement.isLoading
            ? const Center(child: CircularProgressIndicator())
            : entitlement.isPro
                ? _ActiveSubscription(entitlement: entitlement, busy: _busy, onManage: _openCustomerCenter, onRestore: _restore)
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
      _show(l10n.subsUnavailable);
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
          if (mounted) _show(l10n.subActivated);
        case PaywallResult.error:
          _show(l10n.purchaseFailed);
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
      _show(restored ? l10n.subRestored : l10n.noPriorSub);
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
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      children: [
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppTheme.heroSurfaceOn(brightness),
            borderRadius: BorderRadius.circular(AppTheme.radiusHero),
            boxShadow: AppTheme.cardShadowOn(brightness),
          ),
          child: Column(children: [
            Icon(Icons.workspace_premium_outlined, size: 56, color: AppTheme.brassOn(brightness)),
            const SizedBox(height: 16),
            Text(l10n.proTitle,
                textAlign: TextAlign.center,
                style: AppTheme.titleStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness))),
            const SizedBox(height: 8),
            Text(l10n.proTagline,
                textAlign: TextAlign.center,
                style: AppTheme.bodyStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
          ]),
        ),
        const SizedBox(height: 28),

        // ملاحظة: الأسعار والخطط بتنعرض داخل الـPaywall تبع RevenueCat،
        // فما منكررها هون حتى ما تتعارض مع اللوحة لو تغيّرت.
        //
        // القائمة بتيجي من `PremiumFeature` وبتستثني غير المبني تلقائياً:
        // ما منقدر نعلن عن ميزة ما انبنت حتى لو انضافت للتعداد.
        for (final feature in advertisablePremiumFeatures)
          _Benefit(icon: feature.icon, title: feature.title, body: feature.description),

        const SizedBox(height: 12),
        FilledButton(
          onPressed: busy ? null : onSubscribe,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            backgroundColor: AppTheme.brassOn(brightness),
            foregroundColor: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusButton)),
          ),
          child: busy
              ? SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: brightness == Brightness.dark ? AppTheme.ink : Colors.white))
              : Text(l10n.subscribeNow, style: AppTheme.bodyStyle.copyWith(fontSize: 17, fontWeight: FontWeight.w600, color: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface)),
        ),
        const SizedBox(height: 8),
        TextButton(onPressed: busy ? null : onRestore, child: Text(l10n.restorePurchases)),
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
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppTheme.brassOn(brightness)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(body, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
          ]),
        ),
      ]),
    );
  }
}

class _ActiveSubscription extends ConsumerWidget {
  const _ActiveSubscription({required this.entitlement, required this.busy, required this.onManage, required this.onRestore});
  final EntitlementState entitlement;
  final bool busy;
  final VoidCallback onManage;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      children: [
        _PlanSummaryCard(entitlement: entitlement),
        const SizedBox(height: 16),
        _UsageStatsCard(ref: ref),
        const SizedBox(height: 16),
        _SettingsListCard(onRestore: onRestore),

        // تنبيه لطيف لا حاجب: الاشتراك لسا شغّال، بس ما رح يتجدد.
        if (entitlement.isCancelledButActive) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.brassOn(brightness).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(color: AppTheme.brassOn(brightness).withValues(alpha: 0.3)),
            ),
            child: Text(
              l10n.renewalCancelled,
              textAlign: TextAlign.center,
              style: AppTheme.labelStyle.copyWith(color: AppTheme.brassOn(brightness)),
            ),
          ),
        ],

        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: busy ? null : onManage,
          icon: const Icon(Icons.manage_accounts_outlined),
          label: Text(l10n.manageSubscription),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            side: BorderSide(color: AppTheme.cardBorderOn(brightness)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusButton)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.manageSubHint,
          textAlign: TextAlign.center,
          style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
        ),
      ],
    );
  }
}

/// بطاقة ملخّص الخطة — سطح الحبر (hero) نفس اتفاقية بقية الشاشات.
class _PlanSummaryCard extends StatelessWidget {
  const _PlanSummaryCard({required this.entitlement});
  final EntitlementState entitlement;

  /// اسم الخطة من `productId` — ما بنفبرك اسماً ما نقدر نستنتجه.
  String _planName(AppLocalizations l10n) {
    final id = entitlement.productId?.toLowerCase() ?? '';
    if (entitlement.isLifetime || id.contains('lifetime')) return l10n.planLifetime;
    if (id.contains('year')) return l10n.planYearly;
    if (id.contains('month')) return l10n.planMonthly;
    return l10n.planPro;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final statusActive = !entitlement.isCancelledButActive;
    final statusLabel = entitlement.isSandbox ? l10n.statusTrial : (statusActive ? l10n.statusActive : l10n.statusCancelled);
    final statusColor = statusActive && !entitlement.isSandbox
        ? AppTheme.positiveOn(brightness)
        : AppTheme.brassOn(brightness);
    final statusBg = statusActive && !entitlement.isSandbox
        ? AppTheme.positiveBgOn(brightness)
        : AppTheme.brassOn(brightness).withValues(alpha: 0.14);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.heroSurfaceOn(brightness),
        borderRadius: BorderRadius.circular(AppTheme.radiusHero),
        boxShadow: AppTheme.cardShadowOn(brightness),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(l10n.proBrand, style: AppTheme.eyebrowStyle.copyWith(color: AppTheme.brassOn(brightness))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
            child: Text(statusLabel, style: AppTheme.labelStyle.copyWith(color: statusColor, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 10),
        Text(_planName(l10n), style: AppTheme.titleStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness))),
        if (!entitlement.isLifetime && entitlement.expiresAt != null) ...[
          const SizedBox(height: 18),
          Divider(color: AppTheme.heroMutedOn(brightness).withValues(alpha: 0.3), height: 1),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(l10n.renewsOn, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            Text(formatDate(entitlement.expiresAt!), style: AppTheme.bodyStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontWeight: FontWeight.w600)),
          ]),
        ],
      ]),
    );
  }
}

/// بطاقة إحصاءات الاستخدام — أرقام حقيقية محسوبة من بيانات التطبيق فقط.
class _UsageStatsCard extends StatelessWidget {
  const _UsageStatsCard({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final receipts = ref.watch(receiptControllerProvider).valueOrNull ?? const [];
    final now = DateTime.now();
    final thisMonthCount = receipts.where((item) => item.capturedAt.year == now.year && item.capturedAt.month == now.month).length;
    final totalCount = receipts.length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardBgOn(brightness),
        borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge),
        border: Border.all(color: AppTheme.cardBorderOn(brightness)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.yourUsage, style: AppTheme.sectionStyle),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: _StatItem(value: '$thisMonthCount', label: l10n.invoicesThisMonth)),
          Container(width: 1, height: 36, color: AppTheme.cardBorderOn(brightness)),
          Expanded(child: _StatItem(value: '$totalCount', label: l10n.totalArchivedInvoices)),
        ]),
      ]),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Column(children: [
        Text(value, style: AppTheme.figureStyle.copyWith(fontSize: 26)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
      ]);
  }
}

/// بطاقة قائمة بأسلوب الإعدادات — صفوف بأيقونة وسهم رجوع (RTL).
class _SettingsListCard extends StatelessWidget {
  const _SettingsListCard({required this.onRestore});
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBgOn(brightness),
        borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge),
        border: Border.all(color: AppTheme.cardBorderOn(brightness)),
      ),
      child: Column(children: [
        _row(context, icon: Icons.receipt_long_outlined, label: l10n.invoiceHistory, onTap: () => context.push('/receipts/archive')),
        Divider(height: 1, color: AppTheme.cardBorderOn(brightness)),
        _row(context, icon: Icons.restore_outlined, label: l10n.restorePurchases, onTap: onRestore),
      ]),
    );
  }

  Widget _row(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    final brightness = Theme.of(context).brightness;
    return ListTile(
      leading: Icon(icon, color: AppTheme.brassOn(brightness)),
      title: Text(label, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: onTap,
    );
  }
}

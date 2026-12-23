import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/entitlement/entitlement_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/entitlement/entitlement_state.dart';
import '../../../core/app_info.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../core/entitlement/pro_plans.dart';
import '../../../core/entitlement/store_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../../receipts/presentation/receipt_controller.dart';

/// شاشة الاشتراك.
///
/// الخطط والأسعار والتجربة المجانية بتيجي من المتجر عبر [proPlansProvider]،
/// بعملة المستخدم — ما في سعر مكتوب بالكود.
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
                ? _ActiveSubscription(entitlement: entitlement, busy: _busy, onManage: _manage, onRestore: _restore)
                : _Upsell(busy: _busy, onSubscribe: _purchase, onRestore: _restore),
      ),
    );
  }

  Future<void> _purchase(ProPlan plan) async {
    setState(() => _busy = true);
    try {
      final isPro = await ref.read(entitlementProvider.notifier).purchase(plan);
      if (mounted) _show(isPro ? l10n.subActivated : l10n.purchaseFailed);
    } on PurchaseFailure catch (error) {
      if (mounted && !error.cancelled) _show(_failureText(error.kind));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// شاشة الاشتراكات تبع المتجر: إلغاء، تغيير الخطة، واسترداد.
  Future<void> _manage() async {
    setState(() => _busy = true);
    try {
      await ref.read(entitlementProvider.notifier).manage();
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
      if (mounted && !error.cancelled) _show(_failureText(error.kind));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _failureText(PurchaseFailureKind kind) => switch (kind) {
    PurchaseFailureKind.pending => l10n.purchasePending,
    PurchaseFailureKind.unavailable => l10n.subsUnavailable,
    PurchaseFailureKind.cancelled || PurchaseFailureKind.failed => l10n.purchaseFailed,
  };

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Upsell extends ConsumerStatefulWidget {
  const _Upsell({required this.busy, required this.onSubscribe, required this.onRestore});
  final bool busy;
  final ValueChanged<ProPlan> onSubscribe;
  final VoidCallback onRestore;

  @override
  ConsumerState<_Upsell> createState() => _UpsellState();
}

class _UpsellState extends ConsumerState<_Upsell> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final plans = ref.watch(proPlansProvider);
    final muted = AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
          child: Column(children: [
            Icon(Icons.workspace_premium_outlined, size: 48, color: AppTheme.brassOn(brightness)),
            const SizedBox(height: 12),
            Text(l10n.proTitle, textAlign: TextAlign.center, style: AppTheme.titleStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness))),
            const SizedBox(height: 8),
            Text(l10n.proTagline, textAlign: TextAlign.center, style: AppTheme.bodyStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
          ]),
        ),
        const SizedBox(height: 20),
        plans.when(
          loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
          error: (_, _) => _unavailable(l10n, muted),
          data: (items) => items.isEmpty ? _unavailable(l10n, muted) : _plans(items, l10n, brightness, muted),
        ),
        TextButton(onPressed: widget.busy ? null : widget.onRestore, child: Text(l10n.restorePurchases)),
        const SizedBox(height: 16),
        Text(l10n.proWhatYouGet, style: AppTheme.sectionStyle),
        const SizedBox(height: 14),
        // القائمة من `PremiumFeature`، وبتستثني غير المبني وغير الشغّال.
        for (final feature in advertisablePremiumFeatures)
          _Benefit(icon: feature.icon, title: premiumFeatureTitle(l10n, feature), body: premiumFeatureDescription(l10n, feature)),
        const SizedBox(height: 4),
        Text(l10n.proFreeStaysFree, style: muted.copyWith(height: 1.5)),
      ],
    );
  }

  Widget _unavailable(AppLocalizations l10n, TextStyle muted) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Column(children: [
      Text(l10n.subsUnavailable, textAlign: TextAlign.center, style: muted),
      TextButton(onPressed: () => ref.invalidate(proPlansProvider), child: Text(l10n.scRetry)),
    ]),
  );

  Widget _plans(List<ProPlan> items, AppLocalizations l10n, Brightness brightness, TextStyle muted) {
    final selected = items.where((plan) => plan.id == _selectedId).firstOrNull ?? items.first;
    final savings = yearlySavingsPercent(items);
    final onBrass = brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface;
    final period = selected.isYearly ? l10n.proPerYear : l10n.proPerMonth;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final plan in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _PlanTile(plan: plan, savings: plan.isYearly ? savings : null, selected: plan.id == selected.id, onTap: widget.busy ? null : () => setState(() => _selectedId = plan.id)),
        ),
      const SizedBox(height: 6),
      FilledButton(
        onPressed: widget.busy ? null : () => widget.onSubscribe(selected),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54), backgroundColor: AppTheme.brassOn(brightness), foregroundColor: onBrass, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusButton))),
        child: widget.busy
            ? SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: onBrass))
            : Text(selected.trialDays != null ? l10n.proStartTrial(selected.trialDays!) : l10n.subscribeNow, style: AppTheme.bodyStyle.copyWith(fontSize: 17, fontWeight: FontWeight.w600, color: onBrass)),
      ),
      const SizedBox(height: 10),
      // المتجرين بيشترطوا السعر والمدة والتجديد التلقائي قبل الشراء، واضحين.
      Text(
        selected.trialDays != null ? l10n.proTermsTrial(selected.trialDays!, selected.priceString, period) : l10n.proTerms(selected.priceString, period),
        textAlign: TextAlign.center,
        style: muted.copyWith(fontSize: 12, height: 1.5),
      ),
      Wrap(alignment: WrapAlignment.center, children: [
        TextButton(onPressed: () => launchUrl(Uri.parse(supportTermsUrl), mode: LaunchMode.externalApplication), child: Text(l10n.proTermsLink)),
        TextButton(onPressed: () => launchUrl(Uri.parse(supportPrivacyUrl), mode: LaunchMode.externalApplication), child: Text(l10n.proPrivacyLink)),
      ]),
    ]);
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.plan, required this.savings, required this.selected, required this.onTap});
  final ProPlan plan;
  final int? savings;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final brass = AppTheme.brassOn(brightness);
    final muted = AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness));
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppTheme.proBgOn(brightness) : AppTheme.cardBgOn(brightness),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: selected ? brass : AppTheme.cardBorderOn(brightness), width: selected ? 1.6 : 1)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? brass : AppTheme.textMutedOn(brightness)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(plan.isYearly ? l10n.planYearly : l10n.planMonthly, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
                    if (savings != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: AppTheme.positiveBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
                        child: Text(l10n.proSave(savings!), style: AppTheme.labelStyle.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.positiveOn(brightness))),
                      ),
                  ]),
                  if (plan.trialDays != null) Text(l10n.proTrialFree(plan.trialDays!), style: muted),
                ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(plan.priceString, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
                Text(plan.isYearly && plan.pricePerMonthString != null ? l10n.proMonthlyEquivalent(plan.pricePerMonthString!) : (plan.isYearly ? l10n.proPerYear : l10n.proPerMonth), style: muted),
              ]),
            ]),
          ),
        ),
      ),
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
    if (id.contains('year') || id.contains('annual')) return l10n.planYearly;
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

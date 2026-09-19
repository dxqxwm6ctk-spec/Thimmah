import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../core/auth/auth_controller.dart';
import '../../people/domain/person.dart';
import '../../people/presentation/people_controller.dart';
import '../../finance/presentation/finance_controller.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/domain/financial_summary.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final hideAmounts = ref.watch(settingsControllerProvider).hideAmounts;
    final finance = ref.watch(financeControllerProvider).valueOrNull;
    final peopleState = ref.watch(peopleControllerProvider);
    final greeting = _greetingText(auth.user?.displayName, l10n);
    return peopleState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ErrorView(message: userFacingError(error), onRetry: () => ref.read(peopleControllerProvider.notifier).load()),
      data: (people) {
        final summary = DebtSummary(people: people);
        final financial = FinancialSummary.from(finance: finance ?? const FinanceSnapshot(), debts: summary);
        final transactions = people.expand((person) => person.transactions.map((transaction) => (person: person, transaction: transaction))).toList()..sort((a, b) => b.transaction.date.compareTo(a.transaction.date));
        return AppPage(
          title: greeting,
          subtitle: l10n.homeSubtitle,
          actions: [IconButton(onPressed: () => ref.read(settingsControllerProvider.notifier).setHideAmounts(!hideAmounts), icon: Icon(hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined))],
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
            if (auth.status == AuthStatus.unauthenticated) ...[
              _GuestReminderBanner(l10n: l10n),
              const SizedBox(height: 16),
            ],
            _balanceCard(financial, hideAmounts, l10n),
            const SizedBox(height: 16),
            _positionBreakdownCard(financial, hideAmounts, l10n),
            const SizedBox(height: 16),
            if (finance != null) ...[_cashFlowCard(finance), const SizedBox(height: 16)],
            Text(l10n.recentTransactions, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            if (transactions.isEmpty) const _EmptyView(),
            ...transactions.take(6).map((item) => ListTile(
              onTap: () => context.push('/people/${item.person.id}'),
              contentPadding: const EdgeInsets.symmetric(vertical: 2),
              leading: CircleAvatar(backgroundColor: item.person.color, child: Text(item.person.initials, style: const TextStyle(color: AppTheme.navy, fontWeight: FontWeight.bold))),
              title: Text(item.person.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${item.transaction.note} • ${formatDate(item.transaction.date)}'),
              trailing: Text(formatMoney(item.transaction.signedAmount, signed: true, hide: hideAmounts), style: TextStyle(color: item.transaction.isPositive ? AppTheme.mint : AppTheme.coral, fontWeight: FontWeight.w700)),
            )),
          ]),
        );
      },
    );
  }

  String _greetingText(String? displayName, AppLocalizations l10n) {
    final rawName = (displayName ?? '').trim();
    if (rawName.isEmpty) return l10n.greeting;
    final firstName = rawName.split(RegExp(r'\s+')).firstWhere((part) => part.isNotEmpty, orElse: () => rawName);
    return 'مرحباً $firstName 👋';
  }

  Widget _balanceCard(FinancialSummary financial, bool hideAmounts, AppLocalizations l10n) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: AppTheme.navy, borderRadius: BorderRadius.circular(26), boxShadow: const [BoxShadow(color: Color(0x24172C65), blurRadius: 20, offset: Offset(0, 10))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.netPosition, style: const TextStyle(color: Color(0xFFBFC9ED))),
      const SizedBox(height: 8),
      Text(formatMoney(financial.netPosition, signed: true, hide: hideAmounts), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(l10n.netPositionHint, style: const TextStyle(color: Color(0xFFDCE3FF), fontSize: 12)),
    ]),
  );

  /// يفصّل مكوّنات صافي المركز حتى لا يظهر رقم واحد بلا تفسير: كم نقد
  /// فعلي بالحسابات، كم مستحق للمستخدم، وكم عليه.
  Widget _positionBreakdownCard(FinancialSummary financial, bool hideAmounts, AppLocalizations l10n) => Row(children: [
    Expanded(child: _summaryCard(l10n.cashBalance, financial.cashBalance, AppTheme.blue, hideAmounts, Icons.account_balance_wallet_outlined)),
    const SizedBox(width: 12),
    Expanded(child: _summaryCard(l10n.receivables, financial.receivables, AppTheme.mint, hideAmounts, Icons.arrow_downward_rounded)),
    const SizedBox(width: 12),
    Expanded(child: _summaryCard(l10n.liabilities, financial.liabilities, AppTheme.coral, hideAmounts, Icons.arrow_upward_rounded)),
  ]);

  Widget _summaryCard(String title, double value, Color color, bool hideAmounts, IconData icon) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color), const SizedBox(height: 12), Text(title, style: const TextStyle(fontSize: 12)), const SizedBox(height: 6), Text(formatMoney(value, hide: hideAmounts), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color))])));
  Widget _cashFlowCard(FinanceSnapshot finance) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('هذا الشهر', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)), const SizedBox(height: 14), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_flow('الدخل', finance.currentMonthIncome, AppTheme.mint), _flow('المصروفات', finance.currentMonthExpenses, AppTheme.coral), _flow('الصافي', finance.netCashFlow, finance.netCashFlow >= 0 ? AppTheme.mint : AppTheme.coral)])])));
  Widget _flow(String label, double value, Color color) => Column(children: [Text(formatMoney(value), style: TextStyle(fontWeight: FontWeight.bold, color: color)), Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey))]);
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) { final l10n = AppLocalizations.of(context); return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.error_outline, size: 42), const SizedBox(height: 12), Text(l10n.loadingError), Text(message, textAlign: TextAlign.center), const SizedBox(height: 16), FilledButton(onPressed: onRetry, child: Text(l10n.retry))]))); }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();
  @override
  Widget build(BuildContext context) { final l10n = AppLocalizations.of(context); return Padding(padding: const EdgeInsets.all(24), child: Column(children: [const Icon(Icons.receipt_long_outlined, size: 42, color: Colors.grey), const SizedBox(height: 8), Text(l10n.emptyDebts), Text(l10n.emptyDebtsHint)])); }
}

/// تذكير للضيف (بلا حساب) إنه بياناته محلية فقط على هالجهاز.
///
/// **يظهر ويختفي لحاله** — مو عنصر ثابت بالشاشة: بيبان لمدة قصيرة
/// (`_visibleDuration`) كل ما المستخدم يفتح الشاشة الرئيسية وهو ضيف،
/// وبعدين يختفي بتلاشي (fade) بلا تدخّل. القرار المقصود: بيانات مالية
/// عرضة للضياع لو ضاع الجهاز، فالتذكير المتكرر بكل فتحة أهم من راحة
/// إخفائه نهائياً — بس بلا ما يبقى ثابت يزاحم محتوى الشاشة طول الوقت.
class _GuestReminderBanner extends StatefulWidget {
  const _GuestReminderBanner({required this.l10n});
  final AppLocalizations l10n;

  @override
  State<_GuestReminderBanner> createState() => _GuestReminderBannerState();
}

class _GuestReminderBannerState extends State<_GuestReminderBanner> {
  static const _visibleDuration = Duration(seconds: 5);
  static const _fadeDuration = Duration(milliseconds: 500);
  bool _visible = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _hideTimer = Timer(_visibleDuration, () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: _fadeDuration,
    // بعد ما يختفي، ما منحجز مساحته — SizedBox.shrink بدل إبقاء الكارت
    // فاضي يشغل مكانه بالقائمة.
    child: _visible ? _bannerCard(context) : const SizedBox.shrink(),
  );

  Widget _bannerCard(BuildContext context) {
    final l10n = widget.l10n;
    return Card(
      key: const ValueKey('guest-reminder-visible'),
      color: AppTheme.blue.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppTheme.blue.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          const Icon(Icons.cloud_off_outlined, color: AppTheme.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.guestReminderTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(l10n.guestReminderBody, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton(
                  // go() لا push(): شاشة الدخول حالة تطبيق كاملة لا خطوة
                  // فرعية — push() كان بيحطها فوق /home بمكدّس التنقّل،
                  // وredirect بعد نجاح المصادقة ما كان يرجّع يطلع منها
                  // (المستخدم يضل عالق بشاشة الدخول رغم نجاح تسجيل الدخول
                  // فعلياً). شوف app_router.dart للتفصيل الكامل.
                  onPressed: () => context.go('/auth'),
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.blue, minimumSize: const Size(0, 36)),
                  child: Text(l10n.guestReminderAction),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

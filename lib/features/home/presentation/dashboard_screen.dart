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
import '../../shared_debt/presentation/shared_debt_notification_controller.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final auth = ref.watch(authControllerProvider);
    final hideAmounts = ref.watch(settingsControllerProvider).hideAmounts;
    final finance = ref.watch(financeControllerProvider).valueOrNull;
    final peopleState = ref.watch(peopleControllerProvider);
    return peopleState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ErrorView(message: userFacingError(error), onRetry: () => ref.read(peopleControllerProvider.notifier).load()),
      data: (people) {
        final summary = DebtSummary(people: people);
        final financial = FinancialSummary.from(finance: finance ?? const FinanceSnapshot(), debts: summary);
        final transactions = people.expand((person) => person.transactions.map((transaction) => (person: person, transaction: transaction))).toList()..sort((a, b) => b.transaction.date.compareTo(a.transaction.date));
        // أول تشغيل حقيقي: بلا أشخاص وبلا أي عملية مالية بعد. نعرض
        // قائمة "ابدأ من هنا" بدل قائمة عمليات فاضية بلا تفسير.
        final isFirstRun = people.isEmpty && (finance?.accounts.isEmpty ?? true);
        final greeting = isFirstRun ? l10n.appTitle : _greetingText(auth.user?.displayName, l10n);
        return AppPage(
          title: isFirstRun ? l10n.welcomeFirstRun : greeting,
          subtitle: l10n.homeSubtitle,
          actions: [
            _privacyToggle(hideAmounts, brightness),
            _notificationsButton(context, brightness),
            IconButton(onPressed: () => context.push('/insights'), icon: const Icon(Icons.insights_outlined), tooltip: l10n.statistics),
          ],
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
            if (auth.status == AuthStatus.unauthenticated) ...[
              _GuestReminderBanner(l10n: l10n),
              const SizedBox(height: 16),
            ],
            _balanceCard(financial, hideAmounts, l10n, brightness, isFirstRun: isFirstRun),
            const SizedBox(height: 16),
            if (isFirstRun) ...[
              _firstRunChecklist(context, brightness),
            ] else ...[
              _positionBreakdownCard(financial, hideAmounts, l10n, brightness),
              const SizedBox(height: 16),
              if (finance != null) ...[_cashFlowCard(finance, brightness, l10n), const SizedBox(height: 16)],
              Text(l10n.recentTransactions, style: AppTheme.sectionStyle),
              const SizedBox(height: 12),
              if (transactions.isEmpty) const _EmptyView(),
              ...transactions.take(6).map((item) => ListTile(
                onTap: () => context.push('/people/${item.person.id}'),
                contentPadding: const EdgeInsets.symmetric(vertical: 2),
                leading: CircleAvatar(backgroundColor: item.person.color, child: Text(item.person.initials, style: TextStyle(color: AppTheme.textPrimaryOn(brightness), fontWeight: FontWeight.bold))),
                title: Text(item.person.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${item.transaction.note} • ${formatDate(item.transaction.date)}'),
                trailing: Text(formatMoney(item.transaction.signedAmount, signed: true, hide: hideAmounts), style: TextStyle(color: item.transaction.isPositive ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness), fontWeight: FontWeight.w700)),
              )),
            ],
          ]),
        );
      },
    );
  }

  /// أيقونة العين بترجع رقاقة مليانة (حبر غامق + أيقونة فاتحة) لمّا وضع
  /// الخصوصية شغّال — الإشارة الوحيدة الدائمة الظهور إنه الوضع مفعّل.
  Widget _privacyToggle(bool hideAmounts, Brightness brightness) => Container(
    width: 38,
    height: 38,
    decoration: hideAmounts
        ? BoxDecoration(color: AppTheme.textPrimaryOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusInput), border: Border.all(color: AppTheme.textPrimaryOn(brightness)))
        : null,
    child: IconButton(
      padding: EdgeInsets.zero,
      onPressed: () => ref.read(settingsControllerProvider.notifier).setHideAmounts(!hideAmounts),
      icon: Icon(hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: hideAmounts ? AppTheme.screenBgOn(brightness) : null),
    ),
  );

  /// جرس الإشعارات — شارة بعدد الإشعارات الأحدث من آخر فتح للشاشة
  /// (دعوات دَين مشترك واردة أو ردود على دعوات صادرة). بلا شارة
  /// أصلاً لو ما في مستخدم مسجّل دخوله أو الميزة غير متاحة —
  /// `sharedDebtUnreadCountProvider` يرجّع 0 تلقائياً بهالحالة.
  Widget _notificationsButton(BuildContext context, Brightness brightness) {
    final unreadCount = ref.watch(sharedDebtUnreadCountProvider);
    return Stack(clipBehavior: Clip.none, children: [
      IconButton(onPressed: () => context.push('/notifications'), icon: const Icon(Icons.notifications_outlined), tooltip: AppLocalizations.of(context).notificationsTooltip),
      if (unreadCount > 0)
        PositionedDirectional(
          top: 6,
          end: 6,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(color: AppTheme.negativeOn(brightness), borderRadius: BorderRadius.circular(999)),
            child: Text(
              unreadCount > 9 ? '9+' : '$unreadCount',
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ),
    ]);
  }

  /// خطوتان لبدء الاستخدام — تحل محل قائمة العمليات الفاضية بأول تشغيل.
  Widget _firstRunChecklist(BuildContext context, Brightness brightness) {
    final l10n = AppLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.startHere, style: AppTheme.sectionStyle),
      const SizedBox(height: 2),
      Text(l10n.startHereHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
      const SizedBox(height: 14),
      _checklistCard(
        icon: Icons.person_add_alt_1_rounded,
        iconBg: AppTheme.proBgOn(brightness),
        iconColor: AppTheme.brassOn(brightness),
        title: l10n.addFirstPerson,
        subtitle: l10n.addFirstPersonHint,
        onTap: () => context.push('/people/new'),
        brightness: brightness,
      ),
      const SizedBox(height: 10),
      _checklistCard(
        // `Icons.savings` بترسم حصّالة على شكل خنزير — غير مناسبة
        // ثقافياً لجمهور عربي/مسلم. أيقونة المحفظة بتوصّل نفس المعنى
        // (حساب/مدّخرات) بلا أي إيحاء.
        icon: Icons.account_balance_wallet_outlined,
        iconBg: AppTheme.neutralBgOn(brightness),
        iconColor: AppTheme.neutralOn(brightness),
        title: l10n.addAccount,
        subtitle: l10n.addAccountHint,
        onTap: () => context.push('/money'),
        brightness: brightness,
      ),
    ]);
  }

  Widget _checklistCard({required IconData icon, required Color iconBg, required Color iconColor, required String title, required String subtitle, required VoidCallback onTap, required Brightness brightness}) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(AppTheme.radiusInput)), child: Icon(icon, color: iconColor, size: 22)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
            ]),
          ),
          const Icon(Icons.chevron_left_rounded, color: AppTheme.iconInactive),
        ]),
      ),
    ),
  );

  String _greetingText(String? displayName, AppLocalizations l10n) {
    final rawName = (displayName ?? '').trim();
    if (rawName.isEmpty) return l10n.greeting;
    final firstName = rawName.split(RegExp(r'\s+')).firstWhere((part) => part.isNotEmpty, orElse: () => rawName);
    return l10n.greetingNamed(firstName);
  }

  /// وضع الخصوصية إشارة مستقلة عن الوضع الداكن الفعلي: لمّا يكون مفعّلاً
  /// نفرض سطح الحبر الغامق دايماً (حتى بالوضع الفاتح) بدل الانعكاس
  /// المرتبط بالسطوع — لأنه وضع الخصوصية نفسه *هو* سطح الحبر.
  Widget _balanceCard(FinancialSummary financial, bool hideAmounts, AppLocalizations l10n, Brightness brightness, {bool isFirstRun = false}) {
    final heroBg = hideAmounts ? AppTheme.ink : AppTheme.heroSurfaceOn(brightness);
    final heroOn = hideAmounts ? AppTheme.whiteSurface : AppTheme.heroOnSurfaceOn(brightness);
    final heroMuted = hideAmounts ? AppTheme.darkCardMutedLight : AppTheme.heroMutedOn(brightness);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: heroBg, borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l10n.netPosition, style: AppTheme.labelStyle.copyWith(color: heroMuted)),
        const SizedBox(height: 8),
        Text(
          formatMoney(financial.netPosition, signed: true, hide: hideAmounts),
          style: AppTheme.figureStyle.copyWith(
            color: hideAmounts ? AppTheme.mutedFigure : (isFirstRun ? AppTheme.mutedFigure : heroOn),
            fontSize: 32,
            letterSpacing: hideAmounts ? 0.06 * 32 : null,
          ),
        ),
        const SizedBox(height: 6),
        if (hideAmounts)
          Row(children: [
            Icon(Icons.visibility_off_outlined, size: 17, color: AppTheme.brassOn(brightness)),
            const SizedBox(width: 6),
            Expanded(child: Text(l10n.amountsHiddenHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.darkCardMutedLight, fontSize: 13))),
          ])
        else
          Text(
            isFirstRun ? l10n.netPositionFirstRunHint : l10n.netPositionHint,
            style: AppTheme.labelStyle.copyWith(color: heroMuted, fontSize: 12),
          ),
      ]),
    );
  }

  /// يفصّل مكوّنات صافي المركز حتى لا يظهر رقم واحد بلا تفسير: كم نقد
  /// فعلي بالحسابات، كم مستحق للمستخدم، وكم عليه.
  Widget _positionBreakdownCard(FinancialSummary financial, bool hideAmounts, AppLocalizations l10n, Brightness brightness) => Row(children: [
    Expanded(child: _summaryCard(l10n.cashBalance, financial.cashBalance, AppTheme.neutralOn(brightness), AppTheme.neutralBgOn(brightness), hideAmounts, Icons.account_balance_wallet_outlined, brightness)),
    const SizedBox(width: 12),
    Expanded(child: _summaryCard(l10n.receivables, financial.receivables, AppTheme.positiveOn(brightness), AppTheme.positiveBgOn(brightness), hideAmounts, Icons.arrow_downward_rounded, brightness)),
    const SizedBox(width: 12),
    Expanded(child: _summaryCard(l10n.liabilities, financial.liabilities, AppTheme.negativeOn(brightness), AppTheme.negativeBgOn(brightness), hideAmounts, Icons.arrow_upward_rounded, brightness)),
  ]);

  Widget _summaryCard(String title, double value, Color color, Color tintBg, bool hideAmounts, IconData icon, Brightness brightness) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: tintBg, borderRadius: BorderRadius.circular(AppTheme.radiusInput)), child: Icon(icon, color: color, size: 18)),
    const SizedBox(height: 12),
    Text(title, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
    const SizedBox(height: 6),
    Text(formatMoney(value, hide: hideAmounts), style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w700, color: color)),
  ])));
  Widget _cashFlowCard(FinanceSnapshot finance, Brightness brightness, AppLocalizations l10n) => Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l10n.thisMonth, style: AppTheme.sectionStyle), const SizedBox(height: 14), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [_flow(l10n.income, finance.currentMonthIncome, AppTheme.positiveOn(brightness), brightness), _flow(l10n.expenses, finance.currentMonthExpenses, AppTheme.negativeOn(brightness), brightness), _flow(l10n.netFlow, finance.netCashFlow, finance.netCashFlow >= 0 ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness), brightness)])])));
  Widget _flow(String label, double value, Color color, Brightness brightness) => Column(children: [Text(formatMoney(value), style: TextStyle(fontWeight: FontWeight.bold, color: color)), const SizedBox(height: 2), Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness)))]);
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
  Widget build(BuildContext context) { final l10n = AppLocalizations.of(context); final brightness = Theme.of(context).brightness; return Padding(padding: const EdgeInsets.all(24), child: Column(children: [Icon(Icons.receipt_long_outlined, size: 42, color: AppTheme.iconInactive), const SizedBox(height: 8), Text(l10n.emptyDebts, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)), Text(l10n.emptyDebtsHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))])); }
}

/// تذكير للضيف (بلا حساب) إنه بياناته محلية فقط على هالجهاز.
///
/// **ثابت وما بيختفي لحاله** — صف واحد هادئ (مو بطاقة بحدود بارزة)
/// يضل ظاهر طول ما المستخدم ضيف. قرار مقصود مطابق للتصميم: بيانات
/// مالية عرضة للضياع لو ضاع الجهاز، فالتذكير الدائم أهم من راحة إخفائه
/// — بس بشكل هادئ ما يزاحم محتوى الشاشة.
class _GuestReminderBanner extends StatelessWidget {
  const _GuestReminderBanner({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusButton), border: Border.all(color: AppTheme.proBorderOn(brightness))),
    child: Row(children: [
      Icon(Icons.cloud_off_outlined, color: AppTheme.brassOn(brightness), size: 20),
      const SizedBox(width: 10),
      Expanded(
        child: Text(l10n.guestReminderTitle, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness), fontWeight: FontWeight.w600)),
      ),
      TextButton(
        // go() لا push(): شاشة الدخول حالة تطبيق كاملة لا خطوة فرعية —
        // push() كان بيحطها فوق /home بمكدّس التنقّل، وredirect بعد نجاح
        // المصادقة ما كان يرجّع يطلع منها. شوف app_router.dart للتفصيل.
        onPressed: () => context.go('/auth'),
        style: TextButton.styleFrom(foregroundColor: AppTheme.brassOn(brightness), minimumSize: const Size(0, 32), padding: const EdgeInsets.symmetric(horizontal: 8)),
        child: Text(l10n.guestReminderAction, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
      ),
    ]),
  );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../core/auth/auth_controller.dart';
import '../../people/domain/person.dart';
import '../../people/presentation/people_controller.dart';
import '../../finance/presentation/finance_controller.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/domain/financial_summary.dart';
import '../../receipts/presentation/receipt_capture_screen.dart';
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
        final attentionItems = isFirstRun ? const <_AttentionItem>[] : _attentionItems(l10n, people, finance);
        return Scaffold(
          body: SafeArea(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 100), children: [
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(isFirstRun ? l10n.letsStart : formatDate(DateTime.now()), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness), fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(isFirstRun ? l10n.welcomeToApp : _greetingText(auth.user?.displayName, l10n), style: AppTheme.titleStyle.copyWith(fontSize: 24), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
                const SizedBox(width: 8),
                _privacyToggle(hideAmounts, brightness),
                const SizedBox(width: 8),
                _notificationsButton(context, brightness),
              ]),
              const SizedBox(height: 16),
              if (auth.status == AuthStatus.unauthenticated) ...[
                _GuestReminderBanner(l10n: l10n),
                const SizedBox(height: 16),
              ],
              _balanceCard(financial, hideAmounts, l10n, brightness, isFirstRun: isFirstRun),
              const SizedBox(height: 14),
              _quickActionsRow(context, l10n, brightness),
              const SizedBox(height: 18),
              if (isFirstRun) ...[
                _firstRunChecklist(context, brightness, finance?.accounts.isNotEmpty ?? false),
              ] else ...[
                if (attentionItems.isNotEmpty) ...[
                  Row(children: [
                    Expanded(child: Text(l10n.needsYourAttention, style: AppTheme.sectionStyle.copyWith(fontSize: 16))),
                    TextButton(onPressed: () => context.push('/people'), child: Text(l10n.allCountLabel(attentionItems.length))),
                  ]),
                  const SizedBox(height: 8),
                  SizedBox(height: 92, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: attentionItems.length, separatorBuilder: (_, _) => const SizedBox(width: 10), itemBuilder: (context, index) => _attentionCard(context, brightness, attentionItems[index]))),
                  const SizedBox(height: 20),
                ],
                Row(children: [
                  Expanded(child: Text(l10n.recentTransactions, style: AppTheme.sectionStyle.copyWith(fontSize: 16))),
                  TextButton(onPressed: () => context.push('/people'), child: Text(l10n.viewAllAction)),
                ]),
                const SizedBox(height: 8),
                if (transactions.isEmpty) const _EmptyView(),
                if (transactions.isNotEmpty)
                  Card(child: Column(children: [
                    for (final (index, item) in transactions.take(2).toList().indexed)
                      Container(
                        decoration: BoxDecoration(border: index == 0 && transactions.length > 1 ? Border(bottom: BorderSide(color: AppTheme.cardBorderOn(brightness))) : null),
                        child: ListTile(
                          onTap: () => context.push('/people/${item.person.id}'),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                          leading: Container(width: 38, height: 38, decoration: BoxDecoration(color: item.transaction.isPositive ? AppTheme.positiveBgOn(brightness) : AppTheme.negativeBgOn(brightness), borderRadius: BorderRadius.circular(12)), child: Icon(item.transaction.isPositive ? Icons.call_received_rounded : Icons.local_cafe_outlined, size: 19, color: item.transaction.isPositive ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness))),
                          title: Text(item.transaction.note.isEmpty ? item.person.name : item.transaction.note, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
                          subtitle: Text(formatDate(item.transaction.date), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness))),
                          trailing: Text(formatMoney(item.transaction.signedAmount, signed: true, hide: hideAmounts), style: TextStyle(color: item.transaction.isPositive ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness), fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
                        ),
                      ),
                  ])),
              ],
            ]),
          ),
        );
      },
    );
  }

  /// عناصر "يحتاج انتباهك" — أقرب دفعة متأخرة/مستحقة قريباً من كل
  /// شخص (خلال 7 أيام)، وأقرب فاتورة مستحقة قريباً. الأكثر إلحاحاً أولاً.
  List<_AttentionItem> _attentionItems(AppLocalizations l10n, List<Person> people, FinanceSnapshot? finance) {
    final now = DateTime.now();
    final items = <_AttentionItem>[];
    for (final person in people) {
      final dueDates = person.transactions.map((t) => t.dueDate).whereType<DateTime>().toList()..sort();
      final due = dueDates.firstOrNull;
      if (due == null) continue;
      final days = DateTime(due.year, due.month, due.day).difference(DateTime(now.year, now.month, now.day)).inDays;
      if (days > 7) continue;
      items.add(_AttentionItem(
        icon: days < 0 ? Icons.schedule_rounded : Icons.notifications_none_rounded,
        title: '${person.name} · ${formatMoney(person.remainingBalance)}',
        subtitle: days < 0 ? l10n.overdueByDays(-days) : (days == 0 ? l10n.dueTodayLabel : l10n.dueInDaysLabel(days)),
        overdue: days < 0,
        actionLabel: l10n.remindAction,
        onTap: () => {},
        personId: person.id,
      ));
    }
    if (finance != null) {
      for (final bill in finance.bills.where((b) => !b.paid)) {
        final days = DateTime(bill.dueDate.year, bill.dueDate.month, bill.dueDate.day).difference(DateTime(now.year, now.month, now.day)).inDays;
        if (days > 7) continue;
        items.add(_AttentionItem(
          icon: Icons.key_rounded,
          title: bill.name,
          subtitle: days < 0 ? l10n.overdueByDays(-days) : (days == 0 ? l10n.dueTodayLabel : l10n.dueInDaysLabel(days)),
          overdue: days < 0,
          actionLabel: l10n.viewAction,
          onTap: () => {},
          personId: null,
        ));
      }
    }
    items.sort((a, c) => (a.overdue ? -1 : 0).compareTo(c.overdue ? -1 : 0));
    return items;
  }

  Widget _attentionCard(BuildContext context, Brightness brightness, _AttentionItem item) => Container(
    width: 210,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), border: Border.all(color: AppTheme.cardBorderOn(brightness)), borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(color: item.overdue ? AppTheme.negativeBgOn(brightness) : AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(10)), child: Icon(item.icon, size: 18, color: item.overdue ? AppTheme.negativeOn(brightness) : AppTheme.brassOn(brightness))),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(item.title, style: AppTheme.bodyStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(item.subtitle, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: item.overdue ? AppTheme.negativeOn(brightness) : AppTheme.brassOn(brightness))),
          ]),
        ),
      ]),
      GestureDetector(
        onTap: () => item.personId == null ? null : context.push('/people/${item.personId}'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(99), border: Border.all(color: AppTheme.cardBorderOn(brightness))),
          child: Text(item.actionLabel, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimaryOn(brightness))),
        ),
      ),
    ]),
  );

  /// صف الإجراءات السريعة الأربعة — مصروف/دخل/ذمّة جديدة/تصوير، نفس
  /// الأربعة بكل حالات الشاشة (نشيطة أو أول تشغيل).
  Widget _quickActionsRow(BuildContext context, AppLocalizations l10n, Brightness brightness) => Row(children: [
    Expanded(child: _quickAction(brightness, icon: Icons.remove_rounded, color: AppTheme.negativeOn(brightness), label: l10n.expenseAction, onTap: () => context.push('/money'))),
    Expanded(child: _quickAction(brightness, icon: Icons.add_rounded, color: AppTheme.positiveOn(brightness), label: l10n.incomeAction, onTap: () => context.push('/money'))),
    Expanded(child: _quickAction(brightness, icon: Icons.handshake_outlined, color: AppTheme.brassOn(brightness), label: l10n.newDebtAction, onTap: () => context.push('/people/new'))),
    Expanded(child: _quickAction(brightness, icon: Icons.document_scanner_outlined, color: AppTheme.neutralOn(brightness), label: l10n.scanAction, onTap: () => _openReceiptCapture(context))),
  ]);

  Widget _quickAction(Brightness brightness, {required IconData icon, required Color color, required String label, required VoidCallback onTap}) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(children: [
        Container(width: 54, height: 54, decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), border: Border.all(color: AppTheme.cardBorderOn(brightness)), borderRadius: BorderRadius.circular(18)), child: Icon(icon, size: 22, color: color)),
        const SizedBox(height: 6),
        Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.textPrimaryOn(brightness))),
      ]),
    ),
  );

  /// نقطة دخول تصوير الفواتير من زر "تصوير" السريع — نفس فحص Pro
  /// المعتمد بشاشتَي المال والخطط، بلا تكرار الشرط بأكثر من مكان.
  Future<void> _openReceiptCapture(BuildContext context) async {
    if (!await requireFeature(context, ref, PremiumFeature.receiptCapture)) return;
    if (!context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReceiptCaptureScreen()));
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
  /// بطاقة "جهّز ذمّتك" — 3 خطوات بشريط تقدّم، بدل قائمة عمليات فاضية
  /// بأول تشغيل (17b). الخطوة 1 (حساب) تُشطب فعلياً لو أضاف المستخدم
  /// حساباً، والخطوة 2 (أول ذمّة) هي الحالية دائماً بهاي الحالة —
  /// الشاشة أصلاً ما تظهر إلا لو ما عنده أشخاص بعد.
  Widget _firstRunChecklist(BuildContext context, Brightness brightness, bool hasAccount) {
    final l10n = AppLocalizations.of(context);
    final completed = hasAccount ? 1 : 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 2),
      decoration: BoxDecoration(color: AppTheme.cardBgOn(brightness), border: Border.all(color: AppTheme.cardBorderOn(brightness)), borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(l10n.setUpYourThimmah, style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w700))),
          Text(l10n.stepOfThree(completed + 1), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontFeatures: const [FontFeature.tabularFigures()])),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(99), child: SizedBox(height: 5, child: LinearProgressIndicator(value: completed / 3, backgroundColor: AppTheme.cardBorderOn(brightness), color: AppTheme.positiveOn(brightness)))),
        const SizedBox(height: 4),
        _checklistStep(context, brightness, number: 1, title: l10n.addCurrentBalance, subtitle: l10n.addCurrentBalanceHint, done: hasAccount, onTap: hasAccount ? null : () => context.push('/money')),
        _checklistStep(context, brightness, number: 2, title: l10n.recordFirstDebtStep, subtitle: l10n.recordFirstDebtStepHint, done: false, current: true, onTap: () => context.push('/people/new')),
        _checklistStep(context, brightness, number: 3, title: l10n.addBillOrRentStep, subtitle: l10n.addBillOrRentStepHint, done: false, onTap: () => context.push('/plans'), last: true),
      ]),
    );
  }

  Widget _checklistStep(BuildContext context, Brightness brightness, {required int number, required String title, required String subtitle, required bool done, bool current = false, bool last = false, VoidCallback? onTap}) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: AppTheme.cardBorderOn(brightness)))),
      child: Row(children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: done ? AppTheme.positiveOn(brightness) : (current ? AppTheme.textPrimaryOn(brightness) : null), border: done || current ? null : Border.all(color: AppTheme.cardBorderOn(brightness), width: 1.5)),
          child: done ? Icon(Icons.check_rounded, size: 17, color: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface) : Text('$number', style: AppTheme.bodyStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: current ? (brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface) : AppTheme.textMutedOn(brightness))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: AppTheme.bodyStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: done ? AppTheme.textMutedOn(brightness) : null, decoration: done ? TextDecoration.lineThrough : null)),
            Text(subtitle, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness))),
          ]),
        ),
        if (current) Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: AppTheme.brassOn(brightness), borderRadius: BorderRadius.circular(99)), child: Text(AppLocalizations.of(context).startAction, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface))),
      ]),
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
  /// سطح الحبر الرئيسي — الرقم الكبير، وتحته شريط مقسَّم بثلاثة ألوان
  /// (نقد/لك عند الناس/عليك) مع الأرقام الثلاثة بشبكة تحته. أول تشغيل
  /// (بلا بيانات) يعرض شرحاً بدل الشريط والشبكة (17b).
  Widget _balanceCard(FinancialSummary financial, bool hideAmounts, AppLocalizations l10n, Brightness brightness, {bool isFirstRun = false}) {
    final heroBg = hideAmounts ? AppTheme.ink : AppTheme.heroSurfaceOn(brightness);
    final heroOn = hideAmounts ? AppTheme.whiteSurface : AppTheme.heroOnSurfaceOn(brightness);
    final heroMuted = hideAmounts ? AppTheme.darkCardMutedLight : AppTheme.heroMutedOn(brightness);
    final total = financial.cashBalance.abs() + financial.receivables.abs() + financial.liabilities.abs();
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
        else if (isFirstRun)
          Text(l10n.netPositionFirstRunHint, style: AppTheme.labelStyle.copyWith(color: heroMuted, fontSize: 12))
        else ...[
          const SizedBox(height: 6),
          if (total > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: SizedBox(height: 8, child: Row(children: [
                if (financial.cashBalance.abs() > 0) Expanded(flex: (financial.cashBalance.abs() * 1000 / total).round().clamp(1, 1000), child: Container(color: AppTheme.brassOn(brightness))),
                if (financial.receivables > 0) Expanded(flex: (financial.receivables * 1000 / total).round().clamp(1, 1000), child: Container(color: AppTheme.positiveOn(brightness))),
                if (financial.liabilities > 0) Expanded(flex: (financial.liabilities * 1000 / total).round().clamp(1, 1000), child: Container(color: AppTheme.negativeOn(brightness))),
              ])),
            ),
            const SizedBox(height: 14),
          ],
          Row(children: [
            Expanded(child: _heroStat(l10n.cashBalance, financial.cashBalance, AppTheme.brassOn(brightness), hideAmounts, heroMuted)),
            Expanded(child: _heroStat(l10n.owedToMeTotal, financial.receivables, AppTheme.positiveOn(brightness), hideAmounts, heroMuted)),
            Expanded(child: _heroStat(l10n.owedByMeTotal, financial.liabilities, AppTheme.negativeOn(brightness), hideAmounts, heroMuted)),
          ]),
        ],
      ]),
    );
  }

  Widget _heroStat(String label, double value, Color dotColor, bool hideAmounts, Color mutedColor) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: dotColor, borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 6),
      Expanded(child: Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11, color: mutedColor), maxLines: 1, overflow: TextOverflow.ellipsis)),
    ]),
    const SizedBox(height: 4),
    Text(formatMoney(value, hide: hideAmounts), style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.heroOnSurfaceOn(Brightness.dark), fontFeatures: const [FontFeature.tabularFigures()])),
  ]);
}

/// عنصر "يحتاج انتباهك" واحد — دَين شخص متأخر/مستحق قريباً، أو فاتورة
/// مستحقة قريباً. [personId] فاضي لو العنصر فاتورة لا شخصاً.
class _AttentionItem {
  const _AttentionItem({required this.icon, required this.title, required this.subtitle, required this.overdue, required this.actionLabel, required this.onTap, required this.personId});
  final IconData icon;
  final String title;
  final String subtitle;
  final bool overdue;
  final String actionLabel;
  final VoidCallback onTap;
  final String? personId;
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

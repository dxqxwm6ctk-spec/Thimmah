import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/user_facing_error.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/finance_models.dart';
import '../domain/recurring_transaction_engine.dart';
import 'finance_controller.dart';
import 'finance_visuals.dart';

/// التجديد الجاي فعلياً — `nextPayment` المخزّن ممكن يكون قديم لو ما انفتح
/// التطبيق من فترة، فمنحسب أول مناسبة من اليوم وطالع.
DateTime subscriptionNextRenewal(Subscription subscription, {DateTime? now}) =>
    nextOccurrenceOnOrAfter(subscription.nextPayment, subscription.recurrence, now ?? DateTime.now());

int subscriptionDaysUntil(Subscription subscription, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final renewal = subscriptionNextRenewal(subscription, now: today);
  return renewal.difference(DateTime(today.year, today.month, today.day)).inDays;
}

String recurrenceLabel(AppLocalizations l10n, Recurrence recurrence) => switch (recurrence) {
  Recurrence.daily => l10n.recurrenceDailyShort,
  Recurrence.weekly => l10n.recurrenceWeeklyShort,
  Recurrence.monthly => l10n.recurrenceMonthlyShort,
  Recurrence.yearly => l10n.recurrenceYearlyShort,
};

/// شاشة الاشتراكات: مجموع شهري/سنوي، وكل اشتراك بأيقونته وموعد تجديده.
class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  bool _yearly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final snapshot = ref.watch(financeControllerProvider).valueOrNull;
    final subscriptions = snapshot?.subscriptions ?? const <Subscription>[];
    final active = subscriptions.where((item) => item.active).toList()..sort((a, b) => subscriptionDaysUntil(a).compareTo(subscriptionDaysUntil(b)));
    final paused = subscriptions.where((item) => !item.active).toList();
    final total = active.fold<double>(0, (sum, item) => sum + (_yearly ? item.yearlyCost : item.monthlyCost));
    final thisWeek = active.where((item) => subscriptionDaysUntil(item) <= 7).fold<double>(0, (sum, item) => sum + item.amount);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: Text(l10n.subsTitle),
        actions: [IconButton(tooltip: l10n.addSubscription, icon: const Icon(Icons.add_rounded), onPressed: snapshot == null ? null : () => _addSubscription(snapshot))],
      ),
      body: snapshot == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusHero), boxShadow: AppTheme.cardShadowOn(brightness)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(_yearly ? l10n.subsPerYear : l10n.subsPerMonth, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness)))),
                      _PeriodToggle(yearly: _yearly, onChanged: (value) => setState(() => _yearly = value)),
                    ]),
                    const SizedBox(height: 8),
                    Text(formatMoney(total), style: AppTheme.figureStyle.copyWith(fontSize: 32, color: AppTheme.heroOnSurfaceOn(brightness))),
                    const SizedBox(height: 6),
                    Text(
                      thisWeek > 0 ? l10n.subsActiveWithWeek(active.length, formatMoney(thisWeek)) : l10n.subsActiveCount(active.length),
                      style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness)),
                    ),
                  ]),
                ),
                const SizedBox(height: 20),
                if (subscriptions.isEmpty)
                  _EmptyState(onAdd: () => _addSubscription(snapshot))
                else ...[
                  Text(l10n.subsYours, style: AppTheme.sectionStyle),
                  const SizedBox(height: 10),
                  _Group(children: [for (final item in active) _SubscriptionRow(subscription: item, onTap: () => _openActions(item))]),
                  if (paused.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(l10n.subsPaused, style: AppTheme.sectionStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                    const SizedBox(height: 10),
                    _Group(children: [for (final item in paused) _SubscriptionRow(subscription: item, onTap: () => _openActions(item))]),
                  ],
                ],
              ],
            ),
    );
  }

  Future<void> _openActions(Subscription subscription) async {
    final l10n = AppLocalizations.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(title: Text(subscription.name, style: AppTheme.sectionStyle), subtitle: Text('${formatMoney(subscription.amount)} · ${recurrenceLabel(l10n, subscription.recurrence)}')),
          ListTile(
            leading: Icon(subscription.active ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded),
            title: Text(subscription.active ? l10n.subsPause : l10n.subsResume),
            onTap: () => Navigator.pop(sheetContext, 'toggle'),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline_rounded, color: AppTheme.negativeOn(Theme.of(sheetContext).brightness)),
            title: Text(l10n.delete, style: TextStyle(color: AppTheme.negativeOn(Theme.of(sheetContext).brightness))),
            onTap: () => Navigator.pop(sheetContext, 'delete'),
          ),
        ]),
      ),
    );
    if (action == null) return;
    final controller = ref.read(financeControllerProvider.notifier);
    try {
      if (action == 'toggle') {
        await controller.updateSubscription(Subscription(id: subscription.id, name: subscription.name, amount: subscription.amount, nextPayment: subscription.nextPayment, categoryId: subscription.categoryId, accountId: subscription.accountId, recurrence: subscription.recurrence, active: !subscription.active, updatedAt: subscription.updatedAt));
      } else {
        await controller.deleteSubscription(subscription.id);
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }

  Future<void> _addSubscription(FinanceSnapshot snapshot) async {
    final l10n = AppLocalizations.of(context);
    if (snapshot.accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.pcAddAccountFirst)));
      return;
    }
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true, useSafeArea: true, builder: (_) => _AddSubscriptionSheet(snapshot: snapshot));
  }
}

class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({required this.yearly, required this.onChanged});
  final bool yearly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final muted = AppTheme.heroMutedOn(brightness);
    Widget segment(String label, bool selected, bool value) => GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(color: selected ? AppTheme.heroOnSurfaceOn(brightness) : Colors.transparent, borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
        child: Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? AppTheme.heroSurfaceOn(brightness) : muted)),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: muted.withValues(alpha: .18), borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [segment(l10n.recurrenceMonthlyShort, !yearly, false), segment(l10n.recurrenceYearlyShort, yearly, true)]),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Material(
      color: AppTheme.cardBgOn(brightness),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard), side: BorderSide(color: AppTheme.cardBorderOn(brightness))),
      child: Column(children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) Divider(height: 1, indent: 70, color: AppTheme.cardBorderOn(brightness)),
          child,
        ],
      ]),
    );
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({required this.subscription, required this.onTap});
  final Subscription subscription;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final visual = financeTintFor(subscription.name, financeIconFor(subscription.name, fallback: Icons.autorenew_rounded), brightness);
    final days = subscriptionDaysUntil(subscription);
    final soon = subscription.active && days <= 3;
    final dueLabel = !subscription.active
        ? l10n.subsPausedLabel
        : days == 0
            ? l10n.subsDueToday
            : days <= 14
                ? l10n.subsDueInDays(days)
                : formatDate(subscriptionNextRenewal(subscription));
    final muted = !subscription.active;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Opacity(
            opacity: muted ? .45 : 1,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: visual.background, borderRadius: BorderRadius.circular(13)),
              child: Icon(visual.icon, color: visual.color, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(subscription.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600, color: muted ? AppTheme.textMutedOn(brightness) : null)),
              const SizedBox(height: 2),
              Text(recurrenceLabel(l10n, subscription.recurrence), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(formatMoney(subscription.amount), style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700, color: muted ? AppTheme.textMutedOn(brightness) : null, fontFeatures: const [FontFeature.tabularFigures()])),
            const SizedBox(height: 2),
            Text(dueLabel, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: soon ? FontWeight.w700 : FontWeight.w500, color: soon ? AppTheme.brassOn(brightness) : AppTheme.neutralOn(brightness))),
          ]),
        ]),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(children: [
        Icon(Icons.autorenew_rounded, size: 40, color: AppTheme.textMutedOn(brightness)),
        const SizedBox(height: 10),
        Text(l10n.subsEmptyTitle, style: AppTheme.sectionStyle),
        const SizedBox(height: 4),
        Text(l10n.subsEmptyBody, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add_rounded), label: Text(l10n.addSubscription)),
      ]),
    );
  }
}

class _AddSubscriptionSheet extends ConsumerStatefulWidget {
  const _AddSubscriptionSheet({required this.snapshot});
  final FinanceSnapshot snapshot;

  @override
  ConsumerState<_AddSubscriptionSheet> createState() => _AddSubscriptionSheetState();
}

class _AddSubscriptionSheetState extends ConsumerState<_AddSubscriptionSheet> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  Recurrence _recurrence = Recurrence.monthly;
  DateTime _next = DateTime.now();
  late String _accountId = widget.snapshot.accounts.first.id;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (_name.text.trim().isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.subscriptionSaveFailed)));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(financeControllerProvider.notifier).addSubscription(name: _name.text.trim(), amount: amount, nextPayment: _next, accountId: _accountId, recurrence: _recurrence);
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(userFacingError(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final preview = financeTintFor(_name.text, financeIconFor(_name.text, fallback: Icons.autorenew_rounded), brightness);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l10n.addSubscription, style: AppTheme.sectionStyle),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.nameLabel,
              hintText: l10n.subsNameHint,
              prefixIcon: Padding(padding: const EdgeInsets.all(8), child: Container(decoration: BoxDecoration(color: preview.background, borderRadius: BorderRadius.circular(9)), child: Icon(preview.icon, size: 18, color: preview.color))),
            ),
          ),
          const SizedBox(height: 12),
          TextField(controller: _amount, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.pcAmount)),
          const SizedBox(height: 12),
          SegmentedButton<Recurrence>(
            segments: [for (final recurrence in const [Recurrence.weekly, Recurrence.monthly, Recurrence.yearly]) ButtonSegment(value: recurrence, label: Text(recurrenceLabel(l10n, recurrence)))],
            selected: {_recurrence},
            onSelectionChanged: (value) => setState(() => _recurrence = value.first),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(context: context, initialDate: _next, firstDate: DateTime(2015), lastDate: DateTime(2100));
              if (picked != null) setState(() => _next = picked);
            },
            child: InputDecorator(decoration: InputDecoration(labelText: l10n.subsNextRenewal, suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18)), child: Text(formatDate(_next))),
          ),
          if (widget.snapshot.accounts.length > 1) ...[
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _accountId,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.commonAccount),
              items: [for (final account in widget.snapshot.accounts.where((item) => item.active)) DropdownMenuItem(value: account.id, child: Text(account.name))],
              onChanged: (value) => setState(() => _accountId = value ?? _accountId),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l10n.save)),
        ]),
      ),
    );
  }
}

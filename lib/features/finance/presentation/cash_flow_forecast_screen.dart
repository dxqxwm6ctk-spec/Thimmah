import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/entitlement/feature_gate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/cash_flow_forecast.dart';
import '../domain/finance_models.dart';
import 'finance_charts.dart';
import 'finance_controller.dart';

class CashFlowForecastScreen extends ConsumerStatefulWidget {
  const CashFlowForecastScreen({super.key});
  @override
  ConsumerState<CashFlowForecastScreen> createState() => _CashFlowForecastScreenState();
}

class _CashFlowForecastScreenState extends ConsumerState<CashFlowForecastScreen> {
  int days = 30;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeControllerProvider);
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      appBar: AppBar(title: const Text('توقّع التدفق النقدي')),
      body: FeatureGate(
        feature: PremiumFeature.forecasting,
        child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(child: Text('تعذر بناء التوقّع')),
        data: (snapshot) {
          final forecast = buildCashFlowForecast(finance: snapshot, startBalance: snapshot.totalBalance, days: days);
          return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 40), children: [
            Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(
              'هذا توقّع تقديري فقط، مبني على رصيدك الحالي والتزاماتك المعروفة (فواتير غير مدفوعة، اشتراكات نشطة، عمليات متكررة). لا يشمل أي دخل أو مصروف غير متوقَّع، وليس ضماناً لما سيحصل فعلاً.',
              style: AppTheme.labelStyle.copyWith(fontSize: 12),
            ))),
            const SizedBox(height: 16),
            SegmentedButton<int>(
              segments: const [ButtonSegment(value: 30, label: Text('30 يوم')), ButtonSegment(value: 60, label: Text('60 يوم')), ButtonSegment(value: 90, label: Text('90 يوم'))],
              selected: {days},
              onSelectionChanged: (value) => setState(() => days = value.first),
            ),
            const SizedBox(height: 16),
            Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('الرصيد المتوقَّع', style: AppTheme.sectionStyle),
              const SizedBox(height: 16),
              // النحاسي هون مقصود: هاد رقم متوقَّع/تقديري لا فعلي، فما
              // بيستعمل اتفاقية الأخضر/الأحمر (ربح فعلي/خسارة فعلية).
              TrendLineChart(points: forecast.points.map((p) => p.projectedBalance).toList(), color: AppTheme.brassOn(brightness)),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _stat('الرصيد الحالي', forecast.startBalance, AppTheme.neutralOn(brightness)),
                _stat('الرصيد المتوقَّع بعد $days يوم', forecast.endBalance, forecast.endBalance >= forecast.startBalance ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness)),
              ]),
            ]))),
            if (forecast.firstNegativeDay != null) ...[
              const SizedBox(height: 16),
              Card(child: ListTile(
                leading: Icon(Icons.warning_amber_rounded, color: AppTheme.negativeOn(brightness)),
                title: Text('الرصيد متوقَّع يصير سالباً', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
                subtitle: Text('بحسب التزاماتك الحالية، الرصيد ممكن ينزل تحت الصفر بتاريخ ${formatDate(forecast.firstNegativeDay!)}.', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
              )),
            ],
            const SizedBox(height: 16),
            _eventsCard(forecast, brightness),
          ]);
        },
        ),
      ),
    );
  }

  Widget _stat(String label, double value, Color color) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11)),
    const SizedBox(height: 4),
    Text(formatMoney(value, signed: true), style: AppTheme.bodyStyle.copyWith(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
  ]);

  Widget _eventsCard(CashFlowForecast forecast, Brightness brightness) {
    final events = forecast.points.expand((p) => p.events).toList();
    if (events.isEmpty) {
      return Card(child: Padding(padding: const EdgeInsets.all(20), child: Text('لا توجد التزامات معروفة ضمن هذه الفترة.', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))));
    }
    return Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('الالتزامات المتوقَّعة', style: AppTheme.sectionStyle),
      const SizedBox(height: 12),
      ...events.map((event) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(_iconFor(event.source), color: event.type == FinanceTransactionType.income ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness)),
        title: Text(event.label, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(formatDate(event.date), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        trailing: Text(formatMoney(event.signedAmount, signed: true), style: TextStyle(fontWeight: FontWeight.bold, color: event.type == FinanceTransactionType.income ? AppTheme.positiveOn(brightness) : AppTheme.negativeOn(brightness))),
      )),
    ])));
  }

  IconData _iconFor(ForecastSource source) => switch (source) {
    ForecastSource.bill => Icons.receipt_long_outlined,
    ForecastSource.subscription => Icons.autorenew_rounded,
    ForecastSource.recurring => Icons.repeat_rounded,
  };
}

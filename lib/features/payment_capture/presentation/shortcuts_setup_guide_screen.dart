import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';

/// أي أتمتة بيشرحها الدليل.
enum ShortcutsGuideFlow { messages, applePay }

/// دليل مصوّر لإعداد أتمتة «الاختصارات» على iPhone — Apple ما بتسمح
/// بتركيب الأتمتة عن المستخدم ولا بمشاركتها برابط، فأحسن شي نقدر نعمله
/// إنه نوريه شو رح يشوف بالضبط بكل خطوة.
///
/// الرسومات مش لقطات شاشة: هي واجهات مرسومة بـFlutter بتقلّد تطبيق
/// «الاختصارات» (بتتبع الوضع الداكن ولغة التطبيق). أسماء عناصر iOS بالرسومات
/// ثابتة هون مش بملفات الترجمة لأنها أسماء Apple مش نصوص ذمّتي — وبنص
/// الخطوات العربي منذكر الاسم الإنجليزي جنبها لمستخدمي iPhone بالإنجليزي.
class ShortcutsSetupGuideScreen extends StatefulWidget {
  const ShortcutsSetupGuideScreen({super.key, this.initialFlow = ShortcutsGuideFlow.messages});
  final ShortcutsGuideFlow initialFlow;

  @override
  State<ShortcutsSetupGuideScreen> createState() => _ShortcutsSetupGuideScreenState();
}

class _ShortcutsSetupGuideScreenState extends State<ShortcutsSetupGuideScreen> {
  late ShortcutsGuideFlow _flow = widget.initialFlow;
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _setFlow(ShortcutsGuideFlow flow) {
    if (flow == _flow) return;
    setState(() {
      _flow = flow;
      _index = 0;
    });
    if (_pages.hasClients) _pages.jumpToPage(0);
  }

  void _go(int index, int count) {
    if (index < 0 || index >= count) return;
    _pages.animateToPage(index, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final steps = _flow == ShortcutsGuideFlow.messages ? _messageSteps(context) : _applePaySteps(context);
    final isLast = _index == steps.length - 1;
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        title: Text(context.l10n.pcGuideTitle),
        actions: [
          IconButton(icon: const Icon(Icons.open_in_new_rounded), tooltip: context.l10n.pcGuideOpenShortcuts, onPressed: () => openShortcutsApp(context)),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ShortcutsGuideFlow>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: ShortcutsGuideFlow.messages, icon: const Icon(Icons.sms_outlined, size: 18), label: Text(context.l10n.pcGuideFlowMessages)),
                  ButtonSegment(value: ShortcutsGuideFlow.applePay, icon: const Icon(Icons.wallet_rounded, size: 18), label: Text(context.l10n.pcGuideFlowApplePay)),
                ],
                selected: {_flow},
                onSelectionChanged: (value) => _setFlow(value.first),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              Text(context.l10n.pcGuideStepOf(_index + 1, steps.length), style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w700, color: AppTheme.brassOn(brightness))),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  child: LinearProgressIndicator(
                    value: (_index + 1) / steps.length,
                    minHeight: 5,
                    backgroundColor: AppTheme.neutralBgOn(brightness),
                    color: AppTheme.brassOn(brightness),
                  ),
                ),
              ),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              key: ValueKey(_flow),
              controller: _pages,
              itemCount: steps.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) => _StepPage(step: steps[index]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Row(children: [
              if (_index > 0) ...[
                Expanded(child: OutlinedButton(onPressed: () => _go(_index - 1, steps.length), child: Text(context.l10n.pcGuideBack))),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: isLast
                    ? FilledButton(onPressed: () => Navigator.of(context).maybePop(), child: Text(context.l10n.pcGuideDone))
                    : FilledButton(onPressed: () => _go(_index + 1, steps.length), child: Text(context.l10n.pcGuideNext)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  // ── الخطوات ────────────────────────────────────────────────────────

  List<_GuideStep> _commonOpening(BuildContext context) => [
        _GuideStep(
          title: context.l10n.pcGuideOpenTitle,
          body: context.l10n.pcGuideOpenBody,
          mock: const _AutomationTabMock(highlightTab: true),
          action: const _OpenShortcutsButton(),
        ),
        _GuideStep(
          title: context.l10n.pcGuideNewTitle,
          body: context.l10n.pcGuideNewBody,
          mock: const _AutomationTabMock(highlightTab: false),
        ),
      ];

  List<_GuideStep> _messageSteps(BuildContext context) => [
        ..._commonOpening(context),
        _GuideStep(title: context.l10n.pcGuideMsgTriggerTitle, body: context.l10n.pcGuideMsgTriggerBody, mock: const _TriggerListMock(highlight: _Trigger.message)),
        _GuideStep(
          title: context.l10n.pcGuideMsgContainsTitle,
          body: context.l10n.pcGuideMsgContainsBody,
          mock: const _MessageTriggerMock(),
          action: const _KeywordChips(keywords: ['JOD', 'د.أ', 'دينار']),
        ),
        _GuideStep(title: context.l10n.pcGuideRunTitle, body: context.l10n.pcGuideRunBody, mock: const _RunImmediatelyMock()),
        _GuideStep(title: context.l10n.pcGuideMsgActionTitle, body: context.l10n.pcGuideMsgActionBody, mock: const _ActionSearchMock(result: _Result.message)),
        _GuideStep(title: context.l10n.pcGuideMsgInputTitle, body: context.l10n.pcGuideMsgInputBody, mock: const _ActionCardMock(flow: ShortcutsGuideFlow.messages)),
        _GuideStep(title: context.l10n.pcGuideReadyTitle, body: context.l10n.pcGuideMsgReadyBody, mock: const _ReadyMock(flow: ShortcutsGuideFlow.messages)),
      ];

  List<_GuideStep> _applePaySteps(BuildContext context) => [
        ..._commonOpening(context),
        _GuideStep(title: context.l10n.pcGuidePayTriggerTitle, body: context.l10n.pcGuidePayTriggerBody, mock: const _TriggerListMock(highlight: _Trigger.transaction)),
        _GuideStep(title: context.l10n.pcGuidePayCardsTitle, body: context.l10n.pcGuidePayCardsBody, mock: const _TransactionTriggerMock()),
        _GuideStep(title: context.l10n.pcGuideRunTitle, body: context.l10n.pcGuideRunBody, mock: const _RunImmediatelyMock()),
        _GuideStep(title: context.l10n.pcGuidePayActionTitle, body: context.l10n.pcGuidePayActionBody, mock: const _ActionSearchMock(result: _Result.applePay)),
        _GuideStep(title: context.l10n.pcGuidePayInputTitle, body: context.l10n.pcGuidePayInputBody, mock: const _ActionCardMock(flow: ShortcutsGuideFlow.applePay)),
        _GuideStep(title: context.l10n.pcGuideReadyTitle, body: context.l10n.pcGuidePayReadyBody, mock: const _ReadyMock(flow: ShortcutsGuideFlow.applePay)),
      ];
}

/// يفتح تطبيق «الاختصارات». ما في رابط رسمي لشاشة «أتمتة جديدة» مباشرة.
Future<void> openShortcutsApp(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.pcGuideOpenFailed;
  var opened = false;
  try {
    opened = await launchUrl(Uri.parse('shortcuts://'), mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(failed)));
}

class _GuideStep {
  const _GuideStep({required this.title, required this.body, required this.mock, this.action});
  final String title;
  final String body;
  final Widget mock;
  final Widget? action;
}

class _StepPage extends StatelessWidget {
  const _StepPage({required this.step});
  final _GuideStep step;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      children: [
        Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 320), child: step.mock)),
        const SizedBox(height: 20),
        Text(step.title, style: AppTheme.sectionStyle.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(step.body, style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness), height: 1.6)),
        if (step.action != null) ...[const SizedBox(height: 14), step.action!],
      ],
    );
  }
}

class _OpenShortcutsButton extends StatelessWidget {
  const _OpenShortcutsButton();

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton.tonalIcon(
          icon: const Icon(Icons.open_in_new_rounded, size: 18),
          label: Text(context.l10n.pcGuideOpenShortcuts),
          onPressed: () => openShortcutsApp(context),
        ),
      );
}

/// كلمات مقترحة لـ«تحتوي الرسالة على» — نسخ بضغطة حتى يلصقها بالاختصارات.
class _KeywordChips extends StatelessWidget {
  const _KeywordChips({required this.keywords});
  final List<String> keywords;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(context.l10n.pcGuideCopyKeyword, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w700, color: AppTheme.textMutedOn(brightness))),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final keyword in keywords)
          ActionChip(
            avatar: const Icon(Icons.copy_rounded, size: 16),
            label: Text(keyword, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: keyword));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(context.l10n.pcGuideCopied(keyword)), duration: const Duration(seconds: 2)));
            },
          ),
      ]),
    ]);
  }
}

// ── رسومات تقلّد تطبيق «الاختصارات» ─────────────────────────────────

/// ألوان iOS نفسها (مش ألوان ذمّتي) حتى الرسمة تشبه اللي رح يشوفه.
class _Ios {
  const _Ios(this.dark);
  final bool dark;
  Color get bg => dark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
  Color get cell => dark ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
  Color get text => dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
  Color get secondary => const Color(0xFF8E8E93);
  Color get separator => dark ? const Color(0xFF38383A) : const Color(0xFFC6C6C8);
  Color get blue => dark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF);
  Color get field => dark ? const Color(0xFF2C2C2E) : const Color(0xFFE3E3E8);
}

/// اسم عنصر iOS حسب لغة التطبيق.
String _t(BuildContext context, String ar, String en) => Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child, this.title, this.leading, this.trailing, this.largeTitle = false, this.bottom});
  final Widget child;
  final String? title;
  final Widget? leading;
  final Widget? trailing;
  final bool largeTitle;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    return Container(
      height: 340,
      decoration: BoxDecoration(
        color: ios.bg,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: ios.dark ? const Color(0xFF3A3A3C) : const Color(0xFF1C1C1E), width: 6),
        boxShadow: AppTheme.cardShadowOn(Theme.of(context).brightness),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        // شريط الحالة + الجزيرة
        SizedBox(
          height: 26,
          child: Center(child: Container(width: 74, height: 18, decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)))),
        ),
        SizedBox(
          height: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              SizedBox(width: 64, child: Align(alignment: AlignmentDirectional.centerStart, child: leading ?? const SizedBox())),
              Expanded(
                child: largeTitle || title == null
                    ? const SizedBox()
                    : Text(title!, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: ios.text)),
              ),
              SizedBox(width: 64, child: Align(alignment: AlignmentDirectional.centerEnd, child: trailing ?? const SizedBox())),
            ]),
          ),
        ),
        if (largeTitle && title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(alignment: AlignmentDirectional.centerStart, child: Text(title!, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: ios.text))),
          ),
        Expanded(
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: child),
        ),
        ?bottom,
      ]),
    );
  }
}

/// إطار نابض حول العنصر اللي لازم ينضغط، مع أيقونة إصبع.
class _Tap extends StatefulWidget {
  const _Tap({required this.child, this.radius = 10, this.showFinger = true});
  final Widget child;
  final double radius;
  final bool showFinger;

  @override
  State<_Tap> createState() => _TapState();
}

class _TapState extends State<_Tap> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brass = AppTheme.brassOn(Theme.of(context).brightness);
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) => Stack(clipBehavior: Clip.none, children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(color: brass, width: 2),
            boxShadow: [BoxShadow(color: brass.withValues(alpha: .15 + .25 * _pulse.value), blurRadius: 4 + 8 * _pulse.value, spreadRadius: 1 + 2 * _pulse.value)],
          ),
          child: child,
        ),
        if (widget.showFinger)
          PositionedDirectional(
            end: 6,
            bottom: -14 + 4 * _pulse.value,
            child: Icon(Icons.touch_app_rounded, size: 26, color: brass, shadows: const [Shadow(color: Color(0x55000000), blurRadius: 4)]),
          ),
      ]),
      child: widget.child,
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    return Container(
      decoration: BoxDecoration(color: ios.cell, borderRadius: BorderRadius.circular(10)),
      child: Column(children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) Padding(padding: const EdgeInsetsDirectional.only(start: 44), child: Divider(height: .5, thickness: .5, color: ios.separator)),
          child,
        ],
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, this.icon, this.iconColor, this.value, this.chevron = false, this.check = false, this.toggle});
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final String? value;
  final bool chevron;
  final bool check;
  final bool? toggle;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    return SizedBox(
      height: 40,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(children: [
          if (icon != null) ...[
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: iconColor ?? ios.blue, borderRadius: BorderRadius.circular(6)),
              child: Icon(icon, size: 15, color: Colors.white),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, color: ios.text))),
          if (value != null) Text(value!, style: TextStyle(fontSize: 13.5, color: ios.secondary)),
          if (check) Icon(Icons.check_rounded, size: 18, color: ios.blue),
          if (toggle != null) _MiniSwitch(on: toggle!),
          if (chevron) Icon(Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, size: 18, color: ios.secondary),
        ]),
      ),
    );
  }
}

class _MiniSwitch extends StatelessWidget {
  const _MiniSwitch({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    return Container(
      width: 36,
      height: 22,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(color: on ? const Color(0xFF34C759) : ios.field, borderRadius: BorderRadius.circular(11)),
      child: Align(
        alignment: on ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: Container(width: 18, height: 18, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
      ),
    );
  }
}

class _NavText extends StatelessWidget {
  const _NavText(this.text, {this.bold = false});
  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    return Text(text, maxLines: 1, style: TextStyle(fontSize: 13.5, color: ios.blue, fontWeight: bold ? FontWeight.w600 : FontWeight.w400));
  }
}

/// تبويب «الأتمتة»: يا إما بنبرز التبويب نفسه (الخطوة 1) يا زر «+» (الخطوة 2).
class _AutomationTabMock extends StatelessWidget {
  const _AutomationTabMock({required this.highlightTab});
  final bool highlightTab;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    Widget tab(IconData icon, String label, {bool selected = false}) => Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 22, color: selected ? ios.blue : ios.secondary),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, color: selected ? ios.blue : ios.secondary)),
        ]);
    final plus = Icon(Icons.add_rounded, size: 24, color: ios.blue);
    return _PhoneFrame(
      largeTitle: true,
      title: _t(context, 'الأتمتة', 'Automation'),
      trailing: highlightTab ? plus : _Tap(radius: 8, child: Padding(padding: const EdgeInsets.all(2), child: plus)),
      bottom: Container(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
        decoration: BoxDecoration(color: ios.cell, border: Border(top: BorderSide(color: ios.separator, width: .5))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          tab(Icons.layers_rounded, _t(context, 'الاختصارات', 'Shortcuts')),
          highlightTab
              ? _Tap(radius: 10, showFinger: true, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), child: tab(Icons.schedule_rounded, _t(context, 'الأتمتة', 'Automation'), selected: true)))
              : tab(Icons.schedule_rounded, _t(context, 'الأتمتة', 'Automation'), selected: true),
          tab(Icons.grid_view_rounded, _t(context, 'المعرض', 'Gallery')),
        ]),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.schedule_rounded, size: 44, color: ios.secondary.withValues(alpha: .6)),
        const SizedBox(height: 8),
        Text(_t(context, 'لا توجد أتمتة بعد', 'No automations yet'), style: TextStyle(fontSize: 13, color: ios.secondary)),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(color: ios.blue, borderRadius: BorderRadius.circular(16)),
          child: Text(_t(context, 'أتمتة جديدة', 'New Automation'), style: const TextStyle(fontSize: 12.5, color: Colors.white, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

enum _Trigger { message, transaction }

class _TriggerListMock extends StatelessWidget {
  const _TriggerListMock({required this.highlight});
  final _Trigger highlight;

  @override
  Widget build(BuildContext context) {
    final message = _Row(label: _t(context, 'الرسالة', 'Message'), icon: Icons.chat_bubble_rounded, iconColor: const Color(0xFF34C759), chevron: true);
    final transaction = _Row(label: _t(context, 'المعاملة', 'Transaction'), icon: Icons.wallet_rounded, iconColor: const Color(0xFF1C1C1E), chevron: true);
    return _PhoneFrame(
      title: _t(context, 'أتمتة جديدة', 'New Automation'),
      leading: _NavText(_t(context, 'إلغاء', 'Cancel')),
      child: Column(children: [
        _Group(children: [
          _Row(label: _t(context, 'الوقت من اليوم', 'Time of Day'), icon: Icons.wb_sunny_rounded, iconColor: const Color(0xFFFF9500), chevron: true),
          _Row(label: _t(context, 'المنبّه', 'Alarm'), icon: Icons.alarm_rounded, iconColor: const Color(0xFFFF9500), chevron: true),
          _Row(label: _t(context, 'البريد الإلكتروني', 'Email'), icon: Icons.mail_rounded, chevron: true),
        ]),
        const SizedBox(height: 12),
        if (highlight == _Trigger.message) ...[
          _Tap(child: _Group(children: [message])),
          const SizedBox(height: 12),
          _Group(children: [transaction]),
        ] else ...[
          _Group(children: [message]),
          const SizedBox(height: 12),
          _Tap(child: _Group(children: [transaction])),
        ],
      ]),
    );
  }
}

class _MessageTriggerMock extends StatelessWidget {
  const _MessageTriggerMock();

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    return _PhoneFrame(
      title: _t(context, 'الرسالة', 'Message'),
      leading: _NavText(_t(context, 'رجوع', 'Back')),
      trailing: _NavText(_t(context, 'التالي', 'Next'), bold: true),
      child: Column(children: [
        const SizedBox(height: 6),
        _Group(children: [_Row(label: _t(context, 'المُرسل', 'Sender'), value: _t(context, 'اختيار', 'Choose'))]),
        const SizedBox(height: 12),
        _Tap(
          child: _Group(children: [
            SizedBox(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(children: [
                  Text(_t(context, 'تحتوي الرسالة على', 'Message Contains'), style: TextStyle(fontSize: 13.5, color: ios.text)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: ios.field, borderRadius: BorderRadius.circular(6)),
                      child: Text('JOD', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: ios.text)),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            _t(context, 'عند استلام رسالة تحتوي على «JOD»', 'When I get a message containing "JOD"'),
            style: TextStyle(fontSize: 11.5, color: ios.secondary),
          ),
        ),
      ]),
    );
  }
}

class _TransactionTriggerMock extends StatelessWidget {
  const _TransactionTriggerMock();

  @override
  Widget build(BuildContext context) {
    return _PhoneFrame(
      title: _t(context, 'المعاملة', 'Transaction'),
      leading: _NavText(_t(context, 'رجوع', 'Back')),
      trailing: _NavText(_t(context, 'التالي', 'Next'), bold: true),
      child: Column(children: [
        const SizedBox(height: 6),
        _Tap(child: _Group(children: [_Row(label: _t(context, 'البطاقة', 'Card'), value: _t(context, 'كل البطاقات', 'All Cards'), chevron: true)])),
        const SizedBox(height: 12),
        _Group(children: [
          _Row(label: _t(context, 'الفئة', 'Category'), value: _t(context, 'أي فئة', 'Any'), chevron: true),
          _Row(label: _t(context, 'التاجر', 'Merchant'), value: _t(context, 'أي تاجر', 'Any'), chevron: true),
        ]),
      ]),
    );
  }
}

class _RunImmediatelyMock extends StatelessWidget {
  const _RunImmediatelyMock();

  @override
  Widget build(BuildContext context) {
    return _PhoneFrame(
      title: _t(context, 'أتمتة جديدة', 'New Automation'),
      leading: _NavText(_t(context, 'رجوع', 'Back')),
      trailing: _NavText(_t(context, 'التالي', 'Next'), bold: true),
      child: Column(children: [
        const SizedBox(height: 6),
        _Group(children: [
          _Row(label: _t(context, 'التشغيل بعد التأكيد', 'Run After Confirmation')),
          _Tap(radius: 6, child: _Row(label: _t(context, 'تشغيل فوراً', 'Run Immediately'), check: true)),
        ]),
        const SizedBox(height: 14),
        _Group(children: [_Row(label: _t(context, 'إشعار عند التشغيل', 'Notify When Run'), toggle: false)]),
      ]),
    );
  }
}

enum _Result { message, applePay }

class _ActionSearchMock extends StatelessWidget {
  const _ActionSearchMock({required this.result});
  final _Result result;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    final brass = AppTheme.brassOn(Theme.of(context).brightness);
    Widget appRow(String label, IconData icon) => SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(Brightness.light), borderRadius: BorderRadius.circular(7)),
                child: Icon(icon, size: 15, color: brass),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, color: ios.text))),
            ]),
          ),
        );
    final message = appRow(_t(context, 'سجّل رسالة دفع', 'Record payment message'), Icons.credit_card_rounded);
    final applePay = appRow(_t(context, 'سجّل عملية Apple Pay', 'Record Apple Pay purchase'), Icons.wallet_rounded);
    return _PhoneFrame(
      title: _t(context, 'أتمتة فارغة جديدة', 'New Blank Automation'),
      trailing: _NavText(_t(context, 'تم', 'Done'), bold: true),
      child: Column(children: [
        const SizedBox(height: 4),
        Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(color: ios.field, borderRadius: BorderRadius.circular(10)),
          child: Row(children: [
            Icon(Icons.search_rounded, size: 17, color: ios.secondary),
            const SizedBox(width: 6),
            Text('Thimmah', style: TextStyle(fontSize: 13.5, color: ios.text)),
          ]),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text('THIMMAH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .6, color: ios.secondary)),
          ),
        ),
        if (result == _Result.message) ...[
          _Tap(child: _Group(children: [message])),
          const SizedBox(height: 8),
          _Group(children: [applePay]),
        ] else ...[
          _Group(children: [message]),
          const SizedBox(height: 8),
          _Tap(child: _Group(children: [applePay])),
        ],
      ]),
    );
  }
}

/// بطاقة الإجراء بعد إضافته — المتغيّر اللي لازم يتعبّى مبروز.
class _ActionCardMock extends StatelessWidget {
  const _ActionCardMock({required this.flow});
  final ShortcutsGuideFlow flow;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    final brass = AppTheme.brassOn(Theme.of(context).brightness);
    final plain = TextStyle(fontSize: 13.5, color: ios.text, height: 1.9);
    Widget token(String text) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(color: ios.blue.withValues(alpha: .15), borderRadius: BorderRadius.circular(6)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.settings_suggest_rounded, size: 13, color: ios.blue),
            const SizedBox(width: 3),
            Text(text, style: TextStyle(fontSize: 13, color: ios.blue, fontWeight: FontWeight.w600)),
          ]),
        );
    final input = _t(context, 'مُدخل الاختصار', 'Shortcut Input');
    final List<Widget> sentence = flow == ShortcutsGuideFlow.messages
        ? [
            Text(_t(context, 'سجّل', 'Record'), style: plain),
            _Tap(radius: 8, child: token(input)),
            Text(_t(context, 'في Thimmah', 'in Thimmah'), style: plain),
          ]
        : [
            Text(_t(context, 'سجّل', 'Record'), style: plain),
            _Tap(radius: 8, showFinger: false, child: token(_t(context, 'المبلغ', 'Amount'))),
            Text(_t(context, 'لدى', 'at'), style: plain),
            _Tap(radius: 8, child: token(_t(context, 'التاجر', 'Merchant'))),
          ];
    return _PhoneFrame(
      title: _t(context, 'أتمتة فارغة جديدة', 'New Blank Automation'),
      trailing: _NavText(_t(context, 'تم', 'Done'), bold: true),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
          decoration: BoxDecoration(color: ios.cell, borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(Brightness.light), borderRadius: BorderRadius.circular(6)),
                child: Icon(flow == ShortcutsGuideFlow.messages ? Icons.credit_card_rounded : Icons.wallet_rounded, size: 13, color: brass),
              ),
              const SizedBox(width: 8),
              Text('Thimmah', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: ios.secondary)),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: sentence),
          ]),
        ),
        const SizedBox(height: 10),
        if (flow == ShortcutsGuideFlow.messages)
          Text(_t(context, 'الرسالة ← مُدخل الاختصار', 'Message ← Shortcut Input'), textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: ios.secondary))
        else
          Text(_t(context, 'مُدخل الاختصار ← المبلغ / التاجر', 'Shortcut Input → Amount / Merchant'), textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: ios.secondary)),
      ]),
    );
  }
}

/// الخطوة الأخيرة: كيف رح تبيّن الأتمتة بالقائمة لما تخلص.
class _ReadyMock extends StatelessWidget {
  const _ReadyMock({required this.flow});
  final ShortcutsGuideFlow flow;

  @override
  Widget build(BuildContext context) {
    final ios = _Ios(Theme.of(context).brightness == Brightness.dark);
    final isMessages = flow == ShortcutsGuideFlow.messages;
    return _PhoneFrame(
      largeTitle: true,
      title: _t(context, 'الأتمتة', 'Automation'),
      trailing: Icon(Icons.add_rounded, size: 24, color: ios.blue),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: ios.cell, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: isMessages ? const Color(0xFF34C759) : const Color(0xFF1C1C1E), borderRadius: BorderRadius.circular(9)),
              child: Icon(isMessages ? Icons.chat_bubble_rounded : Icons.wallet_rounded, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  isMessages ? _t(context, 'عند استلام رسالة تحتوي على «JOD»', 'When I get a message containing "JOD"') : _t(context, 'عند الضغط على أي بطاقة', 'When I tap any card'),
                  maxLines: 2,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ios.text),
                ),
                const SizedBox(height: 2),
                Text(
                  isMessages ? _t(context, 'سجّل رسالة دفع', 'Record payment message') : _t(context, 'سجّل عملية Apple Pay', 'Record Apple Pay purchase'),
                  style: TextStyle(fontSize: 12, color: ios.secondary),
                ),
              ]),
            ),
          ]),
        ),
        const Spacer(),
        Icon(Icons.check_circle_rounded, size: 46, color: AppTheme.positiveOn(Theme.of(context).brightness)),
        const SizedBox(height: 24),
      ]),
    );
  }
}

/// اختصار للترجمات داخل هالملف.
extension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

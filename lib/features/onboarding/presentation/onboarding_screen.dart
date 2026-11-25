import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart' show formatMoney;
import '../../../l10n/app_localizations.dart';

/// مفتاح تخزين "شاف المستخدم شاشة الترحيب" — نفس أسلوب تسمية مفاتيح
/// `SettingsController` (`thimmah.<key>`).
const onboardingSeenKey = 'thimmah.onboarding.v1';

/// true لو المستخدم شاف شاشة الترحيب. فشل القراءة (نادراً) بيرجّع
/// true — أي "اعتبره شافها" — حتى ما يعلّق بدء التطبيق على قراءة
/// تخزين محلي ممكن تفشل.
///
/// **`StateProvider` لا `Provider` عادي عمداً**: `redirect` بـ
/// `app_router.dart` بيقرأه بـ`ref.read` (لقيمة حيّة وقت كل استدعاء،
/// مو نسخة ملتقطة). لو كان `Provider` عادي بيحسب قيمته مرة وحدة
/// ويحفظها، فلما `_finish` تحت تكتب العلم بـSharedPreferences، الراوتر
/// كان رح يضل يقرأ القيمة القديمة (false) ويرجّع يحوّل المستخدم لـ
/// `/onboarding` رغم إنه خلص فعلياً — بالضبط عطل "لنبدأ ما بيشتغل".
/// `StateProvider` بيخلينا نغيّر القيمة بالذاكرة فوراً ومتزامن مع
/// الكتابة، فالـredirect يشوف التغيير على طول.
final hasSeenOnboardingProvider = StateProvider<bool>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  try {
    return preferences.getBool(onboardingSeenKey) ?? false;
  } catch (_) {
    return true;
  }
});

/// 3 شاشات ترحيب (مطابقة لمسمّيات التصميم: 02 Welcome، D6 Welcome 2،
/// D7 Welcome 3) — كل وحدة تشرح فكرة واحدة فقط: المعادلة الأساسية،
/// دفتر الأشخاص، وخصوصية البيانات المحلية.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  /// اختصار: كل دوال بناء الصفحات تحت بتستعمل نصوص مترجمة، وكلها
  /// جوا نفس الـ`State` اللي عنده `context`.
  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (index) => setState(() => _page = index),
                children: [
                  _welcomePage(brightness),
                  _peoplePage(brightness),
                  _privacyPage(brightness),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                children: [
                  _pageDots(),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _page < 2 ? _next : () => _finish(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: AppTheme.heroSurfaceOn(brightness),
                      foregroundColor: AppTheme.heroOnSurfaceOn(brightness),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusButton,
                        ),
                      ),
                    ),
                    child: Text(_page < 2 ? l10n.onbNext : l10n.onbStart),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _next() => _controller.nextPage(
    duration: const Duration(milliseconds: 280),
    curve: Curves.easeOut,
  );

  // ── شاشة 1: كل ما لك وما عليك، في رقم واحد ─────────────────────────
  Widget _welcomePage(Brightness brightness) => _pageScaffold(
    headline: l10n.onbHeadline1,
    body: null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heroBreakdownCard(brightness),
        const SizedBox(height: 28),
        _featureRow(
          Icons.people_alt_rounded,
          l10n.onbPeopleTitle,
          l10n.onbPeopleBody,
          brightness,
        ),
        const SizedBox(height: 16),
        _featureRow(
          Icons.account_balance_wallet_rounded,
          l10n.onbMoneyTitle,
          l10n.onbMoneyBody,
          brightness,
        ),
        const SizedBox(height: 16),
        _featureRow(
          Icons.event_note_rounded,
          l10n.onbPlansTitle,
          l10n.onbPlansBody,
          brightness,
        ),
      ],
    ),
  );

  // ── شاشة 2: الديون بين الناس لها دفتر خاص ───────────────────────────
  Widget _peoplePage(Brightness brightness) => _pageScaffold(
    headline: l10n.onbHeadline2,
    body:
        l10n.onbBody2,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _peoplePreviewCard(brightness),
        const SizedBox(height: 24),
        _featureRow(
          Icons.notifications_outlined,
          l10n.onbRemindersTitle,
          l10n.onbRemindersBody,
          brightness,
        ),
        const SizedBox(height: 16),
        _featureRow(
          Icons.check_circle_outline_rounded,
          l10n.onbFullLogTitle,
          l10n.onbFullLogBody,
          brightness,
        ),
      ],
    ),
  );

  Widget _peoplePreviewCard(Brightness brightness) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: AppTheme.cardBgOn(brightness),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.cardBorderOn(brightness)),
    ),
    child: Column(
      children: [
        _previewPersonRow(
          l10n.onbSampleName1,
          l10n.onbSampleOwesYou,
          330.00,
          AppTheme.positiveOn(brightness),
          brightness,
        ),
        Divider(height: 1, color: AppTheme.cardBorderOn(brightness)),
        _previewPersonRow(
          l10n.onbSampleName2,
          l10n.onbSampleYouOwe,
          209.50,
          AppTheme.negativeOn(brightness),
          brightness,
        ),
      ],
    ),
  );

  Widget _previewPersonRow(
    String name,
    String status,
    double amount,
    Color color,
    Brightness brightness,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: AppTheme.cardBorderOn(brightness),
          child: Text(
            name.substring(0, 1),
            style: TextStyle(
              color: AppTheme.textPrimaryOn(brightness),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                status,
                style: AppTheme.labelStyle.copyWith(color: color, fontSize: 12),
              ),
            ],
          ),
        ),
        Text(
          formatMoney(amount),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );

  // ── شاشة 3: بياناتك تبقى عندك ───────────────────────────────────────
  Widget _privacyPage(Brightness brightness) => _pageScaffold(
    headline: l10n.onbHeadline3,
    body:
        l10n.onbBody3,
    child: Column(
      children: [
        _privacyFeatureCard(
          Icons.smartphone_outlined,
          l10n.onbPrivacy1,
          brightness,
        ),
        const SizedBox(height: 12),
        _privacyFeatureCard(
          Icons.fingerprint_rounded,
          l10n.onbPrivacy2,
          brightness,
        ),
        const SizedBox(height: 12),
        _privacyFeatureCard(
          Icons.download_outlined,
          l10n.onbPrivacy3,
          brightness,
        ),
      ],
    ),
  );

  Widget _privacyFeatureCard(
    IconData icon,
    String text,
    Brightness brightness,
  ) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.cardBgOn(brightness),
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      border: Border.all(color: AppTheme.cardBorderOn(brightness)),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.cardBorderOn(brightness),
            borderRadius: BorderRadius.circular(AppTheme.radiusInput),
          ),
          child: Icon(icon, color: AppTheme.textMutedOn(brightness), size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: AppTheme.bodyStyle)),
      ],
    ),
  );

  // ── هيكل صفحة مشترك ─────────────────────────────────────────────────
  Widget _pageScaffold({
    required String headline,
    String? body,
    required Widget child,
  }) => Builder(
    builder: (context) {
      final brightness = Theme.of(context).brightness;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text(
              headline,
              style: AppTheme.titleStyle.copyWith(fontSize: 30, height: 1.35),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(
                body,
                style: AppTheme.bodyStyle.copyWith(
                  color: AppTheme.textMutedOn(brightness),
                  fontSize: 16,
                ),
              ),
            ],
            const SizedBox(height: 24),
            child,
            const SizedBox(height: 12),
          ],
        ),
      );
    },
  );

  Widget _heroBreakdownCard(Brightness brightness) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppTheme.heroSurfaceOn(brightness),
      borderRadius: BorderRadius.circular(AppTheme.radiusHero),
      boxShadow: AppTheme.cardShadowOn(brightness),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.onbCashInAccounts,
          style: AppTheme.labelStyle.copyWith(
            color: AppTheme.heroMutedOn(brightness),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '840.00',
          style: AppTheme.bodyStyle.copyWith(
            color: AppTheme.heroOnSurfaceOn(brightness),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.onbPlusOwedToYou,
          style: AppTheme.labelStyle.copyWith(
            color: AppTheme.heroMutedOn(brightness),
          ),
        ),
        Text(
          '610.00',
          style: TextStyle(
            color: AppTheme.positiveOn(brightness),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.onbMinusYouOwe,
          style: AppTheme.labelStyle.copyWith(
            color: AppTheme.heroMutedOn(brightness),
          ),
        ),
        Text(
          '209.50',
          style: TextStyle(
            color: AppTheme.negativeOn(brightness),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Container(height: 1, color: AppTheme.brassOn(brightness)),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.onbNetPosition,
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.heroOnSurfaceOn(brightness),
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '1,240.50',
              style: AppTheme.figureStyle.copyWith(
                color: AppTheme.heroOnSurfaceOn(brightness),
                fontSize: 26,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _featureRow(
    IconData icon,
    String title,
    String description,
    Brightness brightness,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppTheme.proBgOn(brightness),
          borderRadius: BorderRadius.circular(AppTheme.radiusInput),
        ),
        child: Icon(icon, color: AppTheme.brassOn(brightness), size: 20),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTheme.sectionStyle),
            const SizedBox(height: 2),
            Text(
              description,
              style: AppTheme.bodyStyle.copyWith(
                color: AppTheme.textMutedOn(brightness),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _pageDots() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(
      3,
      (index) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: index == _page ? 20 : 6,
        height: 6,
        decoration: BoxDecoration(
          color: index == _page ? AppTheme.brass : AppTheme.borderPill,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        ),
      ),
    ),
  );

  Future<void> _finish(BuildContext context) async {
    // نحدّث الحالة بالذاكرة فوراً — هاد يشغّل refreshListenable
    // بـapp_router.dart ويخلي الـredirect يشوف "شافها" فوراً بلا
    // ما ننتظر إعادة قراءة SharedPreferences.
    ref.read(hasSeenOnboardingProvider.notifier).state = true;
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setBool(onboardingSeenKey, true);
    if (context.mounted) context.go('/auth');
  }
}

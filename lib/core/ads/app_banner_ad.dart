import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../entitlement/entitlement_controller.dart';
import 'ad_config.dart';
import 'ads_service.dart';

/// بانر أسفل الشاشة للنسخة المجانية.
///
/// ما بياخد أي مساحة قبل ما الإعلان يوصل فعلاً، ولا لو فشل: لا فراغ ولا
/// مؤشر تحميل.
class AppBannerAd extends ConsumerWidget {
  const AppBannerAd({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(showAdsProvider)) {
      if (!AdConfig.testAds) return const SizedBox.shrink();
      return _TestNote('الإعلانات مخفية — الاشتراك: ${ref.watch(entitlementProvider).status.name}');
    }
    // الكيبورد مفتوح: البانر بيزاحم حقل الكتابة وبيسبّب ضغطات بالغلط.
    if (MediaQuery.viewInsetsOf(context).bottom > 0) return const SizedBox.shrink();
    final width = MediaQuery.sizeOf(context).width.truncate();
    return _Banner(key: ValueKey(width), service: ref.watch(adsServiceProvider)!, width: width);
  }
}

class _Banner extends StatefulWidget {
  const _Banner({super.key, required this.service, required this.width});
  final AdsService service;
  final int width;

  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  BannerAd? _ad;
  bool _loaded = false;

  /// لنسخة الفحص بس ([AdConfig.testAds]).
  String _note = 'عم نطلب إعلان تجريبي…';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ready = await widget.service.ensureReady();
    if (!mounted) return;
    if (!ready) {
      _setNote('ما تجهّزت الإعلانات (الموافقة أو الشبكة)');
      return;
    }
    // المقاسات الثابتة عن قصد: البانر «المتكيّف الكبير» بياخد لحد خُمس
    // الشاشة، وهاد كتير على شاشة أرقام.
    final size = widget.width >= AdSize.leaderboard.width ? AdSize.leaderboard : AdSize.banner;
    final ad = BannerAd(
      adUnitId: widget.service.bannerUnitId,
      size: size,
      request: AdsService.request,
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('ما وصل إعلان: ${error.code} ${error.message}');
          // فشل التحديث الدوري بيجي بعد إعلان ناجح: منخلّي القديم معروض.
          if (_loaded) return;
          ad.dispose();
          if (identical(_ad, ad)) _ad = null;
          _setNote('ما وصل إعلان: ${error.code} ${error.message}');
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  void _setNote(String note) {
    if (AdConfig.testAds && mounted) setState(() => _note = note);
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (!_loaded || ad == null) return AdConfig.testAds ? _TestNote(_note) : const SizedBox.shrink();
    final brightness = Theme.of(context).brightness;
    // فاصل ومسافة عن الشريط السفلي: سياسة AdMob بتمنع إعلان لازق بأزرار.
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardBgOn(brightness),
        border: Border.symmetric(horizontal: BorderSide(color: AppTheme.cardBorderOn(brightness))),
      ),
      alignment: Alignment.center,
      height: ad.size.height + 18,
      child: SizedBox(width: ad.size.width.toDouble(), height: ad.size.height.toDouble(), child: AdWidget(ad: ad)),
    );
  }
}

/// سطر حالة لنسخة الفحص بس: على الآيفون ما في طريقة ثانية نشوف سبب الفشل.
class _TestNote extends StatelessWidget {
  const _TestNote(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8),
    child: Text('نسخة فحص: $text', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
  );
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/business/presentation/company_home_screen.dart';
import '../../features/home/presentation/dashboard_screen.dart';
import '../settings/account_mode.dart';

/// غلاف بسيط على مسار `/home` يختار الشاشة المعروضة حسب وضع الحساب —
/// بديل عن مسار منفصل للوضع التجاري، حتى ما نكرر منطق التنقّل السفلي
/// (`AppScaffold`/`ShellRoute`) لكل وضع.
class HomeRouteScreen extends ConsumerWidget {
  const HomeRouteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(accountModeProvider);
    return mode == AccountMode.business ? const CompanyHomeScreen() : const DashboardScreen();
  }
}

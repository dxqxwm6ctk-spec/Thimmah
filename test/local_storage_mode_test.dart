import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thimmah/core/auth/auth_controller.dart';
import 'package:thimmah/core/settings/settings_controller.dart';
import 'package:thimmah/core/supabase/supabase_client.dart';
import 'package:thimmah/features/finance/data/local_finance_repository.dart';
import 'package:thimmah/features/finance/presentation/finance_controller.dart';
import 'package:thimmah/features/people/data/local_people_repository.dart';
import 'package:thimmah/features/people/presentation/people_controller.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('people and finance repositories are always local even when authenticated', () async {
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthController(false)
      ..state = const AuthState(status: AuthStatus.authenticated);

    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      authControllerProvider.overrideWith((ref) => auth),
    ]);
    addTearDown(container.dispose);

    final peopleRepo = container.read(peopleRepositoryProvider);
    final financeRepo = container.read(financeRepositoryProvider);

    expect(peopleRepo, isA<LocalPeopleRepository>());
    expect(financeRepo, isA<LocalFinanceRepository>());
    expect(isSupabaseReady, isFalse);
  });
}

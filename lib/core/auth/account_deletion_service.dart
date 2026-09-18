import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase/supabase_client.dart';

class AccountDeletionService {
  AccountDeletionService({SupabaseClient? client})
    : _client = client ?? supabaseClient;
  final SupabaseClient _client;

  Future<void> deleteAccount() async {
    final user = _client.auth.currentUser;
    if (user == null) throw const FormatException('ما في حساب مسجّل دخول');
    for (final table in [
      'finance_transactions',
      'transactions',
      'people',
      'accounts',
      'finance_categories',
      'bills',
      'subscriptions',
      'budgets',
      'goals',
    ]) {
      await _client.from(table).delete().eq('user_id', user.id);
    }
    await _client.from('profiles').delete().eq('id', user.id);
    await _client.auth.signOut();
  }
}

final accountDeletionServiceProvider = Provider<AccountDeletionService>(
  (ref) => AccountDeletionService(),
);

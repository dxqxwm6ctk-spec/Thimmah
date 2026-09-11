import 'finance_models.dart';

abstract interface class FinanceRepository {
  Future<FinanceSnapshot> load();
  Future<void> save(FinanceSnapshot snapshot);
}

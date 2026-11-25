import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/settings/settings_controller.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_controller.dart';
import '../domain/goal_contribution.dart';

final goalContributionsProvider = StateNotifierProvider<GoalContributionsController, List<GoalContribution>>((ref) {
  return GoalContributionsController(preferences: ref.watch(sharedPreferencesProvider), finance: () => ref.read(financeControllerProvider.notifier));
});

/// إضافة/سحب من هدف: بيحدّث رصيد الهدف بالمال (المصدر الوحيد للرصيد)،
/// وبيحفظ الحركة بسجل محلي للتاريخ والرسم.
class GoalContributionsController extends StateNotifier<List<GoalContribution>> {
  GoalContributionsController({required this.preferences, required this.finance}) : super(_load(preferences));

  final SharedPreferences preferences;
  final FinanceController Function() finance;
  static const _key = 'goal_contributions.v1';

  static List<GoalContribution> _load(SharedPreferences preferences) {
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      return [for (final item in jsonDecode(raw) as List) GoalContribution.fromJson(Map<String, dynamic>.from(item as Map))];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persist(List<GoalContribution> items) async {
    if (mounted) state = items;
    await preferences.setString(_key, jsonEncode([for (final item in items) item.toJson()]));
  }

  List<GoalContribution> forGoal(String goalId) => state.where((item) => item.goalId == goalId).toList()..sort((a, b) => b.date.compareTo(a.date));

  /// [amount] موجب للإضافة وسالب للسحب. السحب ما بينزّل الرصيد تحت الصفر.
  Future<void> contribute(Goal goal, double amount, {String note = ''}) async {
    if (amount == 0) throw const FormatException('أدخل مبلغاً');
    if (amount < 0 && -amount > goal.currentAmount) throw const FormatException('ما فيك تسحب أكثر من الرصيد');
    await finance().updateGoal(Goal(id: goal.id, name: goal.name, targetAmount: goal.targetAmount, currentAmount: goal.currentAmount + amount, deadline: goal.deadline, description: goal.description));
    await _persist([...state, GoalContribution(id: newId(), goalId: goal.id, amount: amount, date: DateTime.now(), note: note.trim())]);
  }

  Future<void> removeForGoal(String goalId) => _persist(state.where((item) => item.goalId != goalId).toList());
}

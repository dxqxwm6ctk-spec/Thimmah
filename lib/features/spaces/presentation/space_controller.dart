import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/settings/settings_controller.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_controller.dart';
import '../data/space_repository.dart';
import '../domain/space_models.dart';

/// اسم تصنيف مصاريف المساحات بـ«المال» — دخل/مصروف حسب الاتجاه، نفس
/// أسلوب `rentIncomeCategoryName`/`rentExpenseCategoryName`.
const spaceExpenseCategoryName = 'مساحات مشتركة';
const spaceSettlementCategoryName = 'تسوية مساحة';

final spaceRepositoryProvider = Provider<SpaceRepository>((ref) => SpaceRepository(ref.watch(sharedPreferencesProvider)));

final spaceControllerProvider = StateNotifierProvider<SpaceController, AsyncValue<List<Space>>>(
  (ref) => SpaceController(ref, ref.watch(spaceRepositoryProvider)),
);

/// ربط سريع حركة «المال» ← مصروف مساحة — شاشة المال تستعمله لتوسم
/// الحركة وتفتح المساحة عند النقر (نفس نمط `rentPaymentByTransactionProvider`).
final spaceTransactionLinksProvider = Provider<Map<String, ({Space space, SpaceExpense expense})>>((ref) {
  final spaces = ref.watch(spaceControllerProvider).valueOrNull ?? const [];
  return {
    for (final space in spaces)
      for (final expense in space.expenses)
        for (final entry in expense.transactionIdByPayer.entries) entry.value: (space: space, expense: expense),
  };
});

class SpaceController extends StateNotifier<AsyncValue<List<Space>>> {
  SpaceController(this._ref, this.repository) : super(const AsyncLoading()) {
    load();
  }

  final Ref _ref;
  final SpaceRepository repository;

  List<Space> get spaces => state.valueOrNull ?? const [];
  Space? byId(String id) => spaces.where((item) => item.id == id).firstOrNull;
  Space? bySharedId(String sharedId) => spaces.where((item) => item.sharedSpaceId == sharedId).firstOrNull;

  Future<void> load() async {
    try {
      final loaded = await repository.load();
      if (!mounted) return;
      state = AsyncData(loaded);
    } catch (error, stack) {
      if (mounted) state = AsyncError(error, stack);
    }
  }

  Future<void> _save(List<Space> next) async {
    await repository.saveAll(next);
    if (mounted) state = AsyncData(next);
  }

  Future<void> _replace(Space space) async => _save([for (final item in spaces) item.id == space.id ? space : item]);

  Space _require(String id) {
    final space = byId(id);
    if (space == null) throw const FormatException('المساحة غير موجودة');
    return space;
  }

  static const _avatarColors = [0xFFE4EFE7, 0xFFF7E6E1, 0xFFE5EBF2, 0xFFF3E9D8, 0xFFEFEBE2];

  SpaceMember _newMember(String name, {bool isGuest = false, bool admin = false, int colorIndex = 0}) => SpaceMember(
    id: newId(),
    name: name.trim(),
    initials: String.fromCharCode(name.trim().runes.first),
    colorValue: _avatarColors[colorIndex % _avatarColors.length],
    role: admin ? SpaceMemberRole.admin : SpaceMemberRole.member,
    isGuest: isGuest,
    joinedAt: DateTime.now(),
  );

  // ── إنشاء وتعديل ────────────────────────────────────────────────

  Future<Space> createSpace({required String name, required SpaceKind kind, required SpaceMode mode, required String meName, List<String> memberNames = const [], List<String> guestNames = const [], DateTime? startDate, DateTime? endDate, double? budget, String? accountId}) async {
    if (name.trim().isEmpty) throw const FormatException('اكتب اسم المساحة');
    var colorIndex = 0;
    final members = <SpaceMember>[_newMember(meName.isEmpty ? 'أنت' : meName, admin: true, colorIndex: colorIndex++)];
    for (final memberName in memberNames) {
      if (memberName.trim().isEmpty) continue;
      members.add(_newMember(memberName, colorIndex: colorIndex++));
    }
    for (final guestName in guestNames) {
      if (guestName.trim().isEmpty) continue;
      members.add(_newMember(guestName, isGuest: true, colorIndex: colorIndex++));
    }
    final space = Space(id: newId(), name: name.trim(), kind: kind, mode: mode, members: members, startDate: startDate, endDate: endDate, budget: budget, accountId: accountId, createdAt: DateTime.now(), updatedAt: DateTime.now());
    await _save([...spaces, space]);
    return space;
  }

  Future<void> updateSpace(Space space) async {
    if (space.name.trim().isEmpty) throw const FormatException('اكتب اسم المساحة');
    await _replace(space.copyWith(name: space.name.trim()));
  }

  Future<void> deleteSpace(String id) async => _save(spaces.where((item) => item.id != id).toList());

  Future<void> archiveSpace(String id) async => _replace(_require(id).copyWith(archived: true));
  Future<void> unarchiveSpace(String id) async => _replace(_require(id).copyWith(archived: false));

  Future<SpaceMember> addMember(String spaceId, String name, {bool isGuest = false}) async {
    final space = _require(spaceId);
    final member = _newMember(name, isGuest: isGuest, colorIndex: space.members.length);
    await _replace(space.copyWith(members: [...space.members, member]));
    return member;
  }

  Future<void> removeMember(String spaceId, String memberId) async {
    final space = _require(spaceId);
    // ما بنحذف العضو لو له مصاريف/حصص فعلية — بنعلّمه غادر فقط، حتى
    // يضل السجل التاريخي مفهوماً (نفس مبدأ `Bill`/`RecurringTransaction`
    // بإيقاف لا حذف).
    final hasHistory = space.expenses.any((expense) => expense.payers.any((p) => p.memberId == memberId) || expense.shares.any((s) => s.memberId == memberId));
    final members = hasHistory
        ? [for (final item in space.members) item.id == memberId ? item.copyWith(leftAt: DateTime.now()) : item]
        : space.members.where((item) => item.id != memberId).toList();
    await _replace(space.copyWith(members: members));
  }

  /// ضيف يُبدَّل بعضو حقيقي بعد ما يقبل الدعوة — يحتفظ بكل تاريخه
  /// (مصاريفه وحصصه) لأن المعرّف المحلي `id` نفسه ما يتغيّر.
  Future<void> convertGuestToMember(String spaceId, String guestMemberId) async {
    final space = _require(spaceId);
    await _replace(space.copyWith(members: [for (final item in space.members) item.id == guestMemberId ? item.copyWith(isGuest: false) : item]));
  }

  Future<void> linkShared(String spaceId, String? sharedSpaceId) async {
    final space = _require(spaceId);
    await _replace(sharedSpaceId == null ? space.copyWith(clearSharedSpace: true) : space.copyWith(sharedSpaceId: sharedSpaceId));
  }

  // ── المصاريف ────────────────────────────────────────────────────

  /// يبني حصصاً بالتساوي على أعضاء معيّنين — مساعد للشاشات (S5 «بالتساوي»).
  static List<ExpenseShare> equalShares(double amount, List<String> memberIds) {
    if (memberIds.isEmpty) return const [];
    final amounts = splitEqually(amount, memberIds.length);
    return [for (var i = 0; i < memberIds.length; i++) ExpenseShare(memberId: memberIds[i], amount: amounts[i])];
  }

  static List<ExpenseShare> sharesByWeight(double amount, Map<String, int> weights) {
    final split = splitByShares(amount, weights);
    return [for (final entry in split.entries) ExpenseShare(memberId: entry.key, amount: entry.value, shares: weights[entry.key] ?? 1)];
  }

  /// يضيف مصروفاً ويسجّل حركة «المال» لكل دافع بمقدار ما دفعه فعلياً —
  /// حصّة الآخرين عليه تبقى ذمّة داخلية بالمساحة فقط (`netBalances`)،
  /// بلا أي تسجيل مالي مستقل لها (نفس سطر S5 الرمادي بالتصميم).
  Future<SpaceExpense> addExpense({
    required String spaceId,
    required String title,
    required double amount,
    required List<ExpensePayer> payers,
    required List<ExpenseShare> shares,
    ExpenseCategory category = ExpenseCategory.other,
    SplitType splitType = SplitType.equal,
    DateTime? date,
    List<ReceiptSplitItem> receiptItems = const [],
    double taxAndServiceAmount = 0,
    bool isGift = false,
    String? accountId,
  }) async {
    if (title.trim().isEmpty) throw const FormatException('اكتب اسم المصروف');
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    final totalPaid = payers.fold(0.0, (sum, item) => sum + item.amount);
    if ((totalPaid - amount).abs() > 0.02) throw const FormatException('مجموع ما دفعه الجميع يجب أن يساوي المبلغ الكلي');
    if (!isGift) {
      final totalShares = shares.fold(0.0, (sum, item) => sum + item.amount);
      if ((totalShares - amount).abs() > 0.02) throw const FormatException('مجموع الحصص يجب أن يساوي المبلغ الكلي');
    }
    final space = _require(spaceId);
    final resolvedAccount = _defaultAccountId(space, accountId);
    final finance = _ref.read(financeControllerProvider.notifier);
    final categoryId = await finance.ensureCategoryId(name: spaceExpenseCategoryName, type: FinanceCategoryType.expense, iconCode: 0xe57f);
    final expenseDate = date ?? DateTime.now();
    final transactionIdByPayer = <String, String>{};
    for (final payer in payers) {
      final member = space.memberById(payer.memberId);
      if (member == null || member.userId != null && member.userId != _selfUserId()) continue;
      // نسجّل حركة «المال» فقط للدافع اللي هو المستخدم الحالي فعلياً —
      // مصاريف الآخرين ضمن نفس المساحة المشتركة ما تلمس حسابات هالجهاز.
      if (!_isSelf(space, member)) continue;
      final transactionId = await finance.addTransaction(amount: payer.amount, type: FinanceTransactionType.expense, categoryId: categoryId, accountId: resolvedAccount, date: expenseDate, note: title.trim());
      transactionIdByPayer[payer.memberId] = transactionId;
    }
    final expense = SpaceExpense(id: newId(), title: title.trim(), amount: amount, date: expenseDate, category: category, payers: payers, shares: shares, splitType: splitType, receiptItems: receiptItems, taxAndServiceAmount: taxAndServiceAmount, isGift: isGift, transactionIdByPayer: transactionIdByPayer, createdAt: DateTime.now(), updatedAt: DateTime.now());
    final fresh = _require(spaceId);
    await _replace(fresh.copyWith(accountId: resolvedAccount, expenses: [expense, ...fresh.expenses]));
    return expense;
  }

  Future<void> deleteExpense(String spaceId, String expenseId) async {
    final space = _require(spaceId);
    final expense = space.expenses.where((item) => item.id == expenseId).firstOrNull;
    if (expense == null) return;
    final finance = _ref.read(financeControllerProvider.notifier);
    for (final transactionId in expense.transactionIdByPayer.values) {
      try {
        await finance.deleteTransaction(transactionId);
      } catch (_) {
        // الحركة ممكن تكون انمحت يدوياً من المال أصلاً — ما نوقف حذف المصروف لهيك.
      }
    }
    final fresh = _require(spaceId);
    await _replace(fresh.copyWith(expenses: [for (final item in fresh.expenses) item.id == expenseId ? item.copyWith(deletedAt: DateTime.now()) : item]));
  }

  // ── الصندوق ─────────────────────────────────────────────────────

  Future<void> addPotEntry({required String spaceId, required String memberId, required PotEntryType type, required double amount, String note = '', DateTime? date, String? accountId}) async {
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    final space = _require(spaceId);
    final member = space.memberById(memberId);
    String? transactionId;
    if (member != null && _isSelf(space, member)) {
      final finance = _ref.read(financeControllerProvider.notifier);
      final resolvedAccount = _defaultAccountId(space, accountId);
      final categoryId = await finance.ensureCategoryId(name: spaceExpenseCategoryName, type: type == PotEntryType.deposit ? FinanceCategoryType.expense : FinanceCategoryType.expense, iconCode: 0xe57f);
      if (type == PotEntryType.deposit) {
        transactionId = await finance.addTransaction(amount: amount, type: FinanceTransactionType.expense, categoryId: categoryId, accountId: resolvedAccount, date: date ?? DateTime.now(), note: 'إيداع صندوق ${space.name}${note.isEmpty ? '' : ' — $note'}');
      } else {
        transactionId = await finance.addTransaction(amount: amount, type: FinanceTransactionType.expense, categoryId: categoryId, accountId: resolvedAccount, date: date ?? DateTime.now(), note: note.isEmpty ? space.name : note);
      }
    }
    final entry = PotEntry(id: newId(), memberId: memberId, type: type, amount: amount, note: note.trim(), date: date ?? DateTime.now(), transactionId: transactionId);
    final fresh = _require(spaceId);
    await _replace(fresh.copyWith(potEntries: [entry, ...fresh.potEntries]));
  }

  // ── التسوية ─────────────────────────────────────────────────────

  /// يسجّل استلام تسوية — دخل عند المستلم فقط (نفس مبدأ الدَّين العادي).
  Future<void> confirmSettlement({required String spaceId, required String fromMemberId, required String toMemberId, required double amount, String? method, String note = '', String? accountId}) async {
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    final space = _require(spaceId);
    final receiver = space.memberById(toMemberId);
    String? transactionId;
    if (receiver != null && _isSelf(space, receiver)) {
      final finance = _ref.read(financeControllerProvider.notifier);
      final resolvedAccount = _defaultAccountId(space, accountId);
      final categoryId = await finance.ensureCategoryId(name: spaceSettlementCategoryName, type: FinanceCategoryType.income, iconCode: 0xe8e1);
      transactionId = await finance.addTransaction(amount: amount, type: FinanceTransactionType.income, categoryId: categoryId, accountId: resolvedAccount, date: DateTime.now(), note: 'تسوية ${space.name}');
    }
    final record = SettlementRecord(id: newId(), fromMemberId: fromMemberId, toMemberId: toMemberId, amount: amount, method: method, note: note.trim(), confirmedAt: DateTime.now(), transactionId: transactionId);
    final fresh = _require(spaceId);
    await _replace(fresh.copyWith(settlements: [record, ...fresh.settlements]));
  }

  // ── فواتير متكرّرة (S9) ─────────────────────────────────────────

  Future<void> addRecurringBill(String spaceId, RecurringBill bill) async {
    final space = _require(spaceId);
    await _replace(space.copyWith(recurringBills: [...space.recurringBills, bill]));
  }

  Future<void> updateRecurringBill(String spaceId, RecurringBill bill) async {
    final space = _require(spaceId);
    await _replace(space.copyWith(recurringBills: [for (final item in space.recurringBills) item.id == bill.id ? bill : item]));
  }

  Future<void> deleteRecurringBill(String spaceId, String billId) async {
    final space = _require(spaceId);
    await _replace(space.copyWith(recurringBills: space.recurringBills.where((item) => item.id != billId).toList()));
  }

  // ── العضو الحالي (المستخدم) ─────────────────────────────────────

  /// المستخدم الحالي محلياً دائماً أول عضو (`members.first`) — نفس
  /// اتفاقية `createSpace`. لا `userId` حقيقي لمساحة محلية بحتة.
  bool _isSelf(Space space, SpaceMember member) => space.members.isNotEmpty && space.members.first.id == member.id;
  String? _selfUserId() => null;

  String _defaultAccountId(Space space, String? accountId) {
    final accounts = _ref.read(financeControllerProvider).valueOrNull?.accounts.where((item) => item.active).toList() ?? const <Account>[];
    if (accounts.isEmpty) throw const FormatException('أضف حساباً في «المال» أولاً حتى يُسجَّل المصروف');
    for (final candidate in [accountId, space.accountId]) {
      if (candidate != null && accounts.any((item) => item.id == candidate)) return candidate;
    }
    return accounts.first.id;
  }

  /// يستورد مساحة من الخادم كنسخة محلية جديدة — يُستدعى عند قبول
  /// دعوة أو أول تحميل لمساحة اشترك فيها المستخدم من جهاز آخر.
  Future<Space> importShared({required String sharedId, required String name, required SpaceKind kind, required SpaceMode mode, DateTime? startDate, DateTime? endDate, double? budget, required List<SpaceMember> members}) async {
    final existing = bySharedId(sharedId);
    if (existing != null) return existing;
    final space = Space(id: newId(), name: name, kind: kind, mode: mode, members: members, startDate: startDate, endDate: endDate, budget: budget, sharedSpaceId: sharedId, createdAt: DateTime.now(), updatedAt: DateTime.now());
    await _save([...spaces, space]);
    return space;
  }
}

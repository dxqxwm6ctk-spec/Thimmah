import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';
import 'space_ui.dart';

/// من دفع؟ (S6) — دافع واحد أو عدّة دافعين بمبالغ مختلفة. شريط باقٍ
/// حيّ يستبدل رسائل الخطأ، وزر «وزّع الباقي بالتساوي» يحلّه بضغطة.
class SpacePayersScreen extends ConsumerStatefulWidget {
  const SpacePayersScreen({super.key, required this.spaceId, required this.total, this.initialSinglePayerId, this.initialMultiPayers});
  final String spaceId;
  final double total;
  final String? initialSinglePayerId;
  final List<ExpensePayer>? initialMultiPayers;
  @override
  ConsumerState<SpacePayersScreen> createState() => _SpacePayersScreenState();
}

class _SpacePayersScreenState extends ConsumerState<SpacePayersScreen> {
  final Map<String, TextEditingController> controllers = {};
  Set<String> activePayers = {};

  @override
  void initState() {
    super.initState();
    final space = ref.read(spaceControllerProvider.notifier).byId(widget.spaceId);
    if (space == null) return;
    for (final member in space.activeMembers) {
      controllers[member.id] = TextEditingController();
    }
    if (widget.initialMultiPayers != null) {
      activePayers = widget.initialMultiPayers!.map((item) => item.memberId).toSet();
      for (final payer in widget.initialMultiPayers!) {
        controllers[payer.memberId]?.text = payer.amount.toStringAsFixed(2);
      }
    } else {
      final payerId = widget.initialSinglePayerId ?? (space.members.isEmpty ? null : space.members.first.id);
      if (payerId != null) {
        activePayers = {payerId};
        controllers[payerId]?.text = widget.total.toStringAsFixed(2);
      }
    }
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double get _sum => activePayers.fold(0.0, (sum, id) => sum + (double.tryParse(controllers[id]?.text.trim().replaceAll(',', '') ?? '') ?? 0));
  double get _remaining => widget.total - _sum;

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final l = AppLocalizations.of(context);
    final space = ref.watch(spaceControllerProvider).valueOrNull?.where((item) => item.id == widget.spaceId).firstOrNull;
    if (space == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l.spaceNotFound)));
    final members = space.activeMembers;
    final fraction = widget.total <= 0 ? 0.0 : (_sum / widget.total).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: Text(l.spaceWhoPaidTitle(spaceAmount(widget.total), spaceCurrency), style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600))),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
              children: [
                SpaceCard(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
                  child: Column(children: [
                    for (final (index, member) in members.indexed)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(border: index < members.length - 1 ? Border(bottom: BorderSide(color: spaceSoftFill(b))) : null),
                        child: Row(children: [
                          SpaceAvatar(member, size: 32, showGuestBadge: false),
                          const SizedBox(width: 12),
                          Expanded(child: Text(space.members.isNotEmpty && space.members.first.id == member.id ? l.rentYou : member.name, style: AppTheme.bodyStyle.copyWith(fontSize: 14))),
                          SizedBox(
                            width: 92,
                            height: 38,
                            child: TextField(
                              controller: controllers[member.id],
                              enabled: activePayers.contains(member.id),
                              onTap: () => setState(() => activePayers.add(member.id)),
                              onChanged: (_) => setState(() {}),
                              textAlign: TextAlign.center,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              style: AppTheme.bodyStyle.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                              decoration: InputDecoration(isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 9), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: activePayers.contains(member.id) ? AppTheme.textPrimaryOn(b) : spacePillBorder(b), width: activePayers.contains(member.id) ? 1.5 : 1))),
                            ),
                          ),
                        ]),
                      ),
                  ]),
                ),
                const SizedBox(height: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ClipRRect(borderRadius: BorderRadius.circular(99), child: SizedBox(height: 8, child: LinearProgressIndicator(value: fraction, backgroundColor: spaceSoftFill(b), valueColor: AlwaysStoppedAnimation(_remaining.abs() < 0.01 ? AppTheme.positiveOn(b) : AppTheme.ink)))),
                  const SizedBox(height: 7),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(l.spaceSumOfTotal(spaceAmount(_sum), spaceAmount(widget.total)), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: spaceSecondaryText(b), fontFeatures: const [FontFeature.tabularFigures()])),
                    if (_remaining.abs() >= 0.01) Text(_remaining > 0 ? l.spaceRemainingAmount(spaceAmount(_remaining)) : l.spaceExcessAmount(spaceAmount(-_remaining)), style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.negativeOn(b))),
                  ]),
                ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
            child: SpacePrimaryButton(
              label: _remaining.abs() >= 0.01 ? l.spaceDistributeRemainingFirst(spaceAmount(_remaining.abs())) : l.spaceDone,
              onPressed: _remaining.abs() < 0.01 && activePayers.isNotEmpty ? () => _confirm(space) : (_remaining > 0.01 ? () => _distributeRemainder(members) : null),
            ),
          ),
        ]),
      ),
    );
  }

  void _distributeRemainder(List<SpaceMember> members) {
    final unpaid = members.where((item) => !activePayers.contains(item.id) || (double.tryParse(controllers[item.id]?.text ?? '') ?? 0) <= 0).toList();
    final target = unpaid.isNotEmpty ? unpaid : members.where((item) => activePayers.contains(item.id)).toList();
    if (target.isEmpty) return;
    final shares = splitEqually(_remaining, target.length);
    setState(() {
      for (var i = 0; i < target.length; i++) {
        final existing = double.tryParse(controllers[target[i].id]?.text.trim() ?? '') ?? 0;
        activePayers.add(target[i].id);
        controllers[target[i].id]?.text = (existing + shares[i]).toStringAsFixed(2);
      }
    });
  }

  void _confirm(Space space) {
    final payers = [for (final id in activePayers) if ((double.tryParse(controllers[id]?.text.trim().replaceAll(',', '') ?? '') ?? 0) > 0) ExpensePayer(memberId: id, amount: double.parse(controllers[id]!.text.trim().replaceAll(',', '')))];
    if (payers.length == 1) {
      context.pop(payers.first.memberId);
    } else {
      context.pop(payers);
    }
  }
}

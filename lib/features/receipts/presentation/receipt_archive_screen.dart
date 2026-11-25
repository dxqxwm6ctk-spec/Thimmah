import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import '../domain/receipt.dart';
import '../../../l10n/app_localizations.dart';
import 'receipt_capture_screen.dart';
import 'receipt_controller.dart';
import 'receipt_viewer_screen.dart';

enum _ArchiveFilter { all, unlinked }

/// شاشة "أرشيف الفواتير" — كل الفواتير المصوّرة، مربوطة أو لا، بشبكة
/// مصغّرات قابلة للتصفية والبحث باسم التاجر.
class ReceiptArchiveScreen extends ConsumerStatefulWidget {
  const ReceiptArchiveScreen({super.key});
  @override
  ConsumerState<ReceiptArchiveScreen> createState() => _ReceiptArchiveScreenState();
}

class _ReceiptArchiveScreenState extends ConsumerState<ReceiptArchiveScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context);

  _ArchiveFilter _filter = _ArchiveFilter.all;
  String _query = '';
  bool _searching = false;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final state = ref.watch(receiptControllerProvider);
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(
        backgroundColor: AppTheme.screenBgOn(brightness),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).maybePop()),
        title: _searching
            ? TextField(autofocus: true, decoration: InputDecoration(hintText: l10n.searchByMerchant, border: InputBorder.none), onChanged: (value) => setState(() => _query = value))
            : Text(l10n.receiptArchive),
        actions: [IconButton(icon: Icon(_searching ? Icons.close : Icons.search), onPressed: () => setState(() { _searching = !_searching; if (!_searching) _query = ''; }))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReceiptCaptureScreen())),
        icon: const Icon(Icons.photo_camera),
        label: Text(l10n.captureAction),
      ),
      body: SafeArea(
        child: state.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: Text(l10n.receiptsLoadFailed)),
          data: (receipts) {
            final filtered = _filtered(receipts);
            return Column(children: [
              Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), child: _summaryCard(brightness, receipts)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(children: [
                  _filterPill(l10n.all, _ArchiveFilter.all, brightness),
                  const SizedBox(width: 8),
                  _filterPill(l10n.unlinkedFilter, _ArchiveFilter.unlinked, brightness),
                ]),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? _emptyState(brightness)
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 3 / 4),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => _receiptTile(context, brightness, filtered[index]),
                      ),
              ),
            ]);
          },
        ),
      ),
    );
  }

  List<Receipt> _filtered(List<Receipt> receipts) {
    var list = receipts;
    if (_filter == _ArchiveFilter.unlinked) list = list.where((item) => item.transactionId == null).toList();
    if (_query.trim().isNotEmpty) {
      final normalized = _query.trim().toLowerCase();
      list = list.where((item) => (item.merchantName ?? '').toLowerCase().contains(normalized)).toList();
    }
    return list;
  }

  Widget _summaryCard(Brightness brightness, List<Receipt> receipts) {
    final now = DateTime.now();
    final thisMonth = receipts.where((item) => item.capturedAt.year == now.year && item.capturedAt.month == now.month).toList();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge), boxShadow: AppTheme.cardShadowOn(brightness)),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(formatDate(now), style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness))),
            const SizedBox(height: 6),
            Text(l10n.receiptsThisMonth('${thisMonth.length}'), style: AppTheme.sectionStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness))),
          ]),
        ),
        Text(formatMoney(0, hide: false), style: AppTheme.figureStyle.copyWith(fontSize: 20, color: AppTheme.heroOnSurfaceOn(brightness))),
      ]),
    );
  }

  Widget _filterPill(String label, _ArchiveFilter value, Brightness brightness) {
    final selected = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.brassOn(brightness) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          border: Border.all(color: AppTheme.brassOn(brightness)),
        ),
        child: Text(label, style: AppTheme.labelStyle.copyWith(color: selected ? (brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface) : AppTheme.brassOn(brightness), fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _receiptTile(BuildContext context, Brightness brightness, Receipt receipt) {
    final unlinked = receipt.transactionId == null;
    return InkWell(
      borderRadius: BorderRadius.circular(AppTheme.radiusCard),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptViewerScreen(receiptId: receipt.id))),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          border: unlinked ? null : Border.all(color: AppTheme.cardBorderOn(brightness)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              unlinked
                  ? DashedRoundedBorder(
                      color: AppTheme.darkBrass,
                      radius: AppTheme.radiusCard,
                      child: ClipRRect(borderRadius: BorderRadius.circular(AppTheme.radiusCard), child: _thumbnail(receipt, brightness)),
                    )
                  : ClipRRect(borderRadius: BorderRadius.circular(AppTheme.radiusCard), child: _thumbnail(receipt, brightness)),
              if (unlinked)
                const Positioned(top: 6, right: 6, child: Icon(Icons.link_off, size: 16, color: Colors.white)),
            ]),
          ),
          const SizedBox(height: 4),
          if (unlinked)
            Text(l10n.unlinkedFilter, style: AppTheme.labelStyle.copyWith(color: AppTheme.brassOn(brightness), fontSize: 11, fontWeight: FontWeight.w700))
          else
            Text(formatDate(receipt.capturedAt), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness))),
        ]),
      ),
    );
  }

  Widget _thumbnail(Receipt receipt, Brightness brightness) {
    final file = File(receipt.imagePath);
    if (!file.existsSync()) return Container(color: AppTheme.cardBorderOn(brightness), child: const Icon(Icons.receipt_long_outlined));
    return Image.file(file, fit: BoxFit.cover);
  }

  Widget _emptyState(Brightness brightness) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.receipt_long_outlined, size: 42, color: AppTheme.iconInactive),
      const SizedBox(height: 8),
      Text(l10n.noReceiptsYet, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(l10n.noReceiptsHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)), textAlign: TextAlign.center),
    ]),
  );
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../features/finance/domain/finance_models.dart';
import '../../features/finance/domain/monthly_report.dart';
import '../../features/people/domain/person.dart';
import 'csv_export.dart';
import 'pdf_report_builder.dart';

final exportServiceProvider = Provider<ExportService>((ref) => ExportService());

/// يجمع بناء الملف (CSV نصي أو PDF عبر [PdfReportBuilder]) ومشاركته —
/// نفس نمط `LocalBackupService.exportData`: `Share.shareXFiles` بلا
/// كتابة ملف دائم على القرص، حتى المستخدم يختار وجهة الحفظ بنفسه.
class ExportService {
  Future<void> shareCsv(String contents, String fileName) => Share.shareXFiles([
    XFile.fromData(Uint8List.fromList(utf8.encode(contents)), name: fileName, mimeType: 'text/csv'),
  ]);

  Future<void> shareTransactionsCsv(FinanceSnapshot finance) => shareCsv(buildTransactionsCsv(finance), 'thimmah-transactions.csv');
  Future<void> shareAccountStatementCsv(FinanceSnapshot finance, String accountId, String accountName) => shareCsv(buildAccountStatementCsv(finance, accountId), 'thimmah-account-$accountName.csv');
  Future<void> shareDebtStatementCsv(List<Person> people) => shareCsv(buildDebtStatementCsv(people), 'thimmah-debts.csv');

  Future<void> _sharePdf(pw.Document document, String fileName) async {
    final bytes = await document.save();
    await Share.shareXFiles([XFile.fromData(bytes, name: fileName, mimeType: 'application/pdf')]);
  }

  Future<void> shareMonthlyReportPdf(FinanceSnapshot finance, MonthlyReport report) async {
    final builder = await PdfReportBuilder.load();
    final document = await builder.buildMonthlyReport(finance, report);
    await _sharePdf(document, 'thimmah-report-${report.month.year}-${report.month.month.toString().padLeft(2, '0')}.pdf');
  }

  Future<void> shareDebtStatementPdf(List<Person> people) async {
    final builder = await PdfReportBuilder.load();
    final document = await builder.buildDebtStatement(people);
    await _sharePdf(document, 'thimmah-debts.pdf');
  }

  Future<void> shareAccountStatementPdf(FinanceSnapshot finance, Account account) async {
    final builder = await PdfReportBuilder.load();
    final document = await builder.buildAccountStatement(finance, account);
    await _sharePdf(document, 'thimmah-account-${account.name}.pdf');
  }

  Future<void> shareTransactionReportPdf(FinanceSnapshot finance, {DateTime? from, DateTime? to}) async {
    final builder = await PdfReportBuilder.load();
    final document = await builder.buildTransactionReport(finance, from: from, to: to);
    await _sharePdf(document, 'thimmah-transactions.pdf');
  }
}

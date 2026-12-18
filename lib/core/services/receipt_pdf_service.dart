import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/models/issuance_record.dart';
import '../../domain/models/marathon_report.dart';
import '../../domain/models/settlement_payment.dart';
import '../constants/enums.dart';
import '../utils/formatters.dart';

class ReceiptPdfService {
  Future<Uint8List> issuanceSlip(IssuanceRecord record) {
    return _save(
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'ISKCON Jīvadayā - Book Issuance Challan',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            'ISSUED - UNPAID',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.red),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Slip: ${record.id}'),
          pw.Text('Date: ${formatDateTime(record.issuedAt)}'),
          pw.Text('Devotee: ${record.devoteeName}'),
          pw.Text('Phone: ${record.devoteePhone}'),
          pw.Text('Issued by: ${record.issuedByCoordinatorName}'),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: const ['Title', 'Language', 'Qty', 'Rate', 'Amount'],
            data: [
              for (final line in record.items)
                [
                  line.title,
                  line.language ?? '-',
                  '${line.qtyIssued}',
                  inrPdf(line.unitSellingPrice),
                  inrPdf(line.qtyIssued * line.unitSellingPrice),
                ],
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Total payable: ${inrPdf(record.netPayable)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Future<Uint8List> acknowledgment({
    required SettlementPayment payment,
    required IssuanceRecord issuance,
  }) {
    final stamp = payment.balanceAfterPayment <= 0.009
        ? 'CLEARED / SETTLED'
        : 'PARTIALLY PAID';
    return _save(
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'ISKCON Jīvadayā - Payment Acknowledgment Receipt',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(payment.receiptNumber, style: pw.TextStyle(fontSize: 13)),
          pw.Text(
            stamp,
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Issuance: ${issuance.id}'),
          pw.Text('Devotee: ${payment.devoteeName}'),
          pw.Text('Phone: ${payment.devoteePhone}'),
          pw.Text('Mode: ${paymentModeLabel(payment.paymentMode)}'),
          if (payment.transactionRef != null) pw.Text('Ref: ${payment.transactionRef}'),
          pw.SizedBox(height: 8),
          if (payment.returnedItemsSnapshot.isNotEmpty)
            pw.Text(
              'Returned this visit: ${payment.returnedItemsSnapshot.map((line) => '${line.title} x${line.qty}').join(', ')}',
            ),
          pw.SizedBox(height: 8),
          pw.Text('Gross issued: ${inrPdf(payment.grossAmount)}'),
          pw.Text('Less returns: ${inrPdf(payment.returnedValue)}'),
          pw.Text('Net payable: ${inrPdf(payment.netPayable)}'),
          pw.Text('Previous paid: ${inrPdf(payment.previousPaidTotal)}'),
          pw.Text('Paid today: ${inrPdf(payment.amountPaid)}'),
          pw.Text(
            'Balance due: ${inrPdf(payment.balanceAfterPayment)}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Collected by: ${payment.collectedByCoordinatorName}'),
          pw.Text(formatDateTime(payment.paidAt)),
        ],
      ),
    );
  }

  Future<Uint8List> marathonReport(MarathonReport report, DateTime from, DateTime to) {
    return _save(
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'ISKCON Jīvadayā - Marathon Report',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text('${formatDate(from)} to ${formatDate(to)}'),
          pw.SizedBox(height: 8),
          pw.Text('Net books: ${report.netBooks}'),
          pw.Text('Laxmi collected: ${inrPdf(report.laxmiCollected)}'),
          pw.Text('Pending credit: ${inrPdf(report.pendingCredit)}'),
          pw.Text('Gifts: ${report.giftCount}'),
          pw.SizedBox(height: 8),
          pw.Text('Language-wise distribution', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.TableHelper.fromTextArray(
            headers: const ['Language', 'Books', 'Value'],
            data: [
              for (final row in report.languages)
                [row.language, '${row.books}', inrPdf(row.value)],
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Text('BBT sizes', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          for (final size in BookSize.values)
            pw.Text('${bookSizeLabel(size)}: ${report.sizeCounts[size] ?? 0}'),
          pw.SizedBox(height: 8),
          pw.Text('Top distributors', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          for (final row in report.leaderboard.take(10))
            pw.Text('${row.devotee.fullName}: ${row.netBooks} books, ${inrPdf(row.value)}'),
          pw.SizedBox(height: 8),
          pw.Text('Pending credit', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          for (final devotee in report.defaulters)
            pw.Text('${devotee.fullName}: ${inrPdf(devotee.currentPendingDue)}'),
        ],
      ),
    );
  }

  Future<Uint8List> _save(pw.Widget body) async {
    pw.ThemeData? theme;
    try {
      theme = pw.ThemeData.withFont(
        base: await PdfGoogleFonts.notoSansRegular(),
        bold: await PdfGoogleFonts.notoSansBold(),
      );
    } catch (_) {
      // Fall back to the built-in PDF font when offline (e.g., in tests).
    }
    final doc = pw.Document(theme: theme);
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [body],
      ),
    );
    return doc.save();
  }
}

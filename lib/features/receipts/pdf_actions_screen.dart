import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../core/services/file_share_service.dart';
import '../../core/services/receipt_pdf_service.dart';
import '../../data/providers/store_provider.dart';
import '../../domain/models/issuance_record.dart';
import '../../domain/models/settlement_payment.dart';

class PdfActionsScreen extends StatefulWidget {
  const PdfActionsScreen({
    super.key,
    required this.title,
    required this.filename,
    required this.shareText,
    required this.loadPdf,
  });

  final String title;
  final String filename;
  final String shareText;
  final Future<Uint8List> Function() loadPdf;

  @override
  State<PdfActionsScreen> createState() => _PdfActionsScreenState();
}

class _PdfActionsScreenState extends State<PdfActionsScreen> {
  late final Future<Uint8List> _pdf = widget.loadPdf();
  final _files = FileShareService();

  Future<void> _download(Uint8List bytes) async {
    final path = await _files.download(filename: widget.filename, bytes: bytes);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved $path')));
  }

  Future<void> _forward(Uint8List bytes) async {
    await _files.forward(
      filename: widget.filename,
      bytes: bytes,
      text: widget.shareText,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<Uint8List>(
        future: _pdf,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final bytes = snapshot.data!;
          return Column(
            children: [
              Expanded(
                child: PdfPreview(
                  build: (_) => bytes,
                  canChangeOrientation: false,
                  canChangePageFormat: false,
                  allowPrinting: false,
                  allowSharing: false,
                  pdfFileName: widget.filename,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _download(bytes),
                      icon: const Icon(Icons.download),
                      label: const Text('Download PDF'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _forward(bytes),
                      icon: const Icon(Icons.share),
                      label: const Text('Forward to Devotee'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> openIssuanceSlip(BuildContext context, String issuanceId) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _IssuanceSlipPage(issuanceId: issuanceId),
    ),
  );
}

class _IssuanceSlipPage extends ConsumerWidget {
  const _IssuanceSlipPage({required this.issuanceId});

  final String issuanceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(storeProvider.select((data) => data.issuances));
    IssuanceRecord? record;
    for (final row in records) {
      if (row.id == issuanceId) record = row;
    }
    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Issuance Slip')),
        body: const Center(child: Text('Issuance not found.')),
      );
    }
    final slip = record;
    return PdfActionsScreen(
      title: 'Issuance Slip',
      filename: '${slip.id}.pdf',
      shareText:
          'Issuance slip ${slip.id} for ${slip.devoteeName} (${slip.devoteePhone}). ISKCON Jeevadaya Department.',
      loadPdf: () => ReceiptPdfService().issuanceSlip(slip),
    );
  }
}

Future<void> openAcknowledgment(BuildContext context, String receiptNumber) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _AckPage(receiptNumber: receiptNumber),
    ),
  );
}

class _AckPage extends ConsumerWidget {
  const _AckPage({required this.receiptNumber});

  final String receiptNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(storeProvider);
    SettlementPayment? payment;
    for (final row in data.payments) {
      if (row.receiptNumber == receiptNumber) payment = row;
    }
    if (payment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Acknowledgment Receipt')),
        body: const Center(child: Text('Receipt not found.')),
      );
    }
    IssuanceRecord? issuance;
    for (final row in data.issuances) {
      if (row.id == payment.issuanceId) issuance = row;
    }
    if (issuance == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Acknowledgment Receipt')),
        body: const Center(child: Text('Issuance not found.')),
      );
    }
    final savedPayment = payment;
    final savedIssuance = issuance;
    return PdfActionsScreen(
      title: savedPayment.receiptNumber,
      filename: '${savedPayment.receiptNumber}.pdf',
      shareText:
          '${savedPayment.receiptNumber} for ${savedPayment.devoteeName} (${savedPayment.devoteePhone}). ISKCON Jeevadaya Department.',
      loadPdf: () => ReceiptPdfService().acknowledgment(
        payment: savedPayment,
        issuance: savedIssuance,
      ),
    );
  }
}

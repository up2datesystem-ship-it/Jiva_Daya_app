import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/services/file_share_service.dart';
import '../../core/services/receipt_pdf_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../receipts/pdf_actions_screen.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTime _from = DateTime(2026, 1, 1);
  DateTime _to = DateTime.now();

  Future<void> _pick(bool from) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: from ? _from : _to,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (from) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final report =
        ref.watch(reportRepositoryProvider).report(from: _from, to: _to);
    final colors = context.jColors;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: () => _pick(true),
              icon: const Icon(Icons.calendar_today_outlined, size: 16),
              label: Text('From ${formatDate(_from)}'),
            ),
            OutlinedButton.icon(
              onPressed: () => _pick(false),
              icon: const Icon(Icons.calendar_today_outlined, size: 16),
              label: Text('To ${formatDate(_to)}'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 720 ? 4 : 2;
            const spacing = 12.0;
            final cardWidth =
                (constraints.maxWidth - spacing * (cols - 1)) / cols;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: cardWidth,
                  child: MetricCard(
                    label: 'Net books',
                    value: '${report.netBooks}',
                    icon: Icons.menu_book_rounded,
                    iconBg: colors.infoBg,
                    iconFg: colors.infoFg,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: MetricCard(
                    label: 'Laxmi collected',
                    value: inr(report.laxmiCollected),
                    icon: Icons.currency_rupee_rounded,
                    iconBg: colors.successBg,
                    iconFg: colors.successFg,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: MetricCard(
                    label: 'Pending credit',
                    value: inr(report.pendingCredit),
                    icon: Icons.schedule_rounded,
                    iconBg: colors.warningBg,
                    iconFg: colors.warningFg,
                  ),
                ),
                SizedBox(
                  width: cardWidth,
                  child: MetricCard(
                    label: 'Gifts',
                    value: '${report.giftCount}',
                    icon: Icons.card_giftcard_rounded,
                    iconBg: colors.warmCream,
                    iconFg: colors.ink,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Language-wise distribution'),
        const SizedBox(height: 8),
        Card(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Language')),
                DataColumn(label: Text('Books'), numeric: true),
                DataColumn(label: Text('Value'), numeric: true),
              ],
              rows: [
                for (final row in report.languages)
                  DataRow(
                    cells: [
                      DataCell(Text(row.language)),
                      DataCell(CurrencyText('${row.books}')),
                      DataCell(CurrencyText(inr(row.value))),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'BBT book sizes'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(
              children: [
                for (final size in BookSize.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(bookSizeLabel(size))),
                        CurrencyText(
                          '${report.sizeCounts[size] ?? 0}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Top distributors'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Column(
              children: [
                for (final row in report.leaderboard.take(10))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            row.devotee.fullName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        CurrencyText(
                          '${row.netBooks} · ${inr(row.value)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: colors.infoFg,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const SectionHeader(title: 'Pending credit'),
        const SizedBox(height: 8),
        if (report.defaulters.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No pending credit.',
                style: TextStyle(color: colors.mutedInk),
              ),
            ),
          )
        else
          for (final devotee in report.defaulters) ...[
            Card(
              child: ListTile(
                title: Text(
                  devotee.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(devotee.phoneNumber),
                trailing: StatusBadge(
                  label: inr(devotee.currentPendingDue),
                  tone: BadgeTone.warning,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PdfActionsScreen(
                        title: 'Marathon report',
                        filename: 'marathon-report.pdf',
                        shareText: 'ISKCON Jiva Daya marathon report',
                        loadPdf: () => ReceiptPdfService()
                            .marathonReport(report, _from, _to),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Export PDF Report'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final csv = ref
                      .read(reportRepositoryProvider)
                      .reportCsv(from: _from, to: _to);
                  final path = await FileShareService().download(
                    filename: 'marathon-report.csv',
                    bytes: Uint8List.fromList(utf8.encode(csv)),
                    mimeType: 'text/csv',
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Saved $path')),
                  );
                },
                icon: const Icon(Icons.table_chart_outlined),
                label: const Text('Export CSV'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

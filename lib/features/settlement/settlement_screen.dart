import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../../domain/jeevadaya_exception.dart';
import '../../domain/models/issuance_record.dart';
import '../receipts/pdf_actions_screen.dart';

class SettlementScreen extends ConsumerStatefulWidget {
  const SettlementScreen({super.key});

  @override
  ConsumerState<SettlementScreen> createState() => _SettlementScreenState();
}

class _SettlementScreenState extends ConsumerState<SettlementScreen> {
  String? _devoteeId;
  String? _issuanceId;
  final Map<String, int> _returns = {};
  final _amount = TextEditingController();
  final _ref = TextEditingController();
  PaymentMode _mode = PaymentMode.cash;
  String? _requestId;
  bool _submitting = false;

  @override
  void dispose() {
    _amount.dispose();
    _ref.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(storeProvider);
    final colors = context.jColors;
    final openByDevotee = <String, List<IssuanceRecord>>{};
    for (final issuance in data.issuances) {
      if (issuance.status == IssuanceStatus.settled) continue;
      openByDevotee.putIfAbsent(issuance.devoteeId, () => []).add(issuance);
    }
    if (openByDevotee.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 48, color: colors.successFg),
            const SizedBox(height: 10),
            Text(
              'All issuances are settled.',
              style: TextStyle(color: colors.mutedInk, fontSize: 15),
            ),
          ],
        ),
      );
    }
    _devoteeId ??= openByDevotee.keys.first;
    if (!openByDevotee.containsKey(_devoteeId)) {
      _devoteeId = openByDevotee.keys.first;
    }
    final open = openByDevotee[_devoteeId]!;
    _issuanceId ??= open.first.id;
    if (!open.any((row) => row.id == _issuanceId)) {
      _issuanceId = open.first.id;
    }
    final issuance = open.firstWhere((row) => row.id == _issuanceId);

    final quoted = ref.read(issuanceRepositoryProvider).previewSettlement(
          issuanceId: issuance.id,
          returnedQty: _returns,
          amountPaid: 0,
        );
    final amount = double.tryParse(_amount.text) ?? 0;
    final preview = ref.read(issuanceRepositoryProvider).previewSettlement(
          issuanceId: issuance.id,
          returnedQty: _returns,
          amountPaid: amount,
        );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        key: ValueKey('devotee-$_devoteeId'),
                        value: _devoteeId,
                        decoration: const InputDecoration(
                          labelText: 'Devotee',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        items: [
                          for (final id in openByDevotee.keys)
                            DropdownMenuItem(
                              value: id,
                              child: Text(
                                data.devotees
                                    .where((row) => row.id == id)
                                    .map((row) => row.fullName)
                                    .firstOrNull ??
                                    openByDevotee[id]!.first.devoteeName,
                              ),
                            ),
                        ],
                        onChanged: (value) => setState(() {
                          _devoteeId = value;
                          _issuanceId = null;
                          _returns.clear();
                        }),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        key: ValueKey('issue-$_issuanceId'),
                        value: _issuanceId,
                        decoration: const InputDecoration(
                          labelText: 'Issuance',
                          prefixIcon: Icon(Icons.receipt_outlined),
                        ),
                        items: [
                          for (final row in open)
                            DropdownMenuItem(
                              value: row.id,
                              child: Text(
                                '${row.id} · due ${inr(row.remainingBalance)}',
                              ),
                            ),
                        ],
                        onChanged: (value) => setState(() {
                          _issuanceId = value;
                          _returns.clear();
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Unsold returns (optional)'),
              const SizedBox(height: 8),
              for (final line in issuance.items)
                if (line.qtyIssued - line.qtyReturned > 0) ...[
                  _ReturnStepperCard(
                    title: line.title,
                    maxReturn: line.qtyIssued - line.qtyReturned,
                    unitPrice: line.unitSellingPrice,
                    qty: _returns[line.itemId] ?? 0,
                    onChanged: (val) =>
                        setState(() => _returns[line.itemId] = val),
                  ),
                  const SizedBox(height: 8),
                ],
              const SizedBox(height: 12),
              const SectionHeader(title: 'Payment entry'),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _amount,
                              decoration: const InputDecoration(
                                labelText: 'Amount paid',
                                prefixText: '₹ ',
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton.tonal(
                            onPressed: quoted.isValid
                                ? () => setState(
                                      () => _amount.text =
                                          quoted.remainingBalance
                                              .toStringAsFixed(2),
                                    )
                                : null,
                            child: const Text('Full balance'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final mode in PaymentMode.values)
                            ChoiceChip(
                              label: Text(paymentModeLabel(mode)),
                              selected: _mode == mode,
                              onSelected: (_) => setState(() => _mode = mode),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _ref,
                        decoration: const InputDecoration(
                          labelText: 'UPI ref / remark (optional)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const SectionHeader(title: 'Financial breakdown'),
              const SizedBox(height: 8),
              if (!preview.isValid)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.dangerBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      preview.error!,
                      style: TextStyle(
                        color: colors.dangerFg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              else
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.warmCream,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _BreakdownRow('Gross issued', inr(issuance.grossAmount)),
                        _BreakdownRow(
                          'Less returns',
                          '-${inr(preview.returnedValue)}',
                          valueColor: colors.dangerFg,
                        ),
                        _BreakdownRow('Net payable', inr(preview.netPayable)),
                        _BreakdownRow(
                          'Previous paid',
                          inr(preview.previousPaid),
                        ),
                        _BreakdownRow(
                          'Paid today',
                          inr(amount),
                          valueColor: colors.successFg,
                        ),
                        const Divider(height: 20),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Balance after payment',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            CurrencyText(
                              inr(preview.remainingBalance),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: preview.remainingBalance == 0
                                  ? 'CLEARED'
                                  : 'PARTIAL',
                              tone: preview.remainingBalance == 0
                                  ? BadgeTone.success
                                  : BadgeTone.warning,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.cardBg,
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: preview.isValid && !_submitting
                      ? () => _confirm(issuance.id)
                      : null,
                  child: Text(_submitting ? 'Settling...' : 'Confirm settlement'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirm(String issuanceId) async {
    if (_submitting) return;
    final session = ref.read(storeProvider).session;
    if (session == null) return;
    setState(() => _submitting = true);
    // Same id on retry after a timeout, so the server does not record the payment twice.
    _requestId ??= '$issuanceId-${DateTime.now().microsecondsSinceEpoch}';
    try {
      final payment = await ref.read(storeProvider.notifier).settleAsync(
            issuanceId: issuanceId,
            coordinatorName: session.name,
            returnedQty: _returns,
            amountPaid: double.tryParse(_amount.text) ?? 0,
            paymentMode: _mode,
            transactionRef: _ref.text,
            requestId: _requestId,
          );
      _requestId = null;
      if (!mounted) return;
      setState(() {
        _amount.clear();
        _ref.clear();
        _returns.clear();
      });
      openAcknowledgment(context, payment.receiptNumber);
    } on JeevadayaException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _ReturnStepperCard extends StatelessWidget {
  const _ReturnStepperCard({
    required this.title,
    required this.maxReturn,
    required this.unitPrice,
    required this.qty,
    required this.onChanged,
  });

  final String title;
  final int maxReturn;
  final double unitPrice;
  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Issued remaining: $maxReturn · Return value -${inr(qty * unitPrice)}',
                    style: TextStyle(fontSize: 12, color: colors.mutedInk),
                  ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.warmCream,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: qty <= 0 ? null : () => onChanged(qty - 1),
                    icon: const Icon(Icons.remove, size: 18),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: CurrencyText(
                      '$qty',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed:
                        qty >= maxReturn ? null : () => onChanged(qty + 1),
                    icon: const Icon(Icons.add, size: 18),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: colors.mutedInk)),
          ),
          CurrencyText(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: valueColor ?? colors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

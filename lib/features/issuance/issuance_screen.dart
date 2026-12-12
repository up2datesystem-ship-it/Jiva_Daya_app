import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../../domain/jeevadaya_exception.dart';
import '../../domain/models/cart_line.dart';
import '../../domain/models/catalog_item.dart';
import '../../domain/models/devotee.dart';
import '../devotees/devotees_screen.dart';
import '../receipts/pdf_actions_screen.dart';

class IssuanceScreen extends ConsumerStatefulWidget {
  const IssuanceScreen({super.key});

  @override
  ConsumerState<IssuanceScreen> createState() => _IssuanceScreenState();
}

class _IssuanceScreenState extends ConsumerState<IssuanceScreen> {
  String? _devoteeId;
  final Map<String, int> _qty = {};
  final _search = TextEditingController();
  ItemCategory? _category;
  String? _language;
  bool _submitting = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(storeProvider);
    final devotees = data.devotees;
    final colors = context.jColors;
    if (devotees.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.people_outline, size: 48, color: colors.mutedInk),
              const SizedBox(height: 12),
              Text(
                'No devotees added yet.',
                style: TextStyle(color: colors.mutedInk, fontSize: 15),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _addPerson,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add person'),
              ),
            ],
          ),
        ),
      );
    }
    if (_devoteeId == null || !devotees.any((row) => row.id == _devoteeId)) {
      _devoteeId = devotees.first.id;
    }
    final devotee = devotees.firstWhere((row) => row.id == _devoteeId);
    final blocked = devotee.isBlacklisted;

    final query = _search.text.trim().toLowerCase();
    final filteredItems = data.items.where((item) {
      if (_category != null && item.category != _category) return false;
      if (_language != null) {
        if (item.category != ItemCategory.book || item.language != _language) {
          return false;
        }
      }
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          (item.language ?? '').toLowerCase().contains(query);
    }).toList();

    final lines = [
      for (final entry in _qty.entries)
        if (entry.value > 0) CartLine(itemId: entry.key, qty: entry.value),
    ];
    var total = 0.0;
    var itemCount = 0;
    for (final line in lines) {
      final item = data.items.firstWhere((row) => row.id == line.itemId);
      total += line.qty * item.sellingPrice;
      itemCount += line.qty;
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Select Devotee',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: colors.mutedInk,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            onPressed: _addPerson,
                            icon: const Icon(Icons.person_add_alt_1, size: 16),
                            label: const Text('Add person'),
                          ),
                          const SizedBox(width: 6),
                          StatusBadge(
                            label: 'Due ${inr(devotee.currentPendingDue)}',
                            tone: devotee.currentPendingDue > 0
                                ? BadgeTone.warning
                                : BadgeTone.success,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        key: ValueKey('issuance-devotee-$_devoteeId'),
                        value: _devoteeId,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        items: [
                          for (final row in devotees)
                            DropdownMenuItem(
                              value: row.id,
                              child: Text(
                                '${row.fullName} · ${row.phoneNumber}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) =>
                            setState(() => _devoteeId = value),
                      ),
                    ],
                  ),
                ),
              ),
              if (blocked) ...[
                const SizedBox(height: 10),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.dangerBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.dangerFg.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.block, color: colors.dangerFg),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${devotee.fullName} is blacklisted. ${devotee.blacklistReason ?? ''}',
                            style: TextStyle(
                              color: colors.dangerFg,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _search,
                decoration: const InputDecoration(
                  hintText: 'Search books or gifts...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Books'),
                      selected: _category == ItemCategory.book,
                      onSelected: (_) =>
                          setState(() => _category = ItemCategory.book),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Gifts'),
                      selected: _category == ItemCategory.gift,
                      onSelected: (_) => setState(() {
                        _category = ItemCategory.gift;
                        _language = null;
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final language in const [
                      null,
                      'Kannada',
                      'English',
                      'Hindi',
                      'Marathi',
                      'Telugu',
                    ]) ...[
                      ChoiceChip(
                        label: Text(language ?? 'All languages'),
                        selected: _language == language,
                        onSelected: (_) => setState(() {
                          _language = language;
                          if (language != null && _category == ItemCategory.gift) {
                            _category = null;
                          }
                        }),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: filteredItems.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = filteredItems[index];
              return _ItemQtyCard(
                item: item,
                qty: _qty[item.id] ?? 0,
                onChanged: blocked
                    ? null
                    : (qty) => setState(() => _qty[item.id] = qty),
              );
            },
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$itemCount ${itemCount == 1 ? 'item' : 'items'} selected',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.mutedInk,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        CurrencyText(
                          'Total ${inr(total)}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: blocked || lines.isEmpty || _submitting
                        ? null
                        : () => _review(devotee, lines),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(_submitting ? 'Issuing...' : 'Review & Issue'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addPerson() async {
    final created = await showDevoteeEditor(context, ref);
    if (created != null && mounted) {
      setState(() => _devoteeId = created.id);
    }
  }

  Future<void> _review(Devotee devotee, List<CartLine> lines) async {
    final store = ref.read(storeProvider);
    final items = store.items;
    final issuedByCtrl = TextEditingController(text: store.session?.name ?? '');
    final confirmed = await showDialog<String?>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Review issuance voucher'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${devotee.fullName} · ${devotee.phoneNumber}'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: issuedByCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Issued by',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final line in lines)
                    Builder(
                      builder: (context) {
                        final item = items.firstWhere((row) => row.id == line.itemId);
                        final amount = line.qty * item.sellingPrice;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            '${item.title} · ${line.qty} · ${inr(amount)}',
                          ),
                        );
                      },
                    ),
                  Text(
                    'Total ${inr(lines.fold<double>(0, (sum, line) {
                      final item = items.firstWhere((row) => row.id == line.itemId);
                      return sum + line.qty * item.sellingPrice;
                    }))}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, issuedByCtrl.text.trim()),
              child: const Text('Confirm issuance'),
            ),
          ],
        );
      },
    );
    final issuedBy = confirmed;
    issuedByCtrl.dispose();
    if (issuedBy != null && mounted) {
      _confirm(devotee, lines, issuedBy);
    }
  }

  Future<void> _confirm(
    Devotee devotee,
    List<CartLine> lines,
    String issuedBy,
  ) async {
    if (_submitting) return;
    final session = ref.read(storeProvider).session;
    if (session == null) return;
    setState(() => _submitting = true);
    try {
      final record = await ref.read(storeProvider.notifier).issueAsync(
            devoteeId: devotee.id,
            coordinatorName: issuedBy.isNotEmpty ? issuedBy : session.name,
            lines: lines,
          );
      if (!mounted) return;
      setState(() => _qty.clear());
      openIssuanceSlip(context, record.id);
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

class _ItemQtyCard extends StatelessWidget {
  const _ItemQtyCard({
    required this.item,
    required this.qty,
    required this.onChanged,
  });

  final CatalogItem item;
  final int qty;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.jColors;
    final over = qty > item.availableStock;
    final low = item.availableStock <= item.lowStockThreshold;
    final meta = [
      if (item.language != null) item.language!,
      if (item.bookSize != null) bookSizeLabel(item.bookSize!),
      if (item.category == ItemCategory.gift) 'Gift',
      'Stock: ${item.availableStock}',
    ].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    meta,
                    style: TextStyle(
                      fontSize: 12,
                      color: over
                          ? colors.dangerFg
                          : low
                              ? colors.warningFg
                              : colors.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      CurrencyText(
                        inr(item.sellingPrice),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      if (over) ...[
                        const SizedBox(width: 8),
                        const StatusBadge(
                          label: 'Above stock',
                          tone: BadgeTone.danger,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (qty == 0)
              OutlinedButton.icon(
                onPressed: onChanged == null ? null : () => onChanged!(1),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add'),
              )
            else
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
                      onPressed:
                          onChanged == null ? null : () => onChanged!(qty - 1),
                      icon: const Icon(Icons.remove, size: 18),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: CurrencyText(
                        '$qty',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed:
                          onChanged == null ? null : () => onChanged!(qty + 1),
                      icon: Icon(
                        Icons.add,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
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

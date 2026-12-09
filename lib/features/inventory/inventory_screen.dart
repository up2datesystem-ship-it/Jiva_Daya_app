import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/ui_kit.dart';
import '../../data/providers/store_provider.dart';
import '../../domain/jeevadaya_exception.dart';
import '../../domain/models/catalog_item.dart';
import '../../domain/models/stock_order.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  final _search = TextEditingController();
  ItemCategory? _category;
  String? _language;

  @override
  void dispose() {
    _tabs.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(storeProvider);
    final isAdmin = data.session?.role == UserRole.admin;
    final query = _search.text.trim().toLowerCase();
    final items = data.items.where((item) {
      if (_category != null && item.category != _category) return false;
      if (_language != null && item.language != _language) return false;
      if (query.isEmpty) return true;
      return item.title.toLowerCase().contains(query) ||
          (item.language ?? '').toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Live Stock'),
            Tab(text: 'Purchase Orders'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _StockTab(
                items: items,
                isAdmin: isAdmin,
                search: _search,
                category: _category,
                language: _language,
                onSearch: () => setState(() {}),
                onCategory: (value) => setState(() => _category = value),
                onLanguage: (value) => setState(() => _language = value),
                onAdd: isAdmin ? () => _addItem(context) : null,
                onEdit: isAdmin ? (item) => _editItem(context, item) : null,
              ),
              _OrdersTab(
                orders: data.orders,
                isAdmin: isAdmin,
                onPlace: isAdmin ? () => _placeOrder(context, data.items) : null,
                onReceive: isAdmin
                    ? (id) async {
                        try {
                          await ref
                              .read(storeProvider.notifier)
                              .receiveOrderAsync(id);
                        } on JeevadayaException catch (error) {
                          if (context.mounted) _message(context, error.message);
                        }
                      }
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addItem(BuildContext context) async {
    final draft = await showDialog<_ItemDraft>(
      context: context,
      builder: (_) => const _ItemDialog(),
    );
    if (draft == null || !context.mounted) return;
    try {
      await ref.read(storeProvider.notifier).createItemAsync(
            title: draft.title,
            category: draft.category,
            language: draft.language,
            bookSize: draft.bookSize,
            costPrice: draft.costPrice,
            sellingPrice: draft.sellingPrice,
            availableStock: draft.stock,
          );
    } on JeevadayaException catch (error) {
      if (context.mounted) _message(context, error.message);
    }
  }

  Future<void> _editItem(BuildContext context, CatalogItem item) async {
    final draft = await showDialog<_PriceDraft>(
      context: context,
      builder: (_) => _PriceDialog(item: item),
    );
    if (draft == null || !context.mounted) return;
    try {
      await ref.read(storeProvider.notifier).updateStockAndPriceAsync(
            itemId: item.id,
            availableStock: draft.stock,
            costPrice: draft.costPrice,
            sellingPrice: draft.sellingPrice,
          );
    } on JeevadayaException catch (error) {
      if (context.mounted) _message(context, error.message);
    }
  }

  Future<void> _placeOrder(BuildContext context, List<CatalogItem> items) async {
    final order = await showDialog<_OrderDraft>(
      context: context,
      builder: (_) => _OrderDialog(items: items),
    );
    if (order == null || !context.mounted) return;
    try {
      await ref.read(storeProvider.notifier).placeOrderAsync(
            supplierName: order.supplier,
            items: order.lines,
          );
    } on JeevadayaException catch (error) {
      if (context.mounted) _message(context, error.message);
    }
  }
}

void _message(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

class _StockTab extends StatelessWidget {
  const _StockTab({
    required this.items,
    required this.isAdmin,
    required this.search,
    required this.category,
    required this.language,
    required this.onSearch,
    required this.onCategory,
    required this.onLanguage,
    required this.onAdd,
    required this.onEdit,
  });

  final List<CatalogItem> items;
  final bool isAdmin;
  final TextEditingController search;
  final ItemCategory? category;
  final String? language;
  final VoidCallback onSearch;
  final ValueChanged<ItemCategory?> onCategory;
  final ValueChanged<String?> onLanguage;
  final VoidCallback? onAdd;
  final ValueChanged<CatalogItem>? onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 240,
                child: TextField(
                  controller: search,
                  decoration: const InputDecoration(
                    labelText: 'Search',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => onSearch(),
                ),
              ),
              DropdownButton<ItemCategory?>(
                value: category,
                items: const [
                  DropdownMenuItem(value: null, child: Text('All')),
                  DropdownMenuItem(value: ItemCategory.book, child: Text('Books')),
                  DropdownMenuItem(value: ItemCategory.gift, child: Text('Gifts')),
                ],
                onChanged: onCategory,
              ),
              DropdownButton<String?>(
                value: language,
                items: const [
                  DropdownMenuItem(value: null, child: Text('All languages')),
                  DropdownMenuItem(value: 'Kannada', child: Text('Kannada')),
                  DropdownMenuItem(value: 'English', child: Text('English')),
                  DropdownMenuItem(value: 'Hindi', child: Text('Hindi')),
                  DropdownMenuItem(value: 'Marathi', child: Text('Marathi')),
                ],
                onChanged: onLanguage,
              ),
              if (onAdd != null)
                FilledButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Catalog Item'),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = items[index];
              final low = item.availableStock <= item.lowStockThreshold;
              final colors = context.jColors;
              final details = [
                if (item.language != null) item.language!,
                if (item.bookSize != null) bookSizeLabel(item.bookSize!),
                categoryLabel(item.category),
                'In hand ${item.availableStock}',
                'Out ${item.issuedOutStock}',
                if (isAdmin) 'Cost ${inr(item.costPrice)}',
              ].join(' · ');
              return Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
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
                            const SizedBox(height: 4),
                            Text(
                              details,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.mutedInk,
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
                                if (low) ...[
                                  const SizedBox(width: 8),
                                  const StatusBadge(
                                    label: 'LOW STOCK',
                                    tone: BadgeTone.danger,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (onEdit != null)
                        IconButton(
                          tooltip: 'Edit stock / price',
                          onPressed: () => onEdit!(item),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _OrdersTab extends StatelessWidget {
  const _OrdersTab({
    required this.orders,
    required this.isAdmin,
    required this.onPlace,
    required this.onReceive,
  });

  final List<StockOrder> orders;
  final bool isAdmin;
  final VoidCallback? onPlace;
  final ValueChanged<String>? onReceive;

  @override
  Widget build(BuildContext context) {
    final sorted = [...orders]..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return Column(
      children: [
        if (onPlace != null)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: FilledButton.icon(
                onPressed: onPlace,
                icon: const Icon(Icons.add),
                label: const Text('Place Purchase Order'),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final order = sorted[index];
              final lines = order.items
                  .map((line) => '${line.itemTitle} x${line.quantity}')
                  .join(', ');
              final isReceived = order.status == OrderStatus.received;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${order.id} · ${order.supplierName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          StatusBadge(
                            label: isReceived ? 'RECEIVED' : 'ORDERED',
                            tone: isReceived
                                ? BadgeTone.success
                                : BadgeTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatDate(order.orderDate)} · $lines',
                        style: TextStyle(
                          fontSize: 13,
                          color: context.jColors.mutedInk,
                        ),
                      ),
                      if (!isReceived && onReceive != null) ...[
                        const SizedBox(height: 10),
                        FilledButton(
                          onPressed: () => onReceive!(order.id),
                          child: const Text('Mark Order Received'),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ItemDraft {
  const _ItemDraft({
    required this.title,
    required this.category,
    required this.language,
    required this.bookSize,
    required this.costPrice,
    required this.sellingPrice,
    required this.stock,
  });

  final String title;
  final ItemCategory category;
  final String? language;
  final BookSize? bookSize;
  final double costPrice;
  final double sellingPrice;
  final int stock;
}

class _ItemDialog extends StatefulWidget {
  const _ItemDialog();

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  final _title = TextEditingController();
  final _cost = TextEditingController();
  final _sell = TextEditingController();
  final _stock = TextEditingController(text: '0');
  ItemCategory _category = ItemCategory.book;
  String _language = 'Kannada';
  BookSize _size = BookSize.medium;

  @override
  void dispose() {
    _title.dispose();
    _cost.dispose();
    _sell.dispose();
    _stock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add catalog item'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 12),
              SegmentedButton<ItemCategory>(
                segments: const [
                  ButtonSegment(value: ItemCategory.book, label: Text('Book')),
                  ButtonSegment(value: ItemCategory.gift, label: Text('Gift')),
                ],
                selected: {_category},
                onSelectionChanged: (value) => setState(() => _category = value.first),
              ),
              if (_category == ItemCategory.book) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _language,
                  decoration: const InputDecoration(labelText: 'Language'),
                  items: const [
                    DropdownMenuItem(value: 'Kannada', child: Text('Kannada')),
                    DropdownMenuItem(value: 'English', child: Text('English')),
                    DropdownMenuItem(value: 'Hindi', child: Text('Hindi')),
                    DropdownMenuItem(value: 'Marathi', child: Text('Marathi')),
                    DropdownMenuItem(value: 'Telugu', child: Text('Telugu')),
                  ],
                  onChanged: (value) => setState(() => _language = value ?? _language),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<BookSize>(
                  value: _size,
                  decoration: const InputDecoration(labelText: 'Size'),
                  items: [
                    for (final size in BookSize.values)
                      DropdownMenuItem(value: size, child: Text(bookSizeLabel(size))),
                  ],
                  onChanged: (value) => setState(() => _size = value ?? _size),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _cost,
                decoration: const InputDecoration(labelText: 'Cost price'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _sell,
                decoration: const InputDecoration(labelText: 'Selling price'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _stock,
                decoration: const InputDecoration(labelText: 'Available stock'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final cost = double.tryParse(_cost.text);
            final sell = double.tryParse(_sell.text);
            final stock = int.tryParse(_stock.text);
            if (cost == null || sell == null || stock == null) {
              _message(context, 'Enter cost, selling price, and stock.');
              return;
            }
            Navigator.pop(
              context,
              _ItemDraft(
                title: _title.text,
                category: _category,
                language: _category == ItemCategory.book ? _language : null,
                bookSize: _category == ItemCategory.book ? _size : null,
                costPrice: cost,
                sellingPrice: sell,
                stock: stock,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _PriceDraft {
  const _PriceDraft({required this.stock, required this.costPrice, required this.sellingPrice});

  final int stock;
  final double costPrice;
  final double sellingPrice;
}

class _PriceDialog extends StatefulWidget {
  const _PriceDialog({required this.item});

  final CatalogItem item;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _stock = TextEditingController(text: '${widget.item.availableStock}');
  late final _cost = TextEditingController(text: widget.item.costPrice.toString());
  late final _sell = TextEditingController(text: widget.item.sellingPrice.toString());

  @override
  void dispose() {
    _stock.dispose();
    _cost.dispose();
    _sell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit ${widget.item.title}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _stock,
            decoration: const InputDecoration(labelText: 'Available stock'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _cost,
            decoration: const InputDecoration(labelText: 'Cost price'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sell,
            decoration: const InputDecoration(labelText: 'Selling price'),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final stock = int.tryParse(_stock.text);
            final cost = double.tryParse(_cost.text);
            final sell = double.tryParse(_sell.text);
            if (stock == null || cost == null || sell == null) {
              _message(context, 'Enter stock and both prices.');
              return;
            }
            Navigator.pop(
              context,
              _PriceDraft(stock: stock, costPrice: cost, sellingPrice: sell),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _OrderDraft {
  const _OrderDraft({required this.supplier, required this.lines});

  final String supplier;
  final List<StockOrderItem> lines;
}

class _OrderDialog extends StatefulWidget {
  const _OrderDialog({required this.items});

  final List<CatalogItem> items;

  @override
  State<_OrderDialog> createState() => _OrderDialogState();
}

class _OrderDialogState extends State<_OrderDialog> {
  final _supplier = TextEditingController(text: 'BBT Mumbai');
  final _qty = TextEditingController(text: '10');
  final _cost = TextEditingController();
  late String _itemId = widget.items.first.id;

  @override
  void initState() {
    super.initState();
    _cost.text = widget.items.first.costPrice.toString();
  }

  @override
  void dispose() {
    _supplier.dispose();
    _qty.dispose();
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Place purchase order'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _supplier,
              decoration: const InputDecoration(labelText: 'Supplier'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _itemId,
              decoration: const InputDecoration(labelText: 'Item'),
              items: [
                for (final item in widget.items)
                  DropdownMenuItem(
                    value: item.id,
                    child: Text('${item.title}${item.language == null ? '' : ' (${item.language})'}'),
                  ),
              ],
              onChanged: (value) {
                if (value == null) return;
                final item = widget.items.firstWhere((row) => row.id == value);
                setState(() {
                  _itemId = value;
                  _cost.text = item.costPrice.toString();
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _qty,
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cost,
              decoration: const InputDecoration(labelText: 'Unit cost price'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final qty = int.tryParse(_qty.text);
            final cost = double.tryParse(_cost.text);
            if (qty == null || cost == null || qty <= 0) {
              _message(context, 'Enter a quantity and unit cost.');
              return;
            }
            final item = widget.items.firstWhere((row) => row.id == _itemId);
            Navigator.pop(
              context,
              _OrderDraft(
                supplier: _supplier.text,
                lines: [
                  StockOrderItem(
                    itemId: item.id,
                    itemTitle: item.title,
                    quantity: qty,
                    unitCostPrice: cost,
                  ),
                ],
              ),
            );
          },
          child: const Text('Place order'),
        ),
      ],
    );
  }
}

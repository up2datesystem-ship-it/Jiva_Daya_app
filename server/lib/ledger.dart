class ApiException implements Exception {
  ApiException(this.status, this.message);

  final int status;
  final String message;

  @override
  String toString() => message;
}

double roundMoney(double value) => (value * 100).round() / 100;

const roleNames = {'admin': 'Stock Incharge', 'coordinator': 'Counter Seva'};

/// Checks a PIN against [pins] (role -> PIN, read from env by the caller).
/// Returns the role's display name.
String checkPin({
  required String role,
  required String pin,
  required Map<String, String?> pins,
}) {
  final expected = pins[role];
  if (expected == null || expected.isEmpty) {
    throw ApiException(500, 'PIN for $role is not configured on the server.');
  }
  if (pin != expected) {
    throw ApiException(401, 'That PIN does not match the selected role.');
  }
  return roleNames[role]!;
}

class Ledger {
  Ledger({
    required this.items,
    required this.orders,
    required this.devotees,
    required this.issuances,
    required this.payments,
    required this.nextIssuance,
    required this.nextReceipt,
    required this.nextOrder,
  });

  List<CatalogRow> items;
  List<OrderRow> orders;
  List<DevoteeRow> devotees;
  List<IssuanceRow> issuances;
  List<PaymentRow> payments;
  int nextIssuance;
  int nextReceipt;
  int nextOrder;

  factory Ledger.empty() => Ledger(
        items: [],
        orders: [],
        devotees: [],
        issuances: [],
        payments: [],
        nextIssuance: 101,
        nextReceipt: 1,
        nextOrder: 1,
      );

  CatalogRow addItem(CatalogRow draft) {
    if (draft.title.trim().isEmpty) {
      throw ApiException(400, 'Title is required.');
    }
    if (draft.costPrice < 0 || draft.sellingPrice < 0 || draft.availableStock < 0) {
      throw ApiException(400, 'Stock and prices cannot be negative.');
    }
    if (draft.category == 'book' &&
        ((draft.language ?? '').trim().isEmpty || draft.bookSize == null)) {
      throw ApiException(400, 'Books need a language and a size.');
    }
    if (items.any((item) => item.id == draft.id)) {
      throw ApiException(400, 'An item with this id already exists.');
    }
    final item = draft.category == 'gift'
        ? draft.copy(clearLanguage: true, clearSize: true)
        : draft;
    items = [...items, item];
    return item;
  }

  void updateStockAndPrice({
    required String itemId,
    required int availableStock,
    required double costPrice,
    required double sellingPrice,
  }) {
    if (availableStock < 0 || costPrice < 0 || sellingPrice < 0) {
      throw ApiException(400, 'Stock and prices cannot be negative.');
    }
    final index = items.indexWhere((item) => item.id == itemId);
    if (index < 0) throw ApiException(404, 'Item not found.');
    final next = [...items];
    next[index] = items[index].copy(
      availableStock: availableStock,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
    );
    items = next;
  }

  OrderRow placeOrder({
    required String supplierName,
    required List<OrderLine> lines,
  }) {
    if (supplierName.trim().isEmpty) {
      throw ApiException(400, 'Supplier name is required.');
    }
    if (lines.isEmpty) {
      throw ApiException(400, 'Add at least one line to the purchase order.');
    }
    for (final line in lines) {
      if (line.quantity <= 0) {
        throw ApiException(400, 'Order quantity must be at least 1.');
      }
      _item(line.itemId);
    }
    final order = OrderRow(
      id: 'PO-${DateTime.now().year}-${nextOrder.toString().padLeft(3, '0')}',
      supplierName: supplierName.trim(),
      orderDate: DateTime.now().toUtc(),
      status: 'ordered',
      items: lines,
    );
    orders = [...orders, order];
    nextOrder += 1;
    return order;
  }

  void receiveOrder(String orderId) {
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index < 0) throw ApiException(404, 'Purchase order not found.');
    final order = orders[index];
    if (order.status == 'received') {
      throw ApiException(400, 'This purchase order is already received.');
    }
    var nextItems = items;
    for (final line in order.items) {
      _item(line.itemId, nextItems);
      nextItems = [
        for (final item in nextItems)
          if (item.id == line.itemId)
            item.copy(
              availableStock: item.availableStock + line.quantity,
              costPrice: line.unitCostPrice,
            )
          else
            item,
      ];
    }
    final nextOrders = [...orders];
    nextOrders[index] = order.copy(
      status: 'received',
      receivedDate: DateTime.now().toUtc(),
    );
    items = nextItems;
    orders = nextOrders;
  }

  DevoteeRow addDevotee({
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) {
    final name = _name(fullName);
    final phone = _phone(phoneNumber);
    if (devotees.any((d) => d.phoneNumber == phone)) {
      throw ApiException(400, 'A devotee with this phone number already exists.');
    }
    final devotee = DevoteeRow(
      id: 'd-${DateTime.now().microsecondsSinceEpoch}',
      fullName: name,
      phoneNumber: phone,
      groupOrCounselor: _group(groupOrCounselor),
    );
    devotees = [...devotees, devotee];
    return devotee;
  }

  void updateDevotee({
    required String id,
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) {
    final index = devotees.indexWhere((devotee) => devotee.id == id);
    if (index < 0) throw ApiException(404, 'Devotee not found.');
    final name = _name(fullName);
    final phone = _phone(phoneNumber);
    if (devotees.any((d) => d.id != id && d.phoneNumber == phone)) {
      throw ApiException(400, 'Another devotee already uses this phone number.');
    }
    final group = _group(groupOrCounselor);
    final next = [...devotees];
    next[index] = devotees[index].copy(
      fullName: name,
      phoneNumber: phone,
      groupOrCounselor: group,
      clearGroup: group == null,
    );
    devotees = next;
  }

  void setBlacklist({
    required String devoteeId,
    required bool blacklisted,
    String? reason,
  }) {
    if (blacklisted && (reason == null || reason.trim().isEmpty)) {
      throw ApiException(400, 'A blacklist reason is required.');
    }
    final index = devotees.indexWhere((devotee) => devotee.id == devoteeId);
    if (index < 0) throw ApiException(404, 'Devotee not found.');
    final next = [...devotees];
    next[index] = devotees[index].copy(
      isBlacklisted: blacklisted,
      blacklistReason: blacklisted ? reason!.trim() : null,
      clearReason: !blacklisted,
    );
    devotees = next;
  }

  IssuanceRow issue({
    required String devoteeId,
    required String coordinatorName,
    required List<CartLine> lines,
  }) {
    final devotee = _devotee(devoteeId);
    if (devotee.isBlacklisted) {
      throw ApiException(
        400,
        '${devotee.fullName} is blacklisted. ${devotee.blacklistReason}',
      );
    }
    if (lines.isEmpty) {
      throw ApiException(400, 'Add at least one book or gift.');
    }
    final qtyByItem = <String, int>{};
    for (final line in lines) {
      if (line.qty <= 0) throw ApiException(400, 'Quantity must be at least 1.');
      qtyByItem.update(line.itemId, (qty) => qty + line.qty, ifAbsent: () => line.qty);
    }
    var nextItems = items;
    final lineItems = <IssuanceLine>[];
    for (final entry in qtyByItem.entries) {
      final item = _item(entry.key, nextItems);
      if (entry.value > item.availableStock) {
        throw ApiException(400, '${item.title} has only ${item.availableStock} in stock.');
      }
      nextItems = [
        for (final current in nextItems)
          if (current.id == item.id)
            current.copy(
              availableStock: current.availableStock - entry.value,
              issuedOutStock: current.issuedOutStock + entry.value,
            )
          else
            current,
      ];
      lineItems.add(
        IssuanceLine(
          itemId: item.id,
          title: item.title,
          language: item.language,
          category: item.category,
          qtyIssued: entry.value,
          unitSellingPrice: item.sellingPrice,
        ),
      );
    }
    final gross = roundMoney(
      lineItems.fold<double>(0, (sum, line) => sum + line.qtyIssued * line.unitSellingPrice),
    );
    final record = IssuanceRow(
      id: 'ISS-${DateTime.now().year}-${nextIssuance.toString().padLeft(4, '0')}',
      devoteeId: devotee.id,
      devoteeName: devotee.fullName,
      devoteePhone: devotee.phoneNumber,
      issuedByCoordinatorName: coordinatorName,
      issuedAt: DateTime.now().toUtc(),
      items: lineItems,
      grossAmount: gross,
      returnedValue: 0,
      netPayable: gross,
      totalPaid: 0,
      remainingBalance: gross,
      status: 'issuedUnpaid',
    );
    items = nextItems;
    issuances = [...issuances, record];
    nextIssuance += 1;
    _recompute(devotee.id);
    return record;
  }

  Map<String, Object?> previewSettlement({
    required String issuanceId,
    required Map<String, int> returnedQty,
    required double amountPaid,
  }) {
    final priced = _price(
      issuanceId: issuanceId,
      returnedQty: returnedQty,
      amountPaid: amountPaid,
      requireAction: false,
    );
    return {
      'returnedValue': priced.returnedValue,
      'netPayable': priced.net,
      'previousPaid': priced.previousPaid,
      'remainingBalance': priced.balance,
    };
  }

  PaymentRow settle({
    required String issuanceId,
    required String coordinatorName,
    required Map<String, int> returnedQty,
    required double amountPaid,
    required String paymentMode,
    String? transactionRef,
    String? requestId,
  }) {
    if (requestId != null) {
      for (final p in payments) {
        if (p.requestId == requestId) return p; // retry of a saved settlement
      }
    }
    if (!const {'cash', 'upi', 'bankTransfer'}.contains(paymentMode)) {
      throw ApiException(400, 'Unknown payment mode.');
    }
    final ref = (transactionRef ?? '').trim();
    if (paymentMode != 'cash' && amountPaid > 0 && ref.isEmpty) {
      throw ApiException(400, 'Enter the transaction reference for non-cash payments.');
    }
    final priced = _price(
      issuanceId: issuanceId,
      returnedQty: returnedQty,
      amountPaid: amountPaid,
      requireAction: true,
    );
    final updated = priced.issuance.copy(
      items: priced.lines,
      returnedValue: priced.returnedValue,
      netPayable: priced.net,
      totalPaid: priced.totalPaid,
      remainingBalance: priced.balance,
      status: priced.balance <= 0.009 ? 'settled' : 'partiallyPaid',
    );
    final number = nextReceipt;
    final payment = PaymentRow(
      id: 'pay-$number',
      receiptNumber: 'ACK-${DateTime.now().year}-${number.toString().padLeft(4, '0')}',
      issuanceId: updated.id,
      devoteeId: updated.devoteeId,
      devoteeName: updated.devoteeName,
      devoteePhone: updated.devoteePhone,
      returnedItemsSnapshot: priced.snapshot,
      grossAmount: priced.issuance.grossAmount,
      returnedValue: priced.returnedValue,
      netPayable: priced.net,
      amountPaid: roundMoney(amountPaid),
      previousPaidTotal: priced.previousPaid,
      balanceAfterPayment: priced.balance,
      paymentMode: paymentMode,
      transactionRef: ref.isEmpty ? null : ref,
      collectedByCoordinatorName: coordinatorName,
      paidAt: DateTime.now().toUtc(),
      requestId: requestId,
    );
    final nextIssuances = [...issuances]..[priced.index] = updated;
    issuances = nextIssuances;
    payments = [...payments, payment];
    items = priced.items;
    nextReceipt = number + 1;
    _recompute(updated.devoteeId);
    return payment;
  }

  Map<String, Object?> report({required DateTime from, required DateTime to}) {
    final languageBooks = <String, int>{};
    final languageValue = <String, double>{};
    const sizes = ['mahaBig', 'big', 'medium', 'small'];
    final sizeCounts = {for (final size in sizes) size: 0};
    var giftCount = 0;
    var netBooks = 0;
    final byDevoteeBooks = <String, int>{};
    final byDevoteeValue = <String, double>{};

    for (final issuance in issuances) {
      if (!_inRange(issuance.issuedAt, from, to)) continue;
      for (final line in issuance.items) {
        final netQty = line.qtyIssued - line.qtyReturned;
        if (netQty <= 0) continue;
        final value = netQty * line.unitSellingPrice;
        if (line.category == 'gift') {
          giftCount += netQty;
          continue;
        }
        netBooks += netQty;
        final language = line.language ?? 'Unknown';
        languageBooks.update(language, (qty) => qty + netQty, ifAbsent: () => netQty);
        languageValue.update(language, (sum) => sum + value, ifAbsent: () => value);
        final size = _item(line.itemId).bookSize;
        if (size != null && sizeCounts.containsKey(size)) {
          sizeCounts[size] = sizeCounts[size]! + netQty;
        }
        byDevoteeBooks.update(issuance.devoteeId, (qty) => qty + netQty, ifAbsent: () => netQty);
        byDevoteeValue.update(issuance.devoteeId, (sum) => sum + value, ifAbsent: () => value);
      }
    }

    final laxmi = roundMoney(
      payments
          .where((payment) => _inRange(payment.paidAt, from, to))
          .fold<double>(0, (sum, payment) => sum + payment.amountPaid),
    );
    final languages = [
      for (final entry in languageBooks.entries)
        {
          'language': entry.key,
          'books': entry.value,
          'value': roundMoney(languageValue[entry.key] ?? 0),
        },
    ]..sort((a, b) => (a['language'] as String).compareTo(b['language'] as String));
    final leaderboard = [
      for (final entry in byDevoteeBooks.entries)
        {
          'devotee': _devotee(entry.key).toJson(),
          'netBooks': entry.value,
          'value': roundMoney(byDevoteeValue[entry.key] ?? 0),
        },
    ]..sort((a, b) => (b['netBooks'] as int).compareTo(a['netBooks'] as int));
    final defaulters = devotees.where((d) => d.currentPendingDue > 0.009).toList()
      ..sort((a, b) => b.currentPendingDue.compareTo(a.currentPendingDue));

    return {
      'netBooks': netBooks,
      'laxmiCollected': laxmi,
      'pendingCredit': roundMoney(devotees.fold<double>(0, (sum, d) => sum + d.currentPendingDue)),
      'languages': languages,
      'sizeCounts': sizeCounts,
      'giftCount': giftCount,
      'leaderboard': leaderboard,
      'defaulters': [for (final devotee in defaulters) devotee.toJson()],
    };
  }

  _Priced _price({
    required String issuanceId,
    required Map<String, int> returnedQty,
    required double amountPaid,
    required bool requireAction,
  }) {
    final index = issuances.indexWhere((row) => row.id == issuanceId);
    if (index < 0) throw ApiException(404, 'Issuance not found.');
    final issuance = issuances[index];
    if (issuance.status == 'settled') {
      throw ApiException(400, 'This issuance is already settled.');
    }
    if (amountPaid < 0) throw ApiException(400, 'Payment cannot be negative.');

    var nextItems = items;
    final lines = <IssuanceLine>[];
    final snapshot = <Map<String, Object?>>[];
    var anyReturn = false;
    for (final line in issuance.items) {
      final returning = returnedQty[line.itemId] ?? 0;
      if (returning < 0) throw ApiException(400, 'Return quantity cannot be negative.');
      final maxReturn = line.qtyIssued - line.qtyReturned;
      if (returning > maxReturn) {
        throw ApiException(400, 'Return for ${line.title} cannot exceed $maxReturn.');
      }
      if (returning > 0) {
        anyReturn = true;
        _item(line.itemId, nextItems);
        nextItems = [
          for (final item in nextItems)
            if (item.id == line.itemId)
              item.copy(
                availableStock: item.availableStock + returning,
                issuedOutStock: item.issuedOutStock - returning,
              )
            else
              item,
        ];
        snapshot.add({
          'itemId': line.itemId,
          'title': line.title,
          'qty': returning,
          'unitSellingPrice': line.unitSellingPrice,
        });
      }
      lines.add(line.copy(qtyReturned: line.qtyReturned + returning));
    }
    final returnedValue = roundMoney(
      lines.fold<double>(0, (sum, line) => sum + line.qtyReturned * line.unitSellingPrice),
    );
    final net = roundMoney(issuance.grossAmount - returnedValue);
    final remainingBeforePay = roundMoney(net - issuance.totalPaid);
    final payableCap = remainingBeforePay < 0 ? 0.0 : remainingBeforePay;
    if (amountPaid - payableCap > 0.009) {
      throw ApiException(400, 'Payment cannot exceed the remaining balance of $payableCap.');
    }
    if (requireAction && !anyReturn && amountPaid <= 0) {
      throw ApiException(400, 'Enter a return quantity or a payment amount.');
    }
    final totalPaid = roundMoney(issuance.totalPaid + amountPaid);
    final balance = roundMoney(net - totalPaid);
    return _Priced(
      index: index,
      issuance: issuance,
      items: nextItems,
      lines: lines,
      snapshot: snapshot,
      returnedValue: returnedValue,
      net: net,
      previousPaid: issuance.totalPaid,
      totalPaid: totalPaid,
      balance: balance < 0 ? 0 : balance,
    );
  }

  void _recompute(String devoteeId) {
    final index = devotees.indexWhere((devotee) => devotee.id == devoteeId);
    if (index < 0) return;
    var taken = 0;
    var returned = 0;
    var due = 0.0;
    for (final issuance in issuances.where((row) => row.devoteeId == devoteeId)) {
      due += issuance.remainingBalance;
      for (final line in issuance.items) {
        if (line.category != 'book') continue;
        taken += line.qtyIssued;
        returned += line.qtyReturned;
      }
    }
    final next = [...devotees];
    next[index] = devotees[index].copy(
      totalBooksTaken: taken,
      totalBooksReturned: returned,
      currentPendingDue: roundMoney(due),
    );
    devotees = next;
  }

  CatalogRow _item(String id, [List<CatalogRow>? source]) {
    for (final item in source ?? items) {
      if (item.id == id) return item;
    }
    throw ApiException(404, 'Unknown catalog item $id.');
  }

  DevoteeRow _devotee(String id) {
    for (final devotee in devotees) {
      if (devotee.id == id) return devotee;
    }
    throw ApiException(404, 'Devotee not found.');
  }

  // Days are counted in IST (the temple's time zone), not UTC.
  bool _inRange(DateTime value, DateTime from, DateTime to) {
    DateTime istDay(DateTime t) {
      final ist = t.toUtc().add(const Duration(hours: 5, minutes: 30));
      return DateTime.utc(ist.year, ist.month, ist.day);
    }

    final day = istDay(value);
    return !day.isBefore(istDay(from)) && !day.isAfter(istDay(to));
  }
}

class _Priced {
  const _Priced({
    required this.index,
    required this.issuance,
    required this.items,
    required this.lines,
    required this.snapshot,
    required this.returnedValue,
    required this.net,
    required this.previousPaid,
    required this.totalPaid,
    required this.balance,
  });

  final int index;
  final IssuanceRow issuance;
  final List<CatalogRow> items;
  final List<IssuanceLine> lines;
  final List<Map<String, Object?>> snapshot;
  final double returnedValue;
  final double net;
  final double previousPaid;
  final double totalPaid;
  final double balance;
}

String _name(String fullName) {
  final name = fullName.trim();
  if (name.isEmpty) throw ApiException(400, 'Name is required.');
  return name;
}

String _phone(String phoneNumber) {
  final phone = phoneNumber.trim();
  if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
    throw ApiException(400, 'Phone number must be 10 digits.');
  }
  return phone;
}

String? _group(String? groupOrCounselor) {
  final group = groupOrCounselor?.trim();
  if (group == null || group.isEmpty) return null;
  return group;
}

class CartLine {
  const CartLine({required this.itemId, required this.qty});

  final String itemId;
  final int qty;
}

class CatalogRow {
  const CatalogRow({
    required this.id,
    required this.title,
    required this.category,
    this.language,
    this.bookSize,
    required this.costPrice,
    required this.sellingPrice,
    required this.availableStock,
    required this.issuedOutStock,
    this.lowStockThreshold = 10,
  });

  final String id;
  final String title;
  final String category;
  final String? language;
  final String? bookSize;
  final double costPrice;
  final double sellingPrice;
  final int availableStock;
  final int issuedOutStock;
  final int lowStockThreshold;

  CatalogRow copy({
    String? language,
    String? bookSize,
    bool clearLanguage = false,
    bool clearSize = false,
    double? costPrice,
    double? sellingPrice,
    int? availableStock,
    int? issuedOutStock,
  }) {
    return CatalogRow(
      id: id,
      title: title,
      category: category,
      language: clearLanguage ? null : (language ?? this.language),
      bookSize: clearSize ? null : (bookSize ?? this.bookSize),
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      availableStock: availableStock ?? this.availableStock,
      issuedOutStock: issuedOutStock ?? this.issuedOutStock,
      lowStockThreshold: lowStockThreshold,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'language': language,
        'bookSize': bookSize,
        'costPrice': costPrice,
        'sellingPrice': sellingPrice,
        'availableStock': availableStock,
        'issuedOutStock': issuedOutStock,
        'lowStockThreshold': lowStockThreshold,
      };

  static CatalogRow fromJson(Map<String, Object?> json) => CatalogRow(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        language: json['language'] as String?,
        bookSize: json['bookSize'] as String?,
        costPrice: (json['costPrice'] as num).toDouble(),
        sellingPrice: (json['sellingPrice'] as num).toDouble(),
        availableStock: json['availableStock'] as int,
        issuedOutStock: json['issuedOutStock'] as int,
        lowStockThreshold: json['lowStockThreshold'] as int? ?? 10,
      );
}

class OrderLine {
  const OrderLine({
    required this.itemId,
    required this.itemTitle,
    required this.quantity,
    required this.unitCostPrice,
  });

  final String itemId;
  final String itemTitle;
  final int quantity;
  final double unitCostPrice;

  Map<String, Object?> toJson() => {
        'itemId': itemId,
        'itemTitle': itemTitle,
        'quantity': quantity,
        'unitCostPrice': unitCostPrice,
      };

  static OrderLine fromJson(Map<String, Object?> json) => OrderLine(
        itemId: json['itemId'] as String,
        itemTitle: json['itemTitle'] as String,
        quantity: json['quantity'] as int,
        unitCostPrice: (json['unitCostPrice'] as num).toDouble(),
      );
}

class OrderRow {
  const OrderRow({
    required this.id,
    required this.supplierName,
    required this.orderDate,
    this.receivedDate,
    required this.status,
    required this.items,
  });

  final String id;
  final String supplierName;
  final DateTime orderDate;
  final DateTime? receivedDate;
  final String status;
  final List<OrderLine> items;

  OrderRow copy({String? status, DateTime? receivedDate}) => OrderRow(
        id: id,
        supplierName: supplierName,
        orderDate: orderDate,
        receivedDate: receivedDate ?? this.receivedDate,
        status: status ?? this.status,
        items: items,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'supplierName': supplierName,
        'orderDate': orderDate.toIso8601String(),
        'receivedDate': receivedDate?.toIso8601String(),
        'status': status,
        'items': [for (final line in items) line.toJson()],
      };
}

class DevoteeRow {
  const DevoteeRow({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.groupOrCounselor,
    this.isBlacklisted = false,
    this.blacklistReason,
    this.totalBooksTaken = 0,
    this.totalBooksReturned = 0,
    this.currentPendingDue = 0,
  });

  final String id;
  final String fullName;
  final String phoneNumber;
  final String? groupOrCounselor;
  final bool isBlacklisted;
  final String? blacklistReason;
  final int totalBooksTaken;
  final int totalBooksReturned;
  final double currentPendingDue;

  DevoteeRow copy({
    String? fullName,
    String? phoneNumber,
    String? groupOrCounselor,
    bool clearGroup = false,
    bool? isBlacklisted,
    String? blacklistReason,
    bool clearReason = false,
    int? totalBooksTaken,
    int? totalBooksReturned,
    double? currentPendingDue,
  }) {
    return DevoteeRow(
      id: id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      groupOrCounselor: clearGroup ? null : (groupOrCounselor ?? this.groupOrCounselor),
      isBlacklisted: isBlacklisted ?? this.isBlacklisted,
      blacklistReason: clearReason ? null : (blacklistReason ?? this.blacklistReason),
      totalBooksTaken: totalBooksTaken ?? this.totalBooksTaken,
      totalBooksReturned: totalBooksReturned ?? this.totalBooksReturned,
      currentPendingDue: currentPendingDue ?? this.currentPendingDue,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'groupOrCounselor': groupOrCounselor,
        'isBlacklisted': isBlacklisted,
        'blacklistReason': blacklistReason,
        'totalBooksTaken': totalBooksTaken,
        'totalBooksReturned': totalBooksReturned,
        'currentPendingDue': currentPendingDue,
      };

  static DevoteeRow fromJson(Map<String, Object?> json) => DevoteeRow(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        phoneNumber: json['phoneNumber'] as String,
        groupOrCounselor: json['groupOrCounselor'] as String?,
        isBlacklisted: json['isBlacklisted'] as bool? ?? false,
        blacklistReason: json['blacklistReason'] as String?,
        totalBooksTaken: json['totalBooksTaken'] as int? ?? 0,
        totalBooksReturned: json['totalBooksReturned'] as int? ?? 0,
        currentPendingDue: (json['currentPendingDue'] as num?)?.toDouble() ?? 0,
      );
}

class IssuanceLine {
  const IssuanceLine({
    required this.itemId,
    required this.title,
    this.language,
    required this.category,
    required this.qtyIssued,
    this.qtyReturned = 0,
    required this.unitSellingPrice,
  });

  final String itemId;
  final String title;
  final String? language;
  final String category;
  final int qtyIssued;
  final int qtyReturned;
  final double unitSellingPrice;

  IssuanceLine copy({int? qtyReturned}) => IssuanceLine(
        itemId: itemId,
        title: title,
        language: language,
        category: category,
        qtyIssued: qtyIssued,
        qtyReturned: qtyReturned ?? this.qtyReturned,
        unitSellingPrice: unitSellingPrice,
      );

  Map<String, Object?> toJson() => {
        'itemId': itemId,
        'title': title,
        'language': language,
        'category': category,
        'qtyIssued': qtyIssued,
        'qtyReturned': qtyReturned,
        'unitSellingPrice': unitSellingPrice,
      };

  static IssuanceLine fromJson(Map<String, Object?> json) => IssuanceLine(
        itemId: json['itemId'] as String,
        title: json['title'] as String,
        language: json['language'] as String?,
        category: json['category'] as String,
        qtyIssued: json['qtyIssued'] as int,
        qtyReturned: json['qtyReturned'] as int? ?? 0,
        unitSellingPrice: (json['unitSellingPrice'] as num).toDouble(),
      );
}

class IssuanceRow {
  const IssuanceRow({
    required this.id,
    required this.devoteeId,
    required this.devoteeName,
    required this.devoteePhone,
    required this.issuedByCoordinatorName,
    required this.issuedAt,
    required this.items,
    required this.grossAmount,
    required this.returnedValue,
    required this.netPayable,
    required this.totalPaid,
    required this.remainingBalance,
    required this.status,
  });

  final String id;
  final String devoteeId;
  final String devoteeName;
  final String devoteePhone;
  final String issuedByCoordinatorName;
  final DateTime issuedAt;
  final List<IssuanceLine> items;
  final double grossAmount;
  final double returnedValue;
  final double netPayable;
  final double totalPaid;
  final double remainingBalance;
  final String status;

  IssuanceRow copy({
    List<IssuanceLine>? items,
    double? returnedValue,
    double? netPayable,
    double? totalPaid,
    double? remainingBalance,
    String? status,
  }) {
    return IssuanceRow(
      id: id,
      devoteeId: devoteeId,
      devoteeName: devoteeName,
      devoteePhone: devoteePhone,
      issuedByCoordinatorName: issuedByCoordinatorName,
      issuedAt: issuedAt,
      items: items ?? this.items,
      grossAmount: grossAmount,
      returnedValue: returnedValue ?? this.returnedValue,
      netPayable: netPayable ?? this.netPayable,
      totalPaid: totalPaid ?? this.totalPaid,
      remainingBalance: remainingBalance ?? this.remainingBalance,
      status: status ?? this.status,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'devoteeId': devoteeId,
        'devoteeName': devoteeName,
        'devoteePhone': devoteePhone,
        'issuedByCoordinatorName': issuedByCoordinatorName,
        'issuedAt': issuedAt.toIso8601String(),
        'items': [for (final line in items) line.toJson()],
        'grossAmount': grossAmount,
        'returnedValue': returnedValue,
        'netPayable': netPayable,
        'totalPaid': totalPaid,
        'remainingBalance': remainingBalance,
        'status': status,
      };
}

class PaymentRow {
  const PaymentRow({
    required this.id,
    required this.receiptNumber,
    required this.issuanceId,
    required this.devoteeId,
    required this.devoteeName,
    required this.devoteePhone,
    required this.returnedItemsSnapshot,
    required this.grossAmount,
    required this.returnedValue,
    required this.netPayable,
    required this.amountPaid,
    required this.previousPaidTotal,
    required this.balanceAfterPayment,
    required this.paymentMode,
    this.transactionRef,
    required this.collectedByCoordinatorName,
    required this.paidAt,
    this.requestId,
  });

  final String id;
  final String receiptNumber;
  final String issuanceId;
  final String devoteeId;
  final String devoteeName;
  final String devoteePhone;
  final List<Map<String, Object?>> returnedItemsSnapshot;
  final double grossAmount;
  final double returnedValue;
  final double netPayable;
  final double amountPaid;
  final double previousPaidTotal;
  final double balanceAfterPayment;
  final String paymentMode;
  final String? transactionRef;
  final String collectedByCoordinatorName;
  final DateTime paidAt;
  final String? requestId;

  Map<String, Object?> toJson() => {
        'id': id,
        'receiptNumber': receiptNumber,
        'issuanceId': issuanceId,
        'devoteeId': devoteeId,
        'devoteeName': devoteeName,
        'devoteePhone': devoteePhone,
        'returnedItemsSnapshot': returnedItemsSnapshot,
        'grossAmount': grossAmount,
        'returnedValue': returnedValue,
        'netPayable': netPayable,
        'amountPaid': amountPaid,
        'previousPaidTotal': previousPaidTotal,
        'balanceAfterPayment': balanceAfterPayment,
        'paymentMode': paymentMode,
        'transactionRef': transactionRef,
        'collectedByCoordinatorName': collectedByCoordinatorName,
        'paidAt': paidAt.toIso8601String(),
      };
}

import 'package:uuid/uuid.dart';

import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../../domain/jeevadaya_exception.dart';
import '../../domain/models/app_user.dart';
import '../../domain/models/cart_line.dart';
import '../../domain/models/catalog_item.dart';
import '../../domain/models/devotee.dart';
import '../../domain/models/issuance_record.dart';
import '../../domain/models/marathon_report.dart';
import '../../domain/models/settlement_payment.dart';
import '../../domain/models/stock_order.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/session.dart';
import '../jeevadaya_data.dart';
import 'seed_data.dart';

class InMemoryRepository
    implements
        InventoryRepository,
        DevoteeRepository,
        IssuanceRepository,
        ReportRepository,
        AuthRepository {
  InMemoryRepository(this.data);

  JeevadayaData data;
  final _uuid = const Uuid();
  final List<_LocalUser> _users = [
    _LocalUser(
      id: 'u-admin-1',
      email: 'admin@iskconhubballi.com',
      name: 'Stock Incharge',
      role: UserRole.admin,
      pin: '1111',
      isActive: true,
      createdAt: DateTime(2026, 12, 1),
    ),
    _LocalUser(
      id: 'u-coord-1',
      email: 'coordinator@iskconhubballi.com',
      name: 'Counter Seva',
      role: UserRole.coordinator,
      pin: '2222',
      isActive: true,
      createdAt: DateTime(2026, 12, 1),
    ),
  ];

  List<AppUser> get users => [
        for (final u in _users) u.toAppUser(),
      ];

  void loginByEmail({required String email, required String pin}) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw JeevadayaException('Enter a valid email address.');
    }
    _LocalUser? match;
    for (final u in _users) {
      if (u.email == normalized) {
        match = u;
        break;
      }
    }
    if (match == null) {
      throw JeevadayaException('No account found for this email address.');
    }
    if (!match.isActive) {
      throw JeevadayaException('Access for this email is disabled. Contact Admin.');
    }
    if (match.pin != pin.trim()) {
      throw JeevadayaException('Incorrect PIN for this email.');
    }
    data = data.copyWith(
      session: Session(
        role: match.role,
        name: match.name,
        email: match.email,
      ),
    );
  }

  AppUser createUser({
    required String email,
    required String name,
    required UserRole role,
    required String pin,
  }) {
    final normalized = email.trim().toLowerCase();
    final trimmedName = name.trim();
    final trimmedPin = pin.trim();
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw JeevadayaException('Enter a valid email address.');
    }
    if (trimmedName.isEmpty) {
      throw JeevadayaException('Name is required.');
    }
    if (trimmedPin.length < 4) {
      throw JeevadayaException('PIN must be at least 4 characters.');
    }
    if (_users.any((u) => u.email == normalized)) {
      throw JeevadayaException('This email address already has login access.');
    }
    final created = _LocalUser(
      id: _uuid.v4(),
      email: normalized,
      name: trimmedName,
      role: role,
      pin: trimmedPin,
      isActive: true,
      createdAt: DateTime.now(),
    );
    _users.add(created);
    return created.toAppUser();
  }

  AppUser updateUser({
    required String id,
    String? name,
    UserRole? role,
    bool? isActive,
    String? pin,
  }) {
    final index = _users.indexWhere((u) => u.id == id);
    if (index < 0) throw JeevadayaException('User not found.');
    final current = _users[index];
    final nextRole = role ?? current.role;
    final nextActive = isActive ?? current.isActive;
    if (current.role == UserRole.admin &&
        current.isActive &&
        (nextRole != UserRole.admin || !nextActive)) {
      final otherAdmins = _users
          .where((u) => u.id != id && u.role == UserRole.admin && u.isActive)
          .length;
      if (otherAdmins == 0) {
        throw JeevadayaException('Cannot remove or disable the last active admin.');
      }
    }
    final nextName = (name ?? current.name).trim();
    if (nextName.isEmpty) throw JeevadayaException('Name cannot be empty.');
    final nextPin = (pin != null && pin.trim().isNotEmpty) ? pin.trim() : current.pin;
    if (nextPin.length < 4) {
      throw JeevadayaException('PIN must be at least 4 characters.');
    }
    final updated = _LocalUser(
      id: current.id,
      email: current.email,
      name: nextName,
      role: nextRole,
      pin: nextPin,
      isActive: nextActive,
      createdAt: current.createdAt,
    );
    _users[index] = updated;
    return updated.toAppUser();
  }

  @override
  List<CatalogItem> get items => data.items;

  @override
  List<StockOrder> get orders => data.orders;

  @override
  List<Devotee> get devotees => data.devotees;

  @override
  List<IssuanceRecord> get issuances => data.issuances;

  @override
  List<SettlementPayment> get payments => data.payments;

  @override
  Session? get session => data.session;

  @override
  void login({required UserRole role, required String pin}) {
    final adminOk = role == UserRole.admin && pin == '1111';
    final coordinatorOk = role == UserRole.coordinator && pin == '2222';
    if (!adminOk && !coordinatorOk) {
      throw JeevadayaException('That PIN does not match the selected role.');
    }
    data = data.copyWith(
      session: Session(
        role: role,
        name: role == UserRole.admin ? 'Stock Incharge' : 'Counter Seva',
      ),
    );
  }

  @override
  void logout() {
    data = data.copyWith(clearSession: true);
  }

  @override
  void addItem(CatalogItem draft) {
    _validateItem(draft);
    if (data.items.any((item) => item.id == draft.id)) {
      throw JeevadayaException('An item with this id already exists.');
    }
    data = data.copyWith(items: [...data.items, draft]);
  }

  CatalogItem newItem({
    required String title,
    required ItemCategory category,
    String? language,
    BookSize? bookSize,
    required double costPrice,
    required double sellingPrice,
    required int availableStock,
  }) {
    final item = CatalogItem(
      id: _uuid.v4(),
      title: title.trim(),
      category: category,
      language: category == ItemCategory.book ? language : null,
      bookSize: category == ItemCategory.book ? bookSize : null,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      availableStock: availableStock,
      issuedOutStock: 0,
    );
    addItem(item);
    return item;
  }

  void _validateItem(CatalogItem item) {
    if (item.title.trim().isEmpty) {
      throw JeevadayaException('Title is required.');
    }
    if (item.costPrice < 0 || item.sellingPrice < 0) {
      throw JeevadayaException('Prices cannot be negative.');
    }
    if (item.availableStock < 0) {
      throw JeevadayaException('Stock cannot be negative.');
    }
    if (item.category == ItemCategory.book) {
      if (item.language == null || item.language!.trim().isEmpty) {
        throw JeevadayaException('Books need a language.');
      }
      if (item.bookSize == null) {
        throw JeevadayaException('Books need a size.');
      }
    }
  }

  @override
  void updateStockAndPrice({
    required String itemId,
    required int availableStock,
    required double costPrice,
    required double sellingPrice,
  }) {
    if (availableStock < 0 || costPrice < 0 || sellingPrice < 0) {
      throw JeevadayaException('Stock and prices cannot be negative.');
    }
    var found = false;
    final items = [
      for (final item in data.items)
        if (item.id == itemId)
          () {
            found = true;
            return item.copyWith(
              availableStock: availableStock,
              costPrice: costPrice,
              sellingPrice: sellingPrice,
            );
          }()
        else
          item,
    ];
    if (!found) throw JeevadayaException('Item not found.');
    data = data.copyWith(items: items);
  }

  @override
  StockOrder placeOrder({
    required String supplierName,
    required List<StockOrderItem> items,
  }) {
    if (supplierName.trim().isEmpty) {
      throw JeevadayaException('Supplier name is required.');
    }
    if (items.isEmpty) {
      throw JeevadayaException('Add at least one line to the purchase order.');
    }
    for (final line in items) {
      if (line.quantity <= 0) {
        throw JeevadayaException('Order quantity must be at least 1.');
      }
      _findItem(line.itemId, data.items);
    }
    final year = DateTime.now().year;
    final order = StockOrder(
      id: 'PO-$year-${data.nextOrder.toString().padLeft(3, '0')}',
      supplierName: supplierName.trim(),
      orderDate: DateTime.now(),
      status: OrderStatus.ordered,
      items: items,
    );
    data = data.copyWith(
      orders: [...data.orders, order],
      nextOrder: data.nextOrder + 1,
    );
    return order;
  }

  @override
  void receiveOrder(String orderId) {
    final index = data.orders.indexWhere((order) => order.id == orderId);
    if (index < 0) throw JeevadayaException('Purchase order not found.');
    final order = data.orders[index];
    if (order.status == OrderStatus.received) {
      throw JeevadayaException('This purchase order is already received.');
    }
    var items = data.items;
    for (final line in order.items) {
      _findItem(line.itemId, items);
      items = [
        for (final item in items)
          if (item.id == line.itemId)
            item.copyWith(
              availableStock: item.availableStock + line.quantity,
              costPrice: line.unitCostPrice,
            )
          else
            item,
      ];
    }
    final orders = [...data.orders];
    orders[index] = order.copyWith(
      status: OrderStatus.received,
      receivedDate: DateTime.now(),
    );
    data = data.copyWith(items: items, orders: orders);
  }

  @override
  Devotee addDevotee({
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) {
    final name = _devoteeName(fullName);
    final phone = _phone(phoneNumber);
    if (data.devotees.any((d) => d.phoneNumber == phone)) {
      throw JeevadayaException('A devotee with this phone number already exists.');
    }
    final devotee = Devotee(
      id: _uuid.v4(),
      fullName: name,
      phoneNumber: phone,
      groupOrCounselor: _group(groupOrCounselor),
    );
    data = data.copyWith(devotees: [...data.devotees, devotee]);
    return devotee;
  }

  @override
  void updateDevotee({
    required String id,
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) {
    final name = _devoteeName(fullName);
    final phone = _phone(phoneNumber);
    if (data.devotees.any((d) => d.id != id && d.phoneNumber == phone)) {
      throw JeevadayaException('Another devotee already uses this phone number.');
    }
    var found = false;
    final devotees = [
      for (final devotee in data.devotees)
        if (devotee.id == id)
          () {
            found = true;
            return devotee.copyWith(
              fullName: name,
              phoneNumber: phone,
              groupOrCounselor: _group(groupOrCounselor),
            );
          }()
        else
          devotee,
    ];
    if (!found) throw JeevadayaException('Devotee not found.');
    data = data.copyWith(devotees: devotees);
  }

  String _devoteeName(String fullName) {
    final name = fullName.trim();
    if (name.isEmpty) throw JeevadayaException('Name is required.');
    return name;
  }

  String _phone(String phoneNumber) {
    final phone = phoneNumber.trim();
    if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
      throw JeevadayaException('Phone number must be 10 digits.');
    }
    return phone;
  }

  String? _group(String? groupOrCounselor) {
    final group = groupOrCounselor?.trim();
    if (group == null || group.isEmpty) return null;
    return group;
  }

  @override
  void setBlacklist({
    required String devoteeId,
    required bool blacklisted,
    String? reason,
  }) {
    if (blacklisted && (reason == null || reason.trim().isEmpty)) {
      throw JeevadayaException('A blacklist reason is required.');
    }
    var found = false;
    final devotees = [
      for (final devotee in data.devotees)
        if (devotee.id == devoteeId)
          () {
            found = true;
            return devotee.copyWith(
              isBlacklisted: blacklisted,
              blacklistReason: blacklisted ? reason!.trim() : null,
            );
          }()
        else
          devotee,
    ];
    if (!found) throw JeevadayaException('Devotee not found.');
    data = data.copyWith(devotees: devotees);
  }

  @override
  IssuanceRecord issue({
    required String devoteeId,
    required String coordinatorName,
    required List<CartLine> lines,
  }) {
    final devotee = _findDevotee(devoteeId);
    if (devotee.isBlacklisted) {
      throw JeevadayaException(
        '${devotee.fullName} is blacklisted. ${devotee.blacklistReason}',
      );
    }
    if (lines.isEmpty) {
      throw JeevadayaException('Add at least one book or gift.');
    }
    final qtyByItem = <String, int>{};
    for (final line in lines) {
      if (line.qty <= 0) {
        throw JeevadayaException('Quantity must be at least 1.');
      }
      qtyByItem.update(line.itemId, (qty) => qty + line.qty, ifAbsent: () => line.qty);
    }

    var items = data.items;
    final lineItems = <IssuanceLineItem>[];
    for (final entry in qtyByItem.entries) {
      final item = _findItem(entry.key, items);
      if (entry.value > item.availableStock) {
        throw JeevadayaException(
          '${item.title} has only ${item.availableStock} in stock.',
        );
      }
      items = [
        for (final current in items)
          if (current.id == item.id)
            current.copyWith(
              availableStock: current.availableStock - entry.value,
              issuedOutStock: current.issuedOutStock + entry.value,
            )
          else
            current,
      ];
      lineItems.add(
        IssuanceLineItem(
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
      lineItems.fold<double>(
        0,
        (sum, line) => sum + line.qtyIssued * line.unitSellingPrice,
      ),
    );
    final year = DateTime.now().year;
    final record = IssuanceRecord(
      id: 'ISS-$year-${data.nextIssuance.toString().padLeft(4, '0')}',
      devoteeId: devotee.id,
      devoteeName: devotee.fullName,
      devoteePhone: devotee.phoneNumber,
      issuedByCoordinatorName: coordinatorName,
      issuedAt: DateTime.now(),
      items: lineItems,
      grossAmount: gross,
      returnedValue: 0,
      netPayable: gross,
      totalPaid: 0,
      remainingBalance: gross,
      status: IssuanceStatus.issuedUnpaid,
    );
    final issuances = [...data.issuances, record];
    data = data.copyWith(
      items: items,
      issuances: issuances,
      nextIssuance: data.nextIssuance + 1,
      devotees: _recomputeDevotee(devotee.id, issuances),
    );
    return record;
  }

  @override
  SettlementPreview previewSettlement({
    required String issuanceId,
    required Map<String, int> returnedQty,
    required double amountPaid,
  }) {
    try {
      final priced = _price(
        issuanceId: issuanceId,
        returnedQty: returnedQty,
        amountPaid: amountPaid,
        requireAction: false,
      );
      return SettlementPreview(
        returnedValue: priced.returnedValue,
        netPayable: priced.net,
        previousPaid: priced.previousPaid,
        remainingBalance: priced.balance,
      );
    } on JeevadayaException catch (error) {
      return SettlementPreview(
        returnedValue: 0,
        netPayable: 0,
        previousPaid: 0,
        remainingBalance: 0,
        error: error.message,
      );
    }
  }

  @override
  SettlementPayment settle({
    required String issuanceId,
    required String coordinatorName,
    required Map<String, int> returnedQty,
    required double amountPaid,
    required PaymentMode paymentMode,
    String? transactionRef,
  }) {
    final priced = _price(
      issuanceId: issuanceId,
      returnedQty: returnedQty,
      amountPaid: amountPaid,
      requireAction: true,
    );
    final updated = priced.issuance.copyWith(
      items: priced.lines,
      returnedValue: priced.returnedValue,
      netPayable: priced.net,
      totalPaid: priced.totalPaid,
      remainingBalance: priced.balance,
      status: priced.balance <= 0.009
          ? IssuanceStatus.settled
          : IssuanceStatus.partiallyPaid,
    );
    final year = DateTime.now().year;
    final number = data.nextReceipt;
    final payment = SettlementPayment(
      id: 'pay-$number',
      receiptNumber: 'ACK-$year-${number.toString().padLeft(4, '0')}',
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
      transactionRef: transactionRef?.trim().isEmpty ?? true
          ? null
          : transactionRef!.trim(),
      collectedByCoordinatorName: coordinatorName,
      paidAt: DateTime.now(),
    );
    final issuances = [...data.issuances]..[priced.index] = updated;
    final payments = [...data.payments, payment];
    data = data.copyWith(
      items: priced.items,
      issuances: issuances,
      payments: payments,
      nextReceipt: number + 1,
      devotees: _recomputeDevotee(updated.devoteeId, issuances),
    );
    return payment;
  }

  _Priced _price({
    required String issuanceId,
    required Map<String, int> returnedQty,
    required double amountPaid,
    required bool requireAction,
  }) {
    final index = data.issuances.indexWhere((row) => row.id == issuanceId);
    if (index < 0) throw JeevadayaException('Issuance not found.');
    final issuance = data.issuances[index];
    if (issuance.status == IssuanceStatus.settled) {
      throw JeevadayaException('This issuance is already settled.');
    }
    if (amountPaid < 0) {
      throw JeevadayaException('Payment cannot be negative.');
    }

    var items = data.items;
    final lines = <IssuanceLineItem>[];
    final snapshot = <ReturnedItemSummary>[];
    var anyReturn = false;
    for (final line in issuance.items) {
      final returning = returnedQty[line.itemId] ?? 0;
      if (returning < 0) {
        throw JeevadayaException('Return quantity cannot be negative.');
      }
      final maxReturn = line.qtyIssued - line.qtyReturned;
      if (returning > maxReturn) {
        throw JeevadayaException(
          'Return for ${line.title} cannot exceed $maxReturn.',
        );
      }
      if (returning > 0) {
        anyReturn = true;
        _findItem(line.itemId, items);
        items = [
          for (final item in items)
            if (item.id == line.itemId)
              item.copyWith(
                availableStock: item.availableStock + returning,
                issuedOutStock: item.issuedOutStock - returning,
              )
            else
              item,
        ];
        snapshot.add(
          ReturnedItemSummary(
            itemId: line.itemId,
            title: line.title,
            qty: returning,
            unitSellingPrice: line.unitSellingPrice,
          ),
        );
      }
      lines.add(line.copyWith(qtyReturned: line.qtyReturned + returning));
    }

    final returnedValue = roundMoney(
      lines.fold<double>(
        0,
        (sum, line) => sum + line.qtyReturned * line.unitSellingPrice,
      ),
    );
    final net = roundMoney(issuance.grossAmount - returnedValue);
    final remainingBeforePay = roundMoney(net - issuance.totalPaid);
    final payableCap = remainingBeforePay < 0 ? 0.0 : remainingBeforePay;
    if (amountPaid - payableCap > 0.009) {
      throw JeevadayaException(
        'Payment cannot exceed the remaining balance of ${inr(payableCap)}.',
      );
    }
    if (requireAction && !anyReturn && amountPaid <= 0) {
      throw JeevadayaException('Enter a return quantity or a payment amount.');
    }
    final totalPaid = roundMoney(issuance.totalPaid + amountPaid);
    final balance = roundMoney(net - totalPaid);
    return _Priced(
      index: index,
      issuance: issuance,
      items: items,
      lines: lines,
      snapshot: snapshot,
      returnedValue: returnedValue,
      net: net,
      previousPaid: issuance.totalPaid,
      totalPaid: totalPaid,
      balance: balance < 0 ? 0 : balance,
    );
  }

  @override
  MarathonReport report({required DateTime from, required DateTime to}) {
    final languageBooks = <String, int>{};
    final languageValue = <String, double>{};
    final sizeCounts = {for (final size in BookSize.values) size: 0};
    var giftCount = 0;
    var netBooks = 0;
    final byDevoteeBooks = <String, int>{};
    final byDevoteeValue = <String, double>{};

    for (final issuance in data.issuances) {
      if (!_inRange(issuance.issuedAt, from, to)) continue;
      for (final line in issuance.items) {
        final netQty = line.qtyIssued - line.qtyReturned;
        if (netQty <= 0) continue;
        final value = netQty * line.unitSellingPrice;
        if (line.category == ItemCategory.gift) {
          giftCount += netQty;
          continue;
        }
        netBooks += netQty;
        final language = line.language ?? 'Unknown';
        languageBooks.update(language, (qty) => qty + netQty, ifAbsent: () => netQty);
        languageValue.update(language, (sum) => sum + value, ifAbsent: () => value);
        final size = _sizeOf(line.itemId);
        if (size != null) {
          sizeCounts[size] = sizeCounts[size]! + netQty;
        }
        byDevoteeBooks.update(
          issuance.devoteeId,
          (qty) => qty + netQty,
          ifAbsent: () => netQty,
        );
        byDevoteeValue.update(
          issuance.devoteeId,
          (sum) => sum + value,
          ifAbsent: () => value,
        );
      }
    }

    final laxmi = roundMoney(
      data.payments
          .where((payment) => _inRange(payment.paidAt, from, to))
          .fold<double>(0, (sum, payment) => sum + payment.amountPaid),
    );
    final languages = [
      for (final entry in languageBooks.entries)
        LanguageTotal(
          language: entry.key,
          books: entry.value,
          value: roundMoney(languageValue[entry.key] ?? 0),
        ),
    ]..sort((a, b) => a.language.compareTo(b.language));

    final leaderboard = [
      for (final entry in byDevoteeBooks.entries)
        DistributorTotal(
          devotee: _findDevotee(entry.key),
          netBooks: entry.value,
          value: roundMoney(byDevoteeValue[entry.key] ?? 0),
        ),
    ]..sort((a, b) => b.netBooks.compareTo(a.netBooks));

    final defaulters = data.devotees.where((d) => d.currentPendingDue > 0.009).toList()
      ..sort((a, b) => b.currentPendingDue.compareTo(a.currentPendingDue));

    return MarathonReport(
      netBooks: netBooks,
      laxmiCollected: laxmi,
      pendingCredit: roundMoney(
        data.devotees.fold<double>(0, (sum, d) => sum + d.currentPendingDue),
      ),
      languages: languages,
      sizeCounts: sizeCounts,
      giftCount: giftCount,
      leaderboard: leaderboard,
      defaulters: defaulters,
    );
  }

  @override
  String reportCsv({required DateTime from, required DateTime to}) {
    final stats = report(from: from, to: to);
    final buffer = StringBuffer()
      ..writeln(_csvRow(['Section', 'Name', 'Count', 'Value']))
      ..writeln(_csvRow(['Summary', 'Net books', stats.netBooks, '']))
      ..writeln(_csvRow(['Summary', 'Laxmi collected', '', stats.laxmiCollected]))
      ..writeln(_csvRow(['Summary', 'Pending credit', '', stats.pendingCredit]))
      ..writeln(_csvRow(['Summary', 'Gifts', stats.giftCount, '']));
    for (final row in stats.languages) {
      buffer.writeln(_csvRow(['Language', row.language, row.books, row.value]));
    }
    for (final size in BookSize.values) {
      buffer.writeln(_csvRow(['Size', bookSizeLabel(size), stats.sizeCounts[size] ?? 0, '']));
    }
    for (final row in stats.leaderboard) {
      buffer.writeln(
        _csvRow(['Distributor', row.devotee.fullName, row.netBooks, row.value]),
      );
    }
    for (final devotee in stats.defaulters) {
      buffer.writeln(_csvRow(['Defaulter', devotee.fullName, '', devotee.currentPendingDue]));
    }
    return buffer.toString();
  }

  String _csvRow(List<Object?> cells) => cells.map(_csvCell).join(',');

  String _csvCell(Object? value) {
    final text = '${value ?? ''}';
    return '"${text.replaceAll('"', '""')}"';
  }

  List<Devotee> _recomputeDevotee(String devoteeId, List<IssuanceRecord> issuances) {
    return [
      for (final devotee in data.devotees)
        if (devotee.id == devoteeId) _totals(devotee, issuances) else devotee,
    ];
  }

  Devotee _totals(Devotee devotee, List<IssuanceRecord> issuances) {
    var taken = 0;
    var returned = 0;
    var due = 0.0;
    for (final issuance in issuances.where((row) => row.devoteeId == devotee.id)) {
      due += issuance.remainingBalance;
      for (final line in issuance.items) {
        if (line.category != ItemCategory.book) continue;
        taken += line.qtyIssued;
        returned += line.qtyReturned;
      }
    }
    return devotee.copyWith(
      totalBooksTaken: taken,
      totalBooksReturned: returned,
      currentPendingDue: roundMoney(due),
    );
  }

  CatalogItem _findItem(String id, List<CatalogItem> items) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    throw JeevadayaException('Unknown catalog item $id.');
  }

  Devotee _findDevotee(String id) {
    for (final devotee in data.devotees) {
      if (devotee.id == id) return devotee;
    }
    throw JeevadayaException('Devotee not found.');
  }

  BookSize? _sizeOf(String itemId) {
    for (final item in data.items) {
      if (item.id == itemId) return item.bookSize;
    }
    return null;
  }

  bool _inRange(DateTime value, DateTime from, DateTime to) {
    final day = DateTime(value.year, value.month, value.day);
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    return !day.isBefore(start) && !day.isAfter(end);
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
  final IssuanceRecord issuance;
  final List<CatalogItem> items;
  final List<IssuanceLineItem> lines;
  final List<ReturnedItemSummary> snapshot;
  final double returnedValue;
  final double net;
  final double previousPaid;
  final double totalPaid;
  final double balance;
}

InMemoryRepository seededRepository() => InMemoryRepository(seedData());

class _LocalUser {
  const _LocalUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.pin,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String pin;
  final bool isActive;
  final DateTime createdAt;

  AppUser toAppUser() => AppUser(
        id: id,
        email: email,
        name: name,
        role: role,
        isActive: isActive,
        createdAt: createdAt,
      );
}

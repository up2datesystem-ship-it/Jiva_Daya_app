import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/enums.dart';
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
import '../repositories/in_memory_repository.dart';

class JeevadayaStore extends Notifier<JeevadayaData>
    implements
        InventoryRepository,
        DevoteeRepository,
        IssuanceRepository,
        ReportRepository,
        AuthRepository {
  late InMemoryRepository _repo;

  @override
  JeevadayaData build() {
    _repo = seededRepository();
    return _repo.data;
  }

  InMemoryRepository get repository => _repo;

  void _commit() => state = _repo.data;

  @override
  List<CatalogItem> get items => state.items;

  @override
  List<StockOrder> get orders => state.orders;

  @override
  List<Devotee> get devotees => state.devotees;

  @override
  List<IssuanceRecord> get issuances => state.issuances;

  @override
  List<SettlementPayment> get payments => state.payments;

  @override
  Session? get session => state.session;

  @override
  void login({required UserRole role, required String pin}) {
    _repo.login(role: role, pin: pin);
    _commit();
  }

  @override
  void logout() {
    _repo.logout();
    _commit();
  }

  @override
  void addItem(CatalogItem draft) {
    _repo.addItem(draft);
    _commit();
  }

  CatalogItem createItem({
    required String title,
    required ItemCategory category,
    String? language,
    BookSize? bookSize,
    required double costPrice,
    required double sellingPrice,
    required int availableStock,
  }) {
    final item = _repo.newItem(
      title: title,
      category: category,
      language: language,
      bookSize: bookSize,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      availableStock: availableStock,
    );
    _commit();
    return item;
  }

  @override
  void updateStockAndPrice({
    required String itemId,
    required int availableStock,
    required double costPrice,
    required double sellingPrice,
  }) {
    _repo.updateStockAndPrice(
      itemId: itemId,
      availableStock: availableStock,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
    );
    _commit();
  }

  @override
  StockOrder placeOrder({
    required String supplierName,
    required List<StockOrderItem> items,
  }) {
    final order = _repo.placeOrder(supplierName: supplierName, items: items);
    _commit();
    return order;
  }

  @override
  void receiveOrder(String orderId) {
    _repo.receiveOrder(orderId);
    _commit();
  }

  @override
  Devotee addDevotee({
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) {
    final devotee = _repo.addDevotee(
      fullName: fullName,
      phoneNumber: phoneNumber,
      groupOrCounselor: groupOrCounselor,
    );
    _commit();
    return devotee;
  }

  @override
  void updateDevotee({
    required String id,
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) {
    _repo.updateDevotee(
      id: id,
      fullName: fullName,
      phoneNumber: phoneNumber,
      groupOrCounselor: groupOrCounselor,
    );
    _commit();
  }

  @override
  void setBlacklist({
    required String devoteeId,
    required bool blacklisted,
    String? reason,
  }) {
    _repo.setBlacklist(
      devoteeId: devoteeId,
      blacklisted: blacklisted,
      reason: reason,
    );
    _commit();
  }

  @override
  IssuanceRecord issue({
    required String devoteeId,
    required String coordinatorName,
    required List<CartLine> lines,
  }) {
    final record = _repo.issue(
      devoteeId: devoteeId,
      coordinatorName: coordinatorName,
      lines: lines,
    );
    _commit();
    return record;
  }

  @override
  SettlementPreview previewSettlement({
    required String issuanceId,
    required Map<String, int> returnedQty,
    required double amountPaid,
  }) {
    return _repo.previewSettlement(
      issuanceId: issuanceId,
      returnedQty: returnedQty,
      amountPaid: amountPaid,
    );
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
    final payment = _repo.settle(
      issuanceId: issuanceId,
      coordinatorName: coordinatorName,
      returnedQty: returnedQty,
      amountPaid: amountPaid,
      paymentMode: paymentMode,
      transactionRef: transactionRef,
    );
    _commit();
    return payment;
  }

  @override
  MarathonReport report({required DateTime from, required DateTime to}) {
    return _repo.report(from: from, to: to);
  }

  @override
  String reportCsv({required DateTime from, required DateTime to}) {
    return _repo.reportCsv(from: from, to: to);
  }
}

final storeProvider =
    NotifierProvider<JeevadayaStore, JeevadayaData>(JeevadayaStore.new);

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => ref.watch(storeProvider.notifier),
);

final devoteeRepositoryProvider = Provider<DevoteeRepository>(
  (ref) => ref.watch(storeProvider.notifier),
);

final issuanceRepositoryProvider = Provider<IssuanceRepository>(
  (ref) => ref.watch(storeProvider.notifier),
);

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  ref.watch(storeProvider);
  return ref.read(storeProvider.notifier);
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(storeProvider.notifier),
);

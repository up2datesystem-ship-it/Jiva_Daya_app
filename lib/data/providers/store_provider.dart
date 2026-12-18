import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/enums.dart';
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
import '../repositories/in_memory_repository.dart';
import '../repositories/remote_api.dart';

final remoteApiProvider = Provider<RemoteApiClient?>(
  (ref) => RemoteApiClient(),
);

class JeevadayaStore extends Notifier<JeevadayaData>
    implements
        InventoryRepository,
        DevoteeRepository,
        IssuanceRepository,
        ReportRepository,
        AuthRepository {
  late InMemoryRepository _repo;

  RemoteApiClient? get _remote => ref.read(remoteApiProvider);

  @override
  JeevadayaData build() {
    _repo = seededRepository();
    return _repo.data;
  }

  InMemoryRepository get repository => _repo;

  void _commit() => state = _repo.data;

  Future<void> refreshFromServer() async {
    final remote = _remote;
    final currentSession = state.session;
    if (remote == null || currentSession == null) return;
    final fresh = await remote.fetchAll(currentSession);
    _repo = InMemoryRepository(fresh);
    _commit();
  }

  Future<void> loginAsync({required UserRole role, required String pin}) async {
    final remote = _remote;
    if (remote == null) {
      login(role: role, pin: pin);
      return;
    }
    final nextSession = await remote.login(role: role, pin: pin);
    final fresh = await remote.fetchAll(nextSession);
    _repo = InMemoryRepository(fresh);
    _commit();
  }

  Future<void> loginByEmailAsync({
    required String email,
    required String pin,
  }) async {
    final remote = _remote;
    if (remote == null) {
      _repo.loginByEmail(email: email, pin: pin);
      _commit();
      return;
    }
    final nextSession = await remote.loginByEmail(email: email, pin: pin);
    final fresh = await remote.fetchAll(nextSession);
    _repo = InMemoryRepository(fresh);
    _commit();
  }

  Future<List<AppUser>> fetchUsersAsync() async {
    final remote = _remote;
    if (remote == null) return _repo.users;
    return remote.fetchUsers();
  }

  Future<AppUser> createUserAsync({
    required String email,
    required String name,
    required UserRole role,
    required String pin,
  }) async {
    final remote = _remote;
    if (remote == null) {
      return _repo.createUser(email: email, name: name, role: role, pin: pin);
    }
    return remote.createUser(email: email, name: name, role: role, pin: pin);
  }

  Future<AppUser> updateUserAsync({
    required String id,
    String? name,
    UserRole? role,
    bool? isActive,
    String? pin,
  }) async {
    final remote = _remote;
    if (remote == null) {
      return _repo.updateUser(
        id: id,
        name: name,
        role: role,
        isActive: isActive,
        pin: pin,
      );
    }
    return remote.updateUser(
      id: id,
      name: name,
      role: role,
      isActive: isActive,
      pin: pin,
    );
  }

  Future<CatalogItem> createItemAsync({
    required String title,
    required ItemCategory category,
    String? language,
    BookSize? bookSize,
    required double costPrice,
    required double sellingPrice,
    required int availableStock,
  }) async {
    final remote = _remote;
    if (remote == null) {
      return createItem(
        title: title,
        category: category,
        language: language,
        bookSize: bookSize,
        costPrice: costPrice,
        sellingPrice: sellingPrice,
        availableStock: availableStock,
      );
    }
    final draft = CatalogItem(
      id: const Uuid().v4(),
      title: title.trim(),
      category: category,
      language: category == ItemCategory.book ? language : null,
      bookSize: category == ItemCategory.book ? bookSize : null,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
      availableStock: availableStock,
      issuedOutStock: 0,
    );
    final created = await remote.createItem(draft);
    await refreshFromServer();
    return created;
  }

  Future<void> updateStockAndPriceAsync({
    required String itemId,
    required int availableStock,
    required double costPrice,
    required double sellingPrice,
  }) async {
    final remote = _remote;
    if (remote == null) {
      updateStockAndPrice(
        itemId: itemId,
        availableStock: availableStock,
        costPrice: costPrice,
        sellingPrice: sellingPrice,
      );
      return;
    }
    await remote.updateStockAndPrice(
      itemId: itemId,
      availableStock: availableStock,
      costPrice: costPrice,
      sellingPrice: sellingPrice,
    );
    await refreshFromServer();
  }

  Future<StockOrder> placeOrderAsync({
    required String supplierName,
    required List<StockOrderItem> items,
  }) async {
    final remote = _remote;
    if (remote == null) {
      return placeOrder(supplierName: supplierName, items: items);
    }
    final order = await remote.placeOrder(supplierName: supplierName, items: items);
    await refreshFromServer();
    return order;
  }

  Future<void> receiveOrderAsync(String orderId) async {
    final remote = _remote;
    if (remote == null) {
      receiveOrder(orderId);
      return;
    }
    await remote.receiveOrder(orderId);
    await refreshFromServer();
  }

  Future<Devotee> addDevoteeAsync({
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) async {
    final remote = _remote;
    if (remote == null) {
      return addDevotee(
        fullName: fullName,
        phoneNumber: phoneNumber,
        groupOrCounselor: groupOrCounselor,
      );
    }
    final devotee = await remote.addDevotee(
      fullName: fullName,
      phoneNumber: phoneNumber,
      groupOrCounselor: groupOrCounselor,
    );
    await refreshFromServer();
    return devotee;
  }

  Future<void> updateDevoteeAsync({
    required String id,
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  }) async {
    final remote = _remote;
    if (remote == null) {
      updateDevotee(
        id: id,
        fullName: fullName,
        phoneNumber: phoneNumber,
        groupOrCounselor: groupOrCounselor,
      );
      return;
    }
    await remote.updateDevotee(
      id: id,
      fullName: fullName,
      phoneNumber: phoneNumber,
      groupOrCounselor: groupOrCounselor,
    );
    await refreshFromServer();
  }

  Future<void> setBlacklistAsync({
    required String devoteeId,
    required bool blacklisted,
    String? reason,
  }) async {
    final remote = _remote;
    if (remote == null) {
      setBlacklist(
        devoteeId: devoteeId,
        blacklisted: blacklisted,
        reason: reason,
      );
      return;
    }
    await remote.setBlacklist(
      devoteeId: devoteeId,
      blacklisted: blacklisted,
      reason: reason,
    );
    await refreshFromServer();
  }

  Future<IssuanceRecord> issueAsync({
    required String devoteeId,
    required String coordinatorName,
    required List<CartLine> lines,
  }) async {
    final remote = _remote;
    if (remote == null) {
      return issue(
        devoteeId: devoteeId,
        coordinatorName: coordinatorName,
        lines: lines,
      );
    }
    final record = await remote.issue(
      devoteeId: devoteeId,
      coordinatorName: coordinatorName,
      lines: lines,
    );
    await refreshFromServer();
    return record;
  }

  Future<SettlementPayment> settleAsync({
    required String issuanceId,
    required String coordinatorName,
    required Map<String, int> returnedQty,
    required double amountPaid,
    required PaymentMode paymentMode,
    String? transactionRef,
    String? requestId,
  }) async {
    final remote = _remote;
    if (remote == null) {
      return settle(
        issuanceId: issuanceId,
        coordinatorName: coordinatorName,
        returnedQty: returnedQty,
        amountPaid: amountPaid,
        paymentMode: paymentMode,
        transactionRef: transactionRef,
      );
    }
    final payment = await remote.settle(
      issuanceId: issuanceId,
      coordinatorName: coordinatorName,
      returnedQty: returnedQty,
      amountPaid: amountPaid,
      paymentMode: paymentMode,
      transactionRef: transactionRef,
      requestId: requestId,
    );
    await refreshFromServer();
    return payment;
  }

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
    unawaited(_remote?.logout());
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

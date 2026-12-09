import '../models/catalog_item.dart';
import '../models/cart_line.dart';
import '../models/devotee.dart';
import '../models/issuance_record.dart';
import '../models/marathon_report.dart';
import '../models/settlement_payment.dart';
import '../models/stock_order.dart';
import '../session.dart';
import '../../core/constants/enums.dart';

abstract class InventoryRepository {
  List<CatalogItem> get items;
  List<StockOrder> get orders;

  void addItem(CatalogItem draft);

  void updateStockAndPrice({
    required String itemId,
    required int availableStock,
    required double costPrice,
    required double sellingPrice,
  });

  StockOrder placeOrder({
    required String supplierName,
    required List<StockOrderItem> items,
  });

  void receiveOrder(String orderId);
}

abstract class DevoteeRepository {
  List<Devotee> get devotees;

  Devotee addDevotee({
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  });

  void updateDevotee({
    required String id,
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
  });

  void setBlacklist({
    required String devoteeId,
    required bool blacklisted,
    String? reason,
  });
}

abstract class IssuanceRepository {
  List<IssuanceRecord> get issuances;
  List<SettlementPayment> get payments;

  IssuanceRecord issue({
    required String devoteeId,
    required String coordinatorName,
    required List<CartLine> lines,
  });

  SettlementPreview previewSettlement({
    required String issuanceId,
    required Map<String, int> returnedQty,
    required double amountPaid,
  });

  SettlementPayment settle({
    required String issuanceId,
    required String coordinatorName,
    required Map<String, int> returnedQty,
    required double amountPaid,
    required PaymentMode paymentMode,
    String? transactionRef,
  });
}

abstract class ReportRepository {
  MarathonReport report({required DateTime from, required DateTime to});

  String reportCsv({required DateTime from, required DateTime to});
}

abstract class AuthRepository {
  Session? get session;

  void login({required UserRole role, required String pin});

  void logout();
}

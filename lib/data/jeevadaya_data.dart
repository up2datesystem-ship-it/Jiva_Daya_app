import '../../domain/models/catalog_item.dart';
import '../../domain/models/devotee.dart';
import '../../domain/models/issuance_record.dart';
import '../../domain/models/settlement_payment.dart';
import '../../domain/models/stock_order.dart';
import '../../domain/session.dart';

class JeevadayaData {
  const JeevadayaData({
    required this.items,
    required this.orders,
    required this.devotees,
    required this.issuances,
    required this.payments,
    required this.nextIssuance,
    required this.nextReceipt,
    required this.nextOrder,
    this.session,
  });

  final List<CatalogItem> items;
  final List<StockOrder> orders;
  final List<Devotee> devotees;
  final List<IssuanceRecord> issuances;
  final List<SettlementPayment> payments;
  final int nextIssuance;
  final int nextReceipt;
  final int nextOrder;
  final Session? session;

  JeevadayaData copyWith({
    List<CatalogItem>? items,
    List<StockOrder>? orders,
    List<Devotee>? devotees,
    List<IssuanceRecord>? issuances,
    List<SettlementPayment>? payments,
    int? nextIssuance,
    int? nextReceipt,
    int? nextOrder,
    Session? session,
    bool clearSession = false,
  }) {
    return JeevadayaData(
      items: items ?? this.items,
      orders: orders ?? this.orders,
      devotees: devotees ?? this.devotees,
      issuances: issuances ?? this.issuances,
      payments: payments ?? this.payments,
      nextIssuance: nextIssuance ?? this.nextIssuance,
      nextReceipt: nextReceipt ?? this.nextReceipt,
      nextOrder: nextOrder ?? this.nextOrder,
      session: clearSession ? null : (session ?? this.session),
    );
  }
}

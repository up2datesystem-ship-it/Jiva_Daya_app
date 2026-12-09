import '../../core/constants/enums.dart';
import '../../core/utils/formatters.dart';
import '../../data/jeevadaya_data.dart';

class LiveMetrics {
  const LiveMetrics({
    required this.netBooks,
    required this.laxmiCollected,
    required this.pendingCredit,
    required this.lowStock,
  });

  final int netBooks;
  final double laxmiCollected;
  final double pendingCredit;
  final int lowStock;
}

class ActivityEntry {
  const ActivityEntry({
    required this.at,
    required this.title,
    required this.detail,
  });

  final DateTime at;
  final String title;
  final String detail;
}

LiveMetrics liveMetrics(JeevadayaData data) {
  var netBooks = 0;
  for (final issuance in data.issuances) {
    for (final line in issuance.items) {
      if (line.category == ItemCategory.book) {
        netBooks += line.qtyIssued - line.qtyReturned;
      }
    }
  }
  final laxmi = data.payments.fold<double>(0, (sum, payment) => sum + payment.amountPaid);
  final pending = data.devotees.fold<double>(0, (sum, devotee) => sum + devotee.currentPendingDue);
  final lowStock = data.items.where((item) => item.availableStock <= item.lowStockThreshold).length;
  return LiveMetrics(
    netBooks: netBooks,
    laxmiCollected: roundMoney(laxmi),
    pendingCredit: roundMoney(pending),
    lowStock: lowStock,
  );
}

List<ActivityEntry> recentActivity(JeevadayaData data) {
  final entries = <ActivityEntry>[
    for (final issuance in data.issuances)
      ActivityEntry(
        at: issuance.issuedAt,
        title: issuance.id,
        detail:
            '${issuance.devoteeName} · ${inr(issuance.remainingBalance)} due · ${issuanceStatusLabel(issuance.status)}',
      ),
    for (final payment in data.payments)
      ActivityEntry(
        at: payment.paidAt,
        title: payment.receiptNumber,
        detail:
            '${payment.devoteeName} · paid ${inr(payment.amountPaid)} · balance ${inr(payment.balanceAfterPayment)}',
      ),
  ]..sort((a, b) => b.at.compareTo(a.at));
  if (entries.length <= 8) return entries;
  return entries.sublist(0, 8);
}

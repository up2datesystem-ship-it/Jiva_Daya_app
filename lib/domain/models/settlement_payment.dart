import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/constants/enums.dart';

part 'settlement_payment.freezed.dart';
part 'settlement_payment.g.dart';

@freezed
abstract class ReturnedItemSummary with _$ReturnedItemSummary {
  const factory ReturnedItemSummary({
    required String itemId,
    required String title,
    required int qty,
    required double unitSellingPrice,
  }) = _ReturnedItemSummary;

  factory ReturnedItemSummary.fromJson(Map<String, dynamic> json) =>
      _$ReturnedItemSummaryFromJson(json);
}

@freezed
abstract class SettlementPayment with _$SettlementPayment {
  const factory SettlementPayment({
    required String id,
    required String receiptNumber,
    required String issuanceId,
    required String devoteeId,
    required String devoteeName,
    required String devoteePhone,
    required List<ReturnedItemSummary> returnedItemsSnapshot,
    required double grossAmount,
    required double returnedValue,
    required double netPayable,
    required double amountPaid,
    required double previousPaidTotal,
    required double balanceAfterPayment,
    required PaymentMode paymentMode,
    String? transactionRef,
    required String collectedByCoordinatorName,
    required DateTime paidAt,
  }) = _SettlementPayment;

  factory SettlementPayment.fromJson(Map<String, dynamic> json) =>
      _$SettlementPaymentFromJson(json);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settlement_payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ReturnedItemSummary _$ReturnedItemSummaryFromJson(Map<String, dynamic> json) =>
    _ReturnedItemSummary(
      itemId: json['itemId'] as String,
      title: json['title'] as String,
      qty: (json['qty'] as num).toInt(),
      unitSellingPrice: (json['unitSellingPrice'] as num).toDouble(),
    );

Map<String, dynamic> _$ReturnedItemSummaryToJson(
  _ReturnedItemSummary instance,
) => <String, dynamic>{
  'itemId': instance.itemId,
  'title': instance.title,
  'qty': instance.qty,
  'unitSellingPrice': instance.unitSellingPrice,
};

_SettlementPayment _$SettlementPaymentFromJson(Map<String, dynamic> json) =>
    _SettlementPayment(
      id: json['id'] as String,
      receiptNumber: json['receiptNumber'] as String,
      issuanceId: json['issuanceId'] as String,
      devoteeId: json['devoteeId'] as String,
      devoteeName: json['devoteeName'] as String,
      devoteePhone: json['devoteePhone'] as String,
      returnedItemsSnapshot: (json['returnedItemsSnapshot'] as List<dynamic>)
          .map((e) => ReturnedItemSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
      grossAmount: (json['grossAmount'] as num).toDouble(),
      returnedValue: (json['returnedValue'] as num).toDouble(),
      netPayable: (json['netPayable'] as num).toDouble(),
      amountPaid: (json['amountPaid'] as num).toDouble(),
      previousPaidTotal: (json['previousPaidTotal'] as num).toDouble(),
      balanceAfterPayment: (json['balanceAfterPayment'] as num).toDouble(),
      paymentMode: $enumDecode(_$PaymentModeEnumMap, json['paymentMode']),
      transactionRef: json['transactionRef'] as String?,
      collectedByCoordinatorName: json['collectedByCoordinatorName'] as String,
      paidAt: DateTime.parse(json['paidAt'] as String),
    );

Map<String, dynamic> _$SettlementPaymentToJson(_SettlementPayment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'receiptNumber': instance.receiptNumber,
      'issuanceId': instance.issuanceId,
      'devoteeId': instance.devoteeId,
      'devoteeName': instance.devoteeName,
      'devoteePhone': instance.devoteePhone,
      'returnedItemsSnapshot': instance.returnedItemsSnapshot
          .map((e) => e.toJson())
          .toList(),
      'grossAmount': instance.grossAmount,
      'returnedValue': instance.returnedValue,
      'netPayable': instance.netPayable,
      'amountPaid': instance.amountPaid,
      'previousPaidTotal': instance.previousPaidTotal,
      'balanceAfterPayment': instance.balanceAfterPayment,
      'paymentMode': _$PaymentModeEnumMap[instance.paymentMode]!,
      'transactionRef': instance.transactionRef,
      'collectedByCoordinatorName': instance.collectedByCoordinatorName,
      'paidAt': instance.paidAt.toIso8601String(),
    };

const _$PaymentModeEnumMap = {
  PaymentMode.cash: 'cash',
  PaymentMode.upi: 'upi',
  PaymentMode.bankTransfer: 'bankTransfer',
};

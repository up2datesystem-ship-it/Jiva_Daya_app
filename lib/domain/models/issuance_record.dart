import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/constants/enums.dart';

part 'issuance_record.freezed.dart';
part 'issuance_record.g.dart';

@freezed
abstract class IssuanceLineItem with _$IssuanceLineItem {
  const factory IssuanceLineItem({
    required String itemId,
    required String title,
    String? language,
    required ItemCategory category,
    required int qtyIssued,
    @Default(0) int qtyReturned,
    required double unitSellingPrice,
  }) = _IssuanceLineItem;

  factory IssuanceLineItem.fromJson(Map<String, dynamic> json) =>
      _$IssuanceLineItemFromJson(json);
}

@freezed
abstract class IssuanceRecord with _$IssuanceRecord {
  const factory IssuanceRecord({
    required String id,
    required String devoteeId,
    required String devoteeName,
    required String devoteePhone,
    required String issuedByCoordinatorName,
    required DateTime issuedAt,
    required List<IssuanceLineItem> items,
    required double grossAmount,
    required double returnedValue,
    required double netPayable,
    required double totalPaid,
    required double remainingBalance,
    required IssuanceStatus status,
  }) = _IssuanceRecord;

  factory IssuanceRecord.fromJson(Map<String, dynamic> json) =>
      _$IssuanceRecordFromJson(json);
}

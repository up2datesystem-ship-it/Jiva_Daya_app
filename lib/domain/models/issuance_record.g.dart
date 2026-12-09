// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issuance_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_IssuanceLineItem _$IssuanceLineItemFromJson(Map<String, dynamic> json) =>
    _IssuanceLineItem(
      itemId: json['itemId'] as String,
      title: json['title'] as String,
      language: json['language'] as String?,
      category: $enumDecode(_$ItemCategoryEnumMap, json['category']),
      qtyIssued: (json['qtyIssued'] as num).toInt(),
      qtyReturned: (json['qtyReturned'] as num?)?.toInt() ?? 0,
      unitSellingPrice: (json['unitSellingPrice'] as num).toDouble(),
    );

Map<String, dynamic> _$IssuanceLineItemToJson(_IssuanceLineItem instance) =>
    <String, dynamic>{
      'itemId': instance.itemId,
      'title': instance.title,
      'language': instance.language,
      'category': _$ItemCategoryEnumMap[instance.category]!,
      'qtyIssued': instance.qtyIssued,
      'qtyReturned': instance.qtyReturned,
      'unitSellingPrice': instance.unitSellingPrice,
    };

const _$ItemCategoryEnumMap = {
  ItemCategory.book: 'book',
  ItemCategory.gift: 'gift',
};

_IssuanceRecord _$IssuanceRecordFromJson(Map<String, dynamic> json) =>
    _IssuanceRecord(
      id: json['id'] as String,
      devoteeId: json['devoteeId'] as String,
      devoteeName: json['devoteeName'] as String,
      devoteePhone: json['devoteePhone'] as String,
      issuedByCoordinatorName: json['issuedByCoordinatorName'] as String,
      issuedAt: DateTime.parse(json['issuedAt'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => IssuanceLineItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      grossAmount: (json['grossAmount'] as num).toDouble(),
      returnedValue: (json['returnedValue'] as num).toDouble(),
      netPayable: (json['netPayable'] as num).toDouble(),
      totalPaid: (json['totalPaid'] as num).toDouble(),
      remainingBalance: (json['remainingBalance'] as num).toDouble(),
      status: $enumDecode(_$IssuanceStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$IssuanceRecordToJson(_IssuanceRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'devoteeId': instance.devoteeId,
      'devoteeName': instance.devoteeName,
      'devoteePhone': instance.devoteePhone,
      'issuedByCoordinatorName': instance.issuedByCoordinatorName,
      'issuedAt': instance.issuedAt.toIso8601String(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'grossAmount': instance.grossAmount,
      'returnedValue': instance.returnedValue,
      'netPayable': instance.netPayable,
      'totalPaid': instance.totalPaid,
      'remainingBalance': instance.remainingBalance,
      'status': _$IssuanceStatusEnumMap[instance.status]!,
    };

const _$IssuanceStatusEnumMap = {
  IssuanceStatus.issuedUnpaid: 'issuedUnpaid',
  IssuanceStatus.partiallyPaid: 'partiallyPaid',
  IssuanceStatus.settled: 'settled',
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StockOrderItem _$StockOrderItemFromJson(Map<String, dynamic> json) =>
    _StockOrderItem(
      itemId: json['itemId'] as String,
      itemTitle: json['itemTitle'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitCostPrice: (json['unitCostPrice'] as num).toDouble(),
    );

Map<String, dynamic> _$StockOrderItemToJson(_StockOrderItem instance) =>
    <String, dynamic>{
      'itemId': instance.itemId,
      'itemTitle': instance.itemTitle,
      'quantity': instance.quantity,
      'unitCostPrice': instance.unitCostPrice,
    };

_StockOrder _$StockOrderFromJson(Map<String, dynamic> json) => _StockOrder(
  id: json['id'] as String,
  supplierName: json['supplierName'] as String,
  orderDate: DateTime.parse(json['orderDate'] as String),
  receivedDate: json['receivedDate'] == null
      ? null
      : DateTime.parse(json['receivedDate'] as String),
  status: $enumDecode(_$OrderStatusEnumMap, json['status']),
  items: (json['items'] as List<dynamic>)
      .map((e) => StockOrderItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$StockOrderToJson(_StockOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'supplierName': instance.supplierName,
      'orderDate': instance.orderDate.toIso8601String(),
      'receivedDate': instance.receivedDate?.toIso8601String(),
      'status': _$OrderStatusEnumMap[instance.status]!,
      'items': instance.items.map((e) => e.toJson()).toList(),
    };

const _$OrderStatusEnumMap = {
  OrderStatus.ordered: 'ordered',
  OrderStatus.received: 'received',
};

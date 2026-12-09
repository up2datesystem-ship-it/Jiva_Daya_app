import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/constants/enums.dart';

part 'stock_order.freezed.dart';
part 'stock_order.g.dart';

@freezed
abstract class StockOrderItem with _$StockOrderItem {
  const factory StockOrderItem({
    required String itemId,
    required String itemTitle,
    required int quantity,
    required double unitCostPrice,
  }) = _StockOrderItem;

  factory StockOrderItem.fromJson(Map<String, dynamic> json) =>
      _$StockOrderItemFromJson(json);
}

@freezed
abstract class StockOrder with _$StockOrder {
  const factory StockOrder({
    required String id,
    required String supplierName,
    required DateTime orderDate,
    DateTime? receivedDate,
    required OrderStatus status,
    required List<StockOrderItem> items,
  }) = _StockOrder;

  factory StockOrder.fromJson(Map<String, dynamic> json) =>
      _$StockOrderFromJson(json);
}

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../core/constants/enums.dart';

part 'catalog_item.freezed.dart';
part 'catalog_item.g.dart';

@freezed
abstract class CatalogItem with _$CatalogItem {
  const factory CatalogItem({
    required String id,
    required String title,
    required ItemCategory category,
    String? language,
    BookSize? bookSize,
    required double costPrice,
    required double sellingPrice,
    required int availableStock,
    required int issuedOutStock,
    @Default(10) int lowStockThreshold,
  }) = _CatalogItem;

  factory CatalogItem.fromJson(Map<String, dynamic> json) =>
      _$CatalogItemFromJson(json);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CatalogItem _$CatalogItemFromJson(Map<String, dynamic> json) => _CatalogItem(
  id: json['id'] as String,
  title: json['title'] as String,
  category: $enumDecode(_$ItemCategoryEnumMap, json['category']),
  language: json['language'] as String?,
  bookSize: $enumDecodeNullable(_$BookSizeEnumMap, json['bookSize']),
  costPrice: (json['costPrice'] as num).toDouble(),
  sellingPrice: (json['sellingPrice'] as num).toDouble(),
  availableStock: (json['availableStock'] as num).toInt(),
  issuedOutStock: (json['issuedOutStock'] as num).toInt(),
  lowStockThreshold: (json['lowStockThreshold'] as num?)?.toInt() ?? 10,
);

Map<String, dynamic> _$CatalogItemToJson(_CatalogItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'category': _$ItemCategoryEnumMap[instance.category]!,
      'language': instance.language,
      'bookSize': _$BookSizeEnumMap[instance.bookSize],
      'costPrice': instance.costPrice,
      'sellingPrice': instance.sellingPrice,
      'availableStock': instance.availableStock,
      'issuedOutStock': instance.issuedOutStock,
      'lowStockThreshold': instance.lowStockThreshold,
    };

const _$ItemCategoryEnumMap = {
  ItemCategory.book: 'book',
  ItemCategory.gift: 'gift',
};

const _$BookSizeEnumMap = {
  BookSize.mahaBig: 'mahaBig',
  BookSize.big: 'big',
  BookSize.medium: 'medium',
  BookSize.small: 'small',
};

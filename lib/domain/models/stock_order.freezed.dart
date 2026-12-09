// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stock_order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StockOrderItem {

 String get itemId; String get itemTitle; int get quantity; double get unitCostPrice;
/// Create a copy of StockOrderItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockOrderItemCopyWith<StockOrderItem> get copyWith => _$StockOrderItemCopyWithImpl<StockOrderItem>(this as StockOrderItem, _$identity);

  /// Serializes this StockOrderItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockOrderItem&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.itemTitle, itemTitle) || other.itemTitle == itemTitle)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitCostPrice, unitCostPrice) || other.unitCostPrice == unitCostPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,itemTitle,quantity,unitCostPrice);

@override
String toString() {
  return 'StockOrderItem(itemId: $itemId, itemTitle: $itemTitle, quantity: $quantity, unitCostPrice: $unitCostPrice)';
}


}

/// @nodoc
abstract mixin class $StockOrderItemCopyWith<$Res>  {
  factory $StockOrderItemCopyWith(StockOrderItem value, $Res Function(StockOrderItem) _then) = _$StockOrderItemCopyWithImpl;
@useResult
$Res call({
 String itemId, String itemTitle, int quantity, double unitCostPrice
});




}
/// @nodoc
class _$StockOrderItemCopyWithImpl<$Res>
    implements $StockOrderItemCopyWith<$Res> {
  _$StockOrderItemCopyWithImpl(this._self, this._then);

  final StockOrderItem _self;
  final $Res Function(StockOrderItem) _then;

/// Create a copy of StockOrderItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? itemTitle = null,Object? quantity = null,Object? unitCostPrice = null,}) {
  return _then(_self.copyWith(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,itemTitle: null == itemTitle ? _self.itemTitle : itemTitle // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitCostPrice: null == unitCostPrice ? _self.unitCostPrice : unitCostPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [StockOrderItem].
extension StockOrderItemPatterns on StockOrderItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockOrderItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockOrderItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockOrderItem value)  $default,){
final _that = this;
switch (_that) {
case _StockOrderItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockOrderItem value)?  $default,){
final _that = this;
switch (_that) {
case _StockOrderItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemId,  String itemTitle,  int quantity,  double unitCostPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockOrderItem() when $default != null:
return $default(_that.itemId,_that.itemTitle,_that.quantity,_that.unitCostPrice);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemId,  String itemTitle,  int quantity,  double unitCostPrice)  $default,) {final _that = this;
switch (_that) {
case _StockOrderItem():
return $default(_that.itemId,_that.itemTitle,_that.quantity,_that.unitCostPrice);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemId,  String itemTitle,  int quantity,  double unitCostPrice)?  $default,) {final _that = this;
switch (_that) {
case _StockOrderItem() when $default != null:
return $default(_that.itemId,_that.itemTitle,_that.quantity,_that.unitCostPrice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StockOrderItem implements StockOrderItem {
  const _StockOrderItem({required this.itemId, required this.itemTitle, required this.quantity, required this.unitCostPrice});
  factory _StockOrderItem.fromJson(Map<String, dynamic> json) => _$StockOrderItemFromJson(json);

@override final  String itemId;
@override final  String itemTitle;
@override final  int quantity;
@override final  double unitCostPrice;

/// Create a copy of StockOrderItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockOrderItemCopyWith<_StockOrderItem> get copyWith => __$StockOrderItemCopyWithImpl<_StockOrderItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StockOrderItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockOrderItem&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.itemTitle, itemTitle) || other.itemTitle == itemTitle)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitCostPrice, unitCostPrice) || other.unitCostPrice == unitCostPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,itemTitle,quantity,unitCostPrice);

@override
String toString() {
  return 'StockOrderItem(itemId: $itemId, itemTitle: $itemTitle, quantity: $quantity, unitCostPrice: $unitCostPrice)';
}


}

/// @nodoc
abstract mixin class _$StockOrderItemCopyWith<$Res> implements $StockOrderItemCopyWith<$Res> {
  factory _$StockOrderItemCopyWith(_StockOrderItem value, $Res Function(_StockOrderItem) _then) = __$StockOrderItemCopyWithImpl;
@override @useResult
$Res call({
 String itemId, String itemTitle, int quantity, double unitCostPrice
});




}
/// @nodoc
class __$StockOrderItemCopyWithImpl<$Res>
    implements _$StockOrderItemCopyWith<$Res> {
  __$StockOrderItemCopyWithImpl(this._self, this._then);

  final _StockOrderItem _self;
  final $Res Function(_StockOrderItem) _then;

/// Create a copy of StockOrderItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? itemTitle = null,Object? quantity = null,Object? unitCostPrice = null,}) {
  return _then(_StockOrderItem(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,itemTitle: null == itemTitle ? _self.itemTitle : itemTitle // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitCostPrice: null == unitCostPrice ? _self.unitCostPrice : unitCostPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$StockOrder {

 String get id; String get supplierName; DateTime get orderDate; DateTime? get receivedDate; OrderStatus get status; List<StockOrderItem> get items;
/// Create a copy of StockOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StockOrderCopyWith<StockOrder> get copyWith => _$StockOrderCopyWithImpl<StockOrder>(this as StockOrder, _$identity);

  /// Serializes this StockOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StockOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&(identical(other.receivedDate, receivedDate) || other.receivedDate == receivedDate)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,supplierName,orderDate,receivedDate,status,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'StockOrder(id: $id, supplierName: $supplierName, orderDate: $orderDate, receivedDate: $receivedDate, status: $status, items: $items)';
}


}

/// @nodoc
abstract mixin class $StockOrderCopyWith<$Res>  {
  factory $StockOrderCopyWith(StockOrder value, $Res Function(StockOrder) _then) = _$StockOrderCopyWithImpl;
@useResult
$Res call({
 String id, String supplierName, DateTime orderDate, DateTime? receivedDate, OrderStatus status, List<StockOrderItem> items
});




}
/// @nodoc
class _$StockOrderCopyWithImpl<$Res>
    implements $StockOrderCopyWith<$Res> {
  _$StockOrderCopyWithImpl(this._self, this._then);

  final StockOrder _self;
  final $Res Function(StockOrder) _then;

/// Create a copy of StockOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? supplierName = null,Object? orderDate = null,Object? receivedDate = freezed,Object? status = null,Object? items = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,supplierName: null == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String,orderDate: null == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as DateTime,receivedDate: freezed == receivedDate ? _self.receivedDate : receivedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<StockOrderItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [StockOrder].
extension StockOrderPatterns on StockOrder {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StockOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StockOrder() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StockOrder value)  $default,){
final _that = this;
switch (_that) {
case _StockOrder():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StockOrder value)?  $default,){
final _that = this;
switch (_that) {
case _StockOrder() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String supplierName,  DateTime orderDate,  DateTime? receivedDate,  OrderStatus status,  List<StockOrderItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StockOrder() when $default != null:
return $default(_that.id,_that.supplierName,_that.orderDate,_that.receivedDate,_that.status,_that.items);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String supplierName,  DateTime orderDate,  DateTime? receivedDate,  OrderStatus status,  List<StockOrderItem> items)  $default,) {final _that = this;
switch (_that) {
case _StockOrder():
return $default(_that.id,_that.supplierName,_that.orderDate,_that.receivedDate,_that.status,_that.items);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String supplierName,  DateTime orderDate,  DateTime? receivedDate,  OrderStatus status,  List<StockOrderItem> items)?  $default,) {final _that = this;
switch (_that) {
case _StockOrder() when $default != null:
return $default(_that.id,_that.supplierName,_that.orderDate,_that.receivedDate,_that.status,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StockOrder implements StockOrder {
  const _StockOrder({required this.id, required this.supplierName, required this.orderDate, this.receivedDate, required this.status, required final  List<StockOrderItem> items}): _items = items;
  factory _StockOrder.fromJson(Map<String, dynamic> json) => _$StockOrderFromJson(json);

@override final  String id;
@override final  String supplierName;
@override final  DateTime orderDate;
@override final  DateTime? receivedDate;
@override final  OrderStatus status;
 final  List<StockOrderItem> _items;
@override List<StockOrderItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of StockOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StockOrderCopyWith<_StockOrder> get copyWith => __$StockOrderCopyWithImpl<_StockOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StockOrderToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _StockOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.supplierName, supplierName) || other.supplierName == supplierName)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&(identical(other.receivedDate, receivedDate) || other.receivedDate == receivedDate)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,supplierName,orderDate,receivedDate,status,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'StockOrder(id: $id, supplierName: $supplierName, orderDate: $orderDate, receivedDate: $receivedDate, status: $status, items: $items)';
}


}

/// @nodoc
abstract mixin class _$StockOrderCopyWith<$Res> implements $StockOrderCopyWith<$Res> {
  factory _$StockOrderCopyWith(_StockOrder value, $Res Function(_StockOrder) _then) = __$StockOrderCopyWithImpl;
@override @useResult
$Res call({
 String id, String supplierName, DateTime orderDate, DateTime? receivedDate, OrderStatus status, List<StockOrderItem> items
});




}
/// @nodoc
class __$StockOrderCopyWithImpl<$Res>
    implements _$StockOrderCopyWith<$Res> {
  __$StockOrderCopyWithImpl(this._self, this._then);

  final _StockOrder _self;
  final $Res Function(_StockOrder) _then;

/// Create a copy of StockOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? supplierName = null,Object? orderDate = null,Object? receivedDate = freezed,Object? status = null,Object? items = null,}) {
  return _then(_StockOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,supplierName: null == supplierName ? _self.supplierName : supplierName // ignore: cast_nullable_to_non_nullable
as String,orderDate: null == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as DateTime,receivedDate: freezed == receivedDate ? _self.receivedDate : receivedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<StockOrderItem>,
  ));
}


}

// dart format on

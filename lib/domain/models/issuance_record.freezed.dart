// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'issuance_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IssuanceLineItem {

 String get itemId; String get title; String? get language; ItemCategory get category; int get qtyIssued; int get qtyReturned; double get unitSellingPrice;
/// Create a copy of IssuanceLineItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IssuanceLineItemCopyWith<IssuanceLineItem> get copyWith => _$IssuanceLineItemCopyWithImpl<IssuanceLineItem>(this as IssuanceLineItem, _$identity);

  /// Serializes this IssuanceLineItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IssuanceLineItem&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.title, title) || other.title == title)&&(identical(other.language, language) || other.language == language)&&(identical(other.category, category) || other.category == category)&&(identical(other.qtyIssued, qtyIssued) || other.qtyIssued == qtyIssued)&&(identical(other.qtyReturned, qtyReturned) || other.qtyReturned == qtyReturned)&&(identical(other.unitSellingPrice, unitSellingPrice) || other.unitSellingPrice == unitSellingPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,title,language,category,qtyIssued,qtyReturned,unitSellingPrice);

@override
String toString() {
  return 'IssuanceLineItem(itemId: $itemId, title: $title, language: $language, category: $category, qtyIssued: $qtyIssued, qtyReturned: $qtyReturned, unitSellingPrice: $unitSellingPrice)';
}


}

/// @nodoc
abstract mixin class $IssuanceLineItemCopyWith<$Res>  {
  factory $IssuanceLineItemCopyWith(IssuanceLineItem value, $Res Function(IssuanceLineItem) _then) = _$IssuanceLineItemCopyWithImpl;
@useResult
$Res call({
 String itemId, String title, String? language, ItemCategory category, int qtyIssued, int qtyReturned, double unitSellingPrice
});




}
/// @nodoc
class _$IssuanceLineItemCopyWithImpl<$Res>
    implements $IssuanceLineItemCopyWith<$Res> {
  _$IssuanceLineItemCopyWithImpl(this._self, this._then);

  final IssuanceLineItem _self;
  final $Res Function(IssuanceLineItem) _then;

/// Create a copy of IssuanceLineItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? title = null,Object? language = freezed,Object? category = null,Object? qtyIssued = null,Object? qtyReturned = null,Object? unitSellingPrice = null,}) {
  return _then(_self.copyWith(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,qtyIssued: null == qtyIssued ? _self.qtyIssued : qtyIssued // ignore: cast_nullable_to_non_nullable
as int,qtyReturned: null == qtyReturned ? _self.qtyReturned : qtyReturned // ignore: cast_nullable_to_non_nullable
as int,unitSellingPrice: null == unitSellingPrice ? _self.unitSellingPrice : unitSellingPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [IssuanceLineItem].
extension IssuanceLineItemPatterns on IssuanceLineItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IssuanceLineItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IssuanceLineItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IssuanceLineItem value)  $default,){
final _that = this;
switch (_that) {
case _IssuanceLineItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IssuanceLineItem value)?  $default,){
final _that = this;
switch (_that) {
case _IssuanceLineItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemId,  String title,  String? language,  ItemCategory category,  int qtyIssued,  int qtyReturned,  double unitSellingPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IssuanceLineItem() when $default != null:
return $default(_that.itemId,_that.title,_that.language,_that.category,_that.qtyIssued,_that.qtyReturned,_that.unitSellingPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemId,  String title,  String? language,  ItemCategory category,  int qtyIssued,  int qtyReturned,  double unitSellingPrice)  $default,) {final _that = this;
switch (_that) {
case _IssuanceLineItem():
return $default(_that.itemId,_that.title,_that.language,_that.category,_that.qtyIssued,_that.qtyReturned,_that.unitSellingPrice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemId,  String title,  String? language,  ItemCategory category,  int qtyIssued,  int qtyReturned,  double unitSellingPrice)?  $default,) {final _that = this;
switch (_that) {
case _IssuanceLineItem() when $default != null:
return $default(_that.itemId,_that.title,_that.language,_that.category,_that.qtyIssued,_that.qtyReturned,_that.unitSellingPrice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IssuanceLineItem implements IssuanceLineItem {
  const _IssuanceLineItem({required this.itemId, required this.title, this.language, required this.category, required this.qtyIssued, this.qtyReturned = 0, required this.unitSellingPrice});
  factory _IssuanceLineItem.fromJson(Map<String, dynamic> json) => _$IssuanceLineItemFromJson(json);

@override final  String itemId;
@override final  String title;
@override final  String? language;
@override final  ItemCategory category;
@override final  int qtyIssued;
@override@JsonKey() final  int qtyReturned;
@override final  double unitSellingPrice;

/// Create a copy of IssuanceLineItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IssuanceLineItemCopyWith<_IssuanceLineItem> get copyWith => __$IssuanceLineItemCopyWithImpl<_IssuanceLineItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IssuanceLineItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IssuanceLineItem&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.title, title) || other.title == title)&&(identical(other.language, language) || other.language == language)&&(identical(other.category, category) || other.category == category)&&(identical(other.qtyIssued, qtyIssued) || other.qtyIssued == qtyIssued)&&(identical(other.qtyReturned, qtyReturned) || other.qtyReturned == qtyReturned)&&(identical(other.unitSellingPrice, unitSellingPrice) || other.unitSellingPrice == unitSellingPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,title,language,category,qtyIssued,qtyReturned,unitSellingPrice);

@override
String toString() {
  return 'IssuanceLineItem(itemId: $itemId, title: $title, language: $language, category: $category, qtyIssued: $qtyIssued, qtyReturned: $qtyReturned, unitSellingPrice: $unitSellingPrice)';
}


}

/// @nodoc
abstract mixin class _$IssuanceLineItemCopyWith<$Res> implements $IssuanceLineItemCopyWith<$Res> {
  factory _$IssuanceLineItemCopyWith(_IssuanceLineItem value, $Res Function(_IssuanceLineItem) _then) = __$IssuanceLineItemCopyWithImpl;
@override @useResult
$Res call({
 String itemId, String title, String? language, ItemCategory category, int qtyIssued, int qtyReturned, double unitSellingPrice
});




}
/// @nodoc
class __$IssuanceLineItemCopyWithImpl<$Res>
    implements _$IssuanceLineItemCopyWith<$Res> {
  __$IssuanceLineItemCopyWithImpl(this._self, this._then);

  final _IssuanceLineItem _self;
  final $Res Function(_IssuanceLineItem) _then;

/// Create a copy of IssuanceLineItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? title = null,Object? language = freezed,Object? category = null,Object? qtyIssued = null,Object? qtyReturned = null,Object? unitSellingPrice = null,}) {
  return _then(_IssuanceLineItem(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ItemCategory,qtyIssued: null == qtyIssued ? _self.qtyIssued : qtyIssued // ignore: cast_nullable_to_non_nullable
as int,qtyReturned: null == qtyReturned ? _self.qtyReturned : qtyReturned // ignore: cast_nullable_to_non_nullable
as int,unitSellingPrice: null == unitSellingPrice ? _self.unitSellingPrice : unitSellingPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$IssuanceRecord {

 String get id; String get devoteeId; String get devoteeName; String get devoteePhone; String get issuedByCoordinatorName; DateTime get issuedAt; List<IssuanceLineItem> get items; double get grossAmount; double get returnedValue; double get netPayable; double get totalPaid; double get remainingBalance; IssuanceStatus get status;
/// Create a copy of IssuanceRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IssuanceRecordCopyWith<IssuanceRecord> get copyWith => _$IssuanceRecordCopyWithImpl<IssuanceRecord>(this as IssuanceRecord, _$identity);

  /// Serializes this IssuanceRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IssuanceRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.devoteeId, devoteeId) || other.devoteeId == devoteeId)&&(identical(other.devoteeName, devoteeName) || other.devoteeName == devoteeName)&&(identical(other.devoteePhone, devoteePhone) || other.devoteePhone == devoteePhone)&&(identical(other.issuedByCoordinatorName, issuedByCoordinatorName) || other.issuedByCoordinatorName == issuedByCoordinatorName)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.grossAmount, grossAmount) || other.grossAmount == grossAmount)&&(identical(other.returnedValue, returnedValue) || other.returnedValue == returnedValue)&&(identical(other.netPayable, netPayable) || other.netPayable == netPayable)&&(identical(other.totalPaid, totalPaid) || other.totalPaid == totalPaid)&&(identical(other.remainingBalance, remainingBalance) || other.remainingBalance == remainingBalance)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,devoteeId,devoteeName,devoteePhone,issuedByCoordinatorName,issuedAt,const DeepCollectionEquality().hash(items),grossAmount,returnedValue,netPayable,totalPaid,remainingBalance,status);

@override
String toString() {
  return 'IssuanceRecord(id: $id, devoteeId: $devoteeId, devoteeName: $devoteeName, devoteePhone: $devoteePhone, issuedByCoordinatorName: $issuedByCoordinatorName, issuedAt: $issuedAt, items: $items, grossAmount: $grossAmount, returnedValue: $returnedValue, netPayable: $netPayable, totalPaid: $totalPaid, remainingBalance: $remainingBalance, status: $status)';
}


}

/// @nodoc
abstract mixin class $IssuanceRecordCopyWith<$Res>  {
  factory $IssuanceRecordCopyWith(IssuanceRecord value, $Res Function(IssuanceRecord) _then) = _$IssuanceRecordCopyWithImpl;
@useResult
$Res call({
 String id, String devoteeId, String devoteeName, String devoteePhone, String issuedByCoordinatorName, DateTime issuedAt, List<IssuanceLineItem> items, double grossAmount, double returnedValue, double netPayable, double totalPaid, double remainingBalance, IssuanceStatus status
});




}
/// @nodoc
class _$IssuanceRecordCopyWithImpl<$Res>
    implements $IssuanceRecordCopyWith<$Res> {
  _$IssuanceRecordCopyWithImpl(this._self, this._then);

  final IssuanceRecord _self;
  final $Res Function(IssuanceRecord) _then;

/// Create a copy of IssuanceRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? devoteeId = null,Object? devoteeName = null,Object? devoteePhone = null,Object? issuedByCoordinatorName = null,Object? issuedAt = null,Object? items = null,Object? grossAmount = null,Object? returnedValue = null,Object? netPayable = null,Object? totalPaid = null,Object? remainingBalance = null,Object? status = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,devoteeId: null == devoteeId ? _self.devoteeId : devoteeId // ignore: cast_nullable_to_non_nullable
as String,devoteeName: null == devoteeName ? _self.devoteeName : devoteeName // ignore: cast_nullable_to_non_nullable
as String,devoteePhone: null == devoteePhone ? _self.devoteePhone : devoteePhone // ignore: cast_nullable_to_non_nullable
as String,issuedByCoordinatorName: null == issuedByCoordinatorName ? _self.issuedByCoordinatorName : issuedByCoordinatorName // ignore: cast_nullable_to_non_nullable
as String,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<IssuanceLineItem>,grossAmount: null == grossAmount ? _self.grossAmount : grossAmount // ignore: cast_nullable_to_non_nullable
as double,returnedValue: null == returnedValue ? _self.returnedValue : returnedValue // ignore: cast_nullable_to_non_nullable
as double,netPayable: null == netPayable ? _self.netPayable : netPayable // ignore: cast_nullable_to_non_nullable
as double,totalPaid: null == totalPaid ? _self.totalPaid : totalPaid // ignore: cast_nullable_to_non_nullable
as double,remainingBalance: null == remainingBalance ? _self.remainingBalance : remainingBalance // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IssuanceStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [IssuanceRecord].
extension IssuanceRecordPatterns on IssuanceRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IssuanceRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IssuanceRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IssuanceRecord value)  $default,){
final _that = this;
switch (_that) {
case _IssuanceRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IssuanceRecord value)?  $default,){
final _that = this;
switch (_that) {
case _IssuanceRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String devoteeId,  String devoteeName,  String devoteePhone,  String issuedByCoordinatorName,  DateTime issuedAt,  List<IssuanceLineItem> items,  double grossAmount,  double returnedValue,  double netPayable,  double totalPaid,  double remainingBalance,  IssuanceStatus status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IssuanceRecord() when $default != null:
return $default(_that.id,_that.devoteeId,_that.devoteeName,_that.devoteePhone,_that.issuedByCoordinatorName,_that.issuedAt,_that.items,_that.grossAmount,_that.returnedValue,_that.netPayable,_that.totalPaid,_that.remainingBalance,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String devoteeId,  String devoteeName,  String devoteePhone,  String issuedByCoordinatorName,  DateTime issuedAt,  List<IssuanceLineItem> items,  double grossAmount,  double returnedValue,  double netPayable,  double totalPaid,  double remainingBalance,  IssuanceStatus status)  $default,) {final _that = this;
switch (_that) {
case _IssuanceRecord():
return $default(_that.id,_that.devoteeId,_that.devoteeName,_that.devoteePhone,_that.issuedByCoordinatorName,_that.issuedAt,_that.items,_that.grossAmount,_that.returnedValue,_that.netPayable,_that.totalPaid,_that.remainingBalance,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String devoteeId,  String devoteeName,  String devoteePhone,  String issuedByCoordinatorName,  DateTime issuedAt,  List<IssuanceLineItem> items,  double grossAmount,  double returnedValue,  double netPayable,  double totalPaid,  double remainingBalance,  IssuanceStatus status)?  $default,) {final _that = this;
switch (_that) {
case _IssuanceRecord() when $default != null:
return $default(_that.id,_that.devoteeId,_that.devoteeName,_that.devoteePhone,_that.issuedByCoordinatorName,_that.issuedAt,_that.items,_that.grossAmount,_that.returnedValue,_that.netPayable,_that.totalPaid,_that.remainingBalance,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IssuanceRecord implements IssuanceRecord {
  const _IssuanceRecord({required this.id, required this.devoteeId, required this.devoteeName, required this.devoteePhone, required this.issuedByCoordinatorName, required this.issuedAt, required final  List<IssuanceLineItem> items, required this.grossAmount, required this.returnedValue, required this.netPayable, required this.totalPaid, required this.remainingBalance, required this.status}): _items = items;
  factory _IssuanceRecord.fromJson(Map<String, dynamic> json) => _$IssuanceRecordFromJson(json);

@override final  String id;
@override final  String devoteeId;
@override final  String devoteeName;
@override final  String devoteePhone;
@override final  String issuedByCoordinatorName;
@override final  DateTime issuedAt;
 final  List<IssuanceLineItem> _items;
@override List<IssuanceLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  double grossAmount;
@override final  double returnedValue;
@override final  double netPayable;
@override final  double totalPaid;
@override final  double remainingBalance;
@override final  IssuanceStatus status;

/// Create a copy of IssuanceRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IssuanceRecordCopyWith<_IssuanceRecord> get copyWith => __$IssuanceRecordCopyWithImpl<_IssuanceRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IssuanceRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IssuanceRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.devoteeId, devoteeId) || other.devoteeId == devoteeId)&&(identical(other.devoteeName, devoteeName) || other.devoteeName == devoteeName)&&(identical(other.devoteePhone, devoteePhone) || other.devoteePhone == devoteePhone)&&(identical(other.issuedByCoordinatorName, issuedByCoordinatorName) || other.issuedByCoordinatorName == issuedByCoordinatorName)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.grossAmount, grossAmount) || other.grossAmount == grossAmount)&&(identical(other.returnedValue, returnedValue) || other.returnedValue == returnedValue)&&(identical(other.netPayable, netPayable) || other.netPayable == netPayable)&&(identical(other.totalPaid, totalPaid) || other.totalPaid == totalPaid)&&(identical(other.remainingBalance, remainingBalance) || other.remainingBalance == remainingBalance)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,devoteeId,devoteeName,devoteePhone,issuedByCoordinatorName,issuedAt,const DeepCollectionEquality().hash(_items),grossAmount,returnedValue,netPayable,totalPaid,remainingBalance,status);

@override
String toString() {
  return 'IssuanceRecord(id: $id, devoteeId: $devoteeId, devoteeName: $devoteeName, devoteePhone: $devoteePhone, issuedByCoordinatorName: $issuedByCoordinatorName, issuedAt: $issuedAt, items: $items, grossAmount: $grossAmount, returnedValue: $returnedValue, netPayable: $netPayable, totalPaid: $totalPaid, remainingBalance: $remainingBalance, status: $status)';
}


}

/// @nodoc
abstract mixin class _$IssuanceRecordCopyWith<$Res> implements $IssuanceRecordCopyWith<$Res> {
  factory _$IssuanceRecordCopyWith(_IssuanceRecord value, $Res Function(_IssuanceRecord) _then) = __$IssuanceRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String devoteeId, String devoteeName, String devoteePhone, String issuedByCoordinatorName, DateTime issuedAt, List<IssuanceLineItem> items, double grossAmount, double returnedValue, double netPayable, double totalPaid, double remainingBalance, IssuanceStatus status
});




}
/// @nodoc
class __$IssuanceRecordCopyWithImpl<$Res>
    implements _$IssuanceRecordCopyWith<$Res> {
  __$IssuanceRecordCopyWithImpl(this._self, this._then);

  final _IssuanceRecord _self;
  final $Res Function(_IssuanceRecord) _then;

/// Create a copy of IssuanceRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? devoteeId = null,Object? devoteeName = null,Object? devoteePhone = null,Object? issuedByCoordinatorName = null,Object? issuedAt = null,Object? items = null,Object? grossAmount = null,Object? returnedValue = null,Object? netPayable = null,Object? totalPaid = null,Object? remainingBalance = null,Object? status = null,}) {
  return _then(_IssuanceRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,devoteeId: null == devoteeId ? _self.devoteeId : devoteeId // ignore: cast_nullable_to_non_nullable
as String,devoteeName: null == devoteeName ? _self.devoteeName : devoteeName // ignore: cast_nullable_to_non_nullable
as String,devoteePhone: null == devoteePhone ? _self.devoteePhone : devoteePhone // ignore: cast_nullable_to_non_nullable
as String,issuedByCoordinatorName: null == issuedByCoordinatorName ? _self.issuedByCoordinatorName : issuedByCoordinatorName // ignore: cast_nullable_to_non_nullable
as String,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<IssuanceLineItem>,grossAmount: null == grossAmount ? _self.grossAmount : grossAmount // ignore: cast_nullable_to_non_nullable
as double,returnedValue: null == returnedValue ? _self.returnedValue : returnedValue // ignore: cast_nullable_to_non_nullable
as double,netPayable: null == netPayable ? _self.netPayable : netPayable // ignore: cast_nullable_to_non_nullable
as double,totalPaid: null == totalPaid ? _self.totalPaid : totalPaid // ignore: cast_nullable_to_non_nullable
as double,remainingBalance: null == remainingBalance ? _self.remainingBalance : remainingBalance // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IssuanceStatus,
  ));
}


}

// dart format on

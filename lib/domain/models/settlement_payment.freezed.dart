// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settlement_payment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReturnedItemSummary {

 String get itemId; String get title; int get qty; double get unitSellingPrice;
/// Create a copy of ReturnedItemSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReturnedItemSummaryCopyWith<ReturnedItemSummary> get copyWith => _$ReturnedItemSummaryCopyWithImpl<ReturnedItemSummary>(this as ReturnedItemSummary, _$identity);

  /// Serializes this ReturnedItemSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnedItemSummary&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.title, title) || other.title == title)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.unitSellingPrice, unitSellingPrice) || other.unitSellingPrice == unitSellingPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,title,qty,unitSellingPrice);

@override
String toString() {
  return 'ReturnedItemSummary(itemId: $itemId, title: $title, qty: $qty, unitSellingPrice: $unitSellingPrice)';
}


}

/// @nodoc
abstract mixin class $ReturnedItemSummaryCopyWith<$Res>  {
  factory $ReturnedItemSummaryCopyWith(ReturnedItemSummary value, $Res Function(ReturnedItemSummary) _then) = _$ReturnedItemSummaryCopyWithImpl;
@useResult
$Res call({
 String itemId, String title, int qty, double unitSellingPrice
});




}
/// @nodoc
class _$ReturnedItemSummaryCopyWithImpl<$Res>
    implements $ReturnedItemSummaryCopyWith<$Res> {
  _$ReturnedItemSummaryCopyWithImpl(this._self, this._then);

  final ReturnedItemSummary _self;
  final $Res Function(ReturnedItemSummary) _then;

/// Create a copy of ReturnedItemSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? title = null,Object? qty = null,Object? unitSellingPrice = null,}) {
  return _then(_self.copyWith(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,unitSellingPrice: null == unitSellingPrice ? _self.unitSellingPrice : unitSellingPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ReturnedItemSummary].
extension ReturnedItemSummaryPatterns on ReturnedItemSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReturnedItemSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReturnedItemSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReturnedItemSummary value)  $default,){
final _that = this;
switch (_that) {
case _ReturnedItemSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReturnedItemSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ReturnedItemSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemId,  String title,  int qty,  double unitSellingPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReturnedItemSummary() when $default != null:
return $default(_that.itemId,_that.title,_that.qty,_that.unitSellingPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemId,  String title,  int qty,  double unitSellingPrice)  $default,) {final _that = this;
switch (_that) {
case _ReturnedItemSummary():
return $default(_that.itemId,_that.title,_that.qty,_that.unitSellingPrice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemId,  String title,  int qty,  double unitSellingPrice)?  $default,) {final _that = this;
switch (_that) {
case _ReturnedItemSummary() when $default != null:
return $default(_that.itemId,_that.title,_that.qty,_that.unitSellingPrice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReturnedItemSummary implements ReturnedItemSummary {
  const _ReturnedItemSummary({required this.itemId, required this.title, required this.qty, required this.unitSellingPrice});
  factory _ReturnedItemSummary.fromJson(Map<String, dynamic> json) => _$ReturnedItemSummaryFromJson(json);

@override final  String itemId;
@override final  String title;
@override final  int qty;
@override final  double unitSellingPrice;

/// Create a copy of ReturnedItemSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReturnedItemSummaryCopyWith<_ReturnedItemSummary> get copyWith => __$ReturnedItemSummaryCopyWithImpl<_ReturnedItemSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReturnedItemSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReturnedItemSummary&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.title, title) || other.title == title)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.unitSellingPrice, unitSellingPrice) || other.unitSellingPrice == unitSellingPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,itemId,title,qty,unitSellingPrice);

@override
String toString() {
  return 'ReturnedItemSummary(itemId: $itemId, title: $title, qty: $qty, unitSellingPrice: $unitSellingPrice)';
}


}

/// @nodoc
abstract mixin class _$ReturnedItemSummaryCopyWith<$Res> implements $ReturnedItemSummaryCopyWith<$Res> {
  factory _$ReturnedItemSummaryCopyWith(_ReturnedItemSummary value, $Res Function(_ReturnedItemSummary) _then) = __$ReturnedItemSummaryCopyWithImpl;
@override @useResult
$Res call({
 String itemId, String title, int qty, double unitSellingPrice
});




}
/// @nodoc
class __$ReturnedItemSummaryCopyWithImpl<$Res>
    implements _$ReturnedItemSummaryCopyWith<$Res> {
  __$ReturnedItemSummaryCopyWithImpl(this._self, this._then);

  final _ReturnedItemSummary _self;
  final $Res Function(_ReturnedItemSummary) _then;

/// Create a copy of ReturnedItemSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? title = null,Object? qty = null,Object? unitSellingPrice = null,}) {
  return _then(_ReturnedItemSummary(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,unitSellingPrice: null == unitSellingPrice ? _self.unitSellingPrice : unitSellingPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$SettlementPayment {

 String get id; String get receiptNumber; String get issuanceId; String get devoteeId; String get devoteeName; String get devoteePhone; List<ReturnedItemSummary> get returnedItemsSnapshot; double get grossAmount; double get returnedValue; double get netPayable; double get amountPaid; double get previousPaidTotal; double get balanceAfterPayment; PaymentMode get paymentMode; String? get transactionRef; String get collectedByCoordinatorName; DateTime get paidAt;
/// Create a copy of SettlementPayment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementPaymentCopyWith<SettlementPayment> get copyWith => _$SettlementPaymentCopyWithImpl<SettlementPayment>(this as SettlementPayment, _$identity);

  /// Serializes this SettlementPayment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementPayment&&(identical(other.id, id) || other.id == id)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.issuanceId, issuanceId) || other.issuanceId == issuanceId)&&(identical(other.devoteeId, devoteeId) || other.devoteeId == devoteeId)&&(identical(other.devoteeName, devoteeName) || other.devoteeName == devoteeName)&&(identical(other.devoteePhone, devoteePhone) || other.devoteePhone == devoteePhone)&&const DeepCollectionEquality().equals(other.returnedItemsSnapshot, returnedItemsSnapshot)&&(identical(other.grossAmount, grossAmount) || other.grossAmount == grossAmount)&&(identical(other.returnedValue, returnedValue) || other.returnedValue == returnedValue)&&(identical(other.netPayable, netPayable) || other.netPayable == netPayable)&&(identical(other.amountPaid, amountPaid) || other.amountPaid == amountPaid)&&(identical(other.previousPaidTotal, previousPaidTotal) || other.previousPaidTotal == previousPaidTotal)&&(identical(other.balanceAfterPayment, balanceAfterPayment) || other.balanceAfterPayment == balanceAfterPayment)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.transactionRef, transactionRef) || other.transactionRef == transactionRef)&&(identical(other.collectedByCoordinatorName, collectedByCoordinatorName) || other.collectedByCoordinatorName == collectedByCoordinatorName)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,receiptNumber,issuanceId,devoteeId,devoteeName,devoteePhone,const DeepCollectionEquality().hash(returnedItemsSnapshot),grossAmount,returnedValue,netPayable,amountPaid,previousPaidTotal,balanceAfterPayment,paymentMode,transactionRef,collectedByCoordinatorName,paidAt);

@override
String toString() {
  return 'SettlementPayment(id: $id, receiptNumber: $receiptNumber, issuanceId: $issuanceId, devoteeId: $devoteeId, devoteeName: $devoteeName, devoteePhone: $devoteePhone, returnedItemsSnapshot: $returnedItemsSnapshot, grossAmount: $grossAmount, returnedValue: $returnedValue, netPayable: $netPayable, amountPaid: $amountPaid, previousPaidTotal: $previousPaidTotal, balanceAfterPayment: $balanceAfterPayment, paymentMode: $paymentMode, transactionRef: $transactionRef, collectedByCoordinatorName: $collectedByCoordinatorName, paidAt: $paidAt)';
}


}

/// @nodoc
abstract mixin class $SettlementPaymentCopyWith<$Res>  {
  factory $SettlementPaymentCopyWith(SettlementPayment value, $Res Function(SettlementPayment) _then) = _$SettlementPaymentCopyWithImpl;
@useResult
$Res call({
 String id, String receiptNumber, String issuanceId, String devoteeId, String devoteeName, String devoteePhone, List<ReturnedItemSummary> returnedItemsSnapshot, double grossAmount, double returnedValue, double netPayable, double amountPaid, double previousPaidTotal, double balanceAfterPayment, PaymentMode paymentMode, String? transactionRef, String collectedByCoordinatorName, DateTime paidAt
});




}
/// @nodoc
class _$SettlementPaymentCopyWithImpl<$Res>
    implements $SettlementPaymentCopyWith<$Res> {
  _$SettlementPaymentCopyWithImpl(this._self, this._then);

  final SettlementPayment _self;
  final $Res Function(SettlementPayment) _then;

/// Create a copy of SettlementPayment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? receiptNumber = null,Object? issuanceId = null,Object? devoteeId = null,Object? devoteeName = null,Object? devoteePhone = null,Object? returnedItemsSnapshot = null,Object? grossAmount = null,Object? returnedValue = null,Object? netPayable = null,Object? amountPaid = null,Object? previousPaidTotal = null,Object? balanceAfterPayment = null,Object? paymentMode = null,Object? transactionRef = freezed,Object? collectedByCoordinatorName = null,Object? paidAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,issuanceId: null == issuanceId ? _self.issuanceId : issuanceId // ignore: cast_nullable_to_non_nullable
as String,devoteeId: null == devoteeId ? _self.devoteeId : devoteeId // ignore: cast_nullable_to_non_nullable
as String,devoteeName: null == devoteeName ? _self.devoteeName : devoteeName // ignore: cast_nullable_to_non_nullable
as String,devoteePhone: null == devoteePhone ? _self.devoteePhone : devoteePhone // ignore: cast_nullable_to_non_nullable
as String,returnedItemsSnapshot: null == returnedItemsSnapshot ? _self.returnedItemsSnapshot : returnedItemsSnapshot // ignore: cast_nullable_to_non_nullable
as List<ReturnedItemSummary>,grossAmount: null == grossAmount ? _self.grossAmount : grossAmount // ignore: cast_nullable_to_non_nullable
as double,returnedValue: null == returnedValue ? _self.returnedValue : returnedValue // ignore: cast_nullable_to_non_nullable
as double,netPayable: null == netPayable ? _self.netPayable : netPayable // ignore: cast_nullable_to_non_nullable
as double,amountPaid: null == amountPaid ? _self.amountPaid : amountPaid // ignore: cast_nullable_to_non_nullable
as double,previousPaidTotal: null == previousPaidTotal ? _self.previousPaidTotal : previousPaidTotal // ignore: cast_nullable_to_non_nullable
as double,balanceAfterPayment: null == balanceAfterPayment ? _self.balanceAfterPayment : balanceAfterPayment // ignore: cast_nullable_to_non_nullable
as double,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as PaymentMode,transactionRef: freezed == transactionRef ? _self.transactionRef : transactionRef // ignore: cast_nullable_to_non_nullable
as String?,collectedByCoordinatorName: null == collectedByCoordinatorName ? _self.collectedByCoordinatorName : collectedByCoordinatorName // ignore: cast_nullable_to_non_nullable
as String,paidAt: null == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [SettlementPayment].
extension SettlementPaymentPatterns on SettlementPayment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettlementPayment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettlementPayment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettlementPayment value)  $default,){
final _that = this;
switch (_that) {
case _SettlementPayment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettlementPayment value)?  $default,){
final _that = this;
switch (_that) {
case _SettlementPayment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String receiptNumber,  String issuanceId,  String devoteeId,  String devoteeName,  String devoteePhone,  List<ReturnedItemSummary> returnedItemsSnapshot,  double grossAmount,  double returnedValue,  double netPayable,  double amountPaid,  double previousPaidTotal,  double balanceAfterPayment,  PaymentMode paymentMode,  String? transactionRef,  String collectedByCoordinatorName,  DateTime paidAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettlementPayment() when $default != null:
return $default(_that.id,_that.receiptNumber,_that.issuanceId,_that.devoteeId,_that.devoteeName,_that.devoteePhone,_that.returnedItemsSnapshot,_that.grossAmount,_that.returnedValue,_that.netPayable,_that.amountPaid,_that.previousPaidTotal,_that.balanceAfterPayment,_that.paymentMode,_that.transactionRef,_that.collectedByCoordinatorName,_that.paidAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String receiptNumber,  String issuanceId,  String devoteeId,  String devoteeName,  String devoteePhone,  List<ReturnedItemSummary> returnedItemsSnapshot,  double grossAmount,  double returnedValue,  double netPayable,  double amountPaid,  double previousPaidTotal,  double balanceAfterPayment,  PaymentMode paymentMode,  String? transactionRef,  String collectedByCoordinatorName,  DateTime paidAt)  $default,) {final _that = this;
switch (_that) {
case _SettlementPayment():
return $default(_that.id,_that.receiptNumber,_that.issuanceId,_that.devoteeId,_that.devoteeName,_that.devoteePhone,_that.returnedItemsSnapshot,_that.grossAmount,_that.returnedValue,_that.netPayable,_that.amountPaid,_that.previousPaidTotal,_that.balanceAfterPayment,_that.paymentMode,_that.transactionRef,_that.collectedByCoordinatorName,_that.paidAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String receiptNumber,  String issuanceId,  String devoteeId,  String devoteeName,  String devoteePhone,  List<ReturnedItemSummary> returnedItemsSnapshot,  double grossAmount,  double returnedValue,  double netPayable,  double amountPaid,  double previousPaidTotal,  double balanceAfterPayment,  PaymentMode paymentMode,  String? transactionRef,  String collectedByCoordinatorName,  DateTime paidAt)?  $default,) {final _that = this;
switch (_that) {
case _SettlementPayment() when $default != null:
return $default(_that.id,_that.receiptNumber,_that.issuanceId,_that.devoteeId,_that.devoteeName,_that.devoteePhone,_that.returnedItemsSnapshot,_that.grossAmount,_that.returnedValue,_that.netPayable,_that.amountPaid,_that.previousPaidTotal,_that.balanceAfterPayment,_that.paymentMode,_that.transactionRef,_that.collectedByCoordinatorName,_that.paidAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SettlementPayment implements SettlementPayment {
  const _SettlementPayment({required this.id, required this.receiptNumber, required this.issuanceId, required this.devoteeId, required this.devoteeName, required this.devoteePhone, required final  List<ReturnedItemSummary> returnedItemsSnapshot, required this.grossAmount, required this.returnedValue, required this.netPayable, required this.amountPaid, required this.previousPaidTotal, required this.balanceAfterPayment, required this.paymentMode, this.transactionRef, required this.collectedByCoordinatorName, required this.paidAt}): _returnedItemsSnapshot = returnedItemsSnapshot;
  factory _SettlementPayment.fromJson(Map<String, dynamic> json) => _$SettlementPaymentFromJson(json);

@override final  String id;
@override final  String receiptNumber;
@override final  String issuanceId;
@override final  String devoteeId;
@override final  String devoteeName;
@override final  String devoteePhone;
 final  List<ReturnedItemSummary> _returnedItemsSnapshot;
@override List<ReturnedItemSummary> get returnedItemsSnapshot {
  if (_returnedItemsSnapshot is EqualUnmodifiableListView) return _returnedItemsSnapshot;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_returnedItemsSnapshot);
}

@override final  double grossAmount;
@override final  double returnedValue;
@override final  double netPayable;
@override final  double amountPaid;
@override final  double previousPaidTotal;
@override final  double balanceAfterPayment;
@override final  PaymentMode paymentMode;
@override final  String? transactionRef;
@override final  String collectedByCoordinatorName;
@override final  DateTime paidAt;

/// Create a copy of SettlementPayment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettlementPaymentCopyWith<_SettlementPayment> get copyWith => __$SettlementPaymentCopyWithImpl<_SettlementPayment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettlementPaymentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettlementPayment&&(identical(other.id, id) || other.id == id)&&(identical(other.receiptNumber, receiptNumber) || other.receiptNumber == receiptNumber)&&(identical(other.issuanceId, issuanceId) || other.issuanceId == issuanceId)&&(identical(other.devoteeId, devoteeId) || other.devoteeId == devoteeId)&&(identical(other.devoteeName, devoteeName) || other.devoteeName == devoteeName)&&(identical(other.devoteePhone, devoteePhone) || other.devoteePhone == devoteePhone)&&const DeepCollectionEquality().equals(other._returnedItemsSnapshot, _returnedItemsSnapshot)&&(identical(other.grossAmount, grossAmount) || other.grossAmount == grossAmount)&&(identical(other.returnedValue, returnedValue) || other.returnedValue == returnedValue)&&(identical(other.netPayable, netPayable) || other.netPayable == netPayable)&&(identical(other.amountPaid, amountPaid) || other.amountPaid == amountPaid)&&(identical(other.previousPaidTotal, previousPaidTotal) || other.previousPaidTotal == previousPaidTotal)&&(identical(other.balanceAfterPayment, balanceAfterPayment) || other.balanceAfterPayment == balanceAfterPayment)&&(identical(other.paymentMode, paymentMode) || other.paymentMode == paymentMode)&&(identical(other.transactionRef, transactionRef) || other.transactionRef == transactionRef)&&(identical(other.collectedByCoordinatorName, collectedByCoordinatorName) || other.collectedByCoordinatorName == collectedByCoordinatorName)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,receiptNumber,issuanceId,devoteeId,devoteeName,devoteePhone,const DeepCollectionEquality().hash(_returnedItemsSnapshot),grossAmount,returnedValue,netPayable,amountPaid,previousPaidTotal,balanceAfterPayment,paymentMode,transactionRef,collectedByCoordinatorName,paidAt);

@override
String toString() {
  return 'SettlementPayment(id: $id, receiptNumber: $receiptNumber, issuanceId: $issuanceId, devoteeId: $devoteeId, devoteeName: $devoteeName, devoteePhone: $devoteePhone, returnedItemsSnapshot: $returnedItemsSnapshot, grossAmount: $grossAmount, returnedValue: $returnedValue, netPayable: $netPayable, amountPaid: $amountPaid, previousPaidTotal: $previousPaidTotal, balanceAfterPayment: $balanceAfterPayment, paymentMode: $paymentMode, transactionRef: $transactionRef, collectedByCoordinatorName: $collectedByCoordinatorName, paidAt: $paidAt)';
}


}

/// @nodoc
abstract mixin class _$SettlementPaymentCopyWith<$Res> implements $SettlementPaymentCopyWith<$Res> {
  factory _$SettlementPaymentCopyWith(_SettlementPayment value, $Res Function(_SettlementPayment) _then) = __$SettlementPaymentCopyWithImpl;
@override @useResult
$Res call({
 String id, String receiptNumber, String issuanceId, String devoteeId, String devoteeName, String devoteePhone, List<ReturnedItemSummary> returnedItemsSnapshot, double grossAmount, double returnedValue, double netPayable, double amountPaid, double previousPaidTotal, double balanceAfterPayment, PaymentMode paymentMode, String? transactionRef, String collectedByCoordinatorName, DateTime paidAt
});




}
/// @nodoc
class __$SettlementPaymentCopyWithImpl<$Res>
    implements _$SettlementPaymentCopyWith<$Res> {
  __$SettlementPaymentCopyWithImpl(this._self, this._then);

  final _SettlementPayment _self;
  final $Res Function(_SettlementPayment) _then;

/// Create a copy of SettlementPayment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? receiptNumber = null,Object? issuanceId = null,Object? devoteeId = null,Object? devoteeName = null,Object? devoteePhone = null,Object? returnedItemsSnapshot = null,Object? grossAmount = null,Object? returnedValue = null,Object? netPayable = null,Object? amountPaid = null,Object? previousPaidTotal = null,Object? balanceAfterPayment = null,Object? paymentMode = null,Object? transactionRef = freezed,Object? collectedByCoordinatorName = null,Object? paidAt = null,}) {
  return _then(_SettlementPayment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,receiptNumber: null == receiptNumber ? _self.receiptNumber : receiptNumber // ignore: cast_nullable_to_non_nullable
as String,issuanceId: null == issuanceId ? _self.issuanceId : issuanceId // ignore: cast_nullable_to_non_nullable
as String,devoteeId: null == devoteeId ? _self.devoteeId : devoteeId // ignore: cast_nullable_to_non_nullable
as String,devoteeName: null == devoteeName ? _self.devoteeName : devoteeName // ignore: cast_nullable_to_non_nullable
as String,devoteePhone: null == devoteePhone ? _self.devoteePhone : devoteePhone // ignore: cast_nullable_to_non_nullable
as String,returnedItemsSnapshot: null == returnedItemsSnapshot ? _self._returnedItemsSnapshot : returnedItemsSnapshot // ignore: cast_nullable_to_non_nullable
as List<ReturnedItemSummary>,grossAmount: null == grossAmount ? _self.grossAmount : grossAmount // ignore: cast_nullable_to_non_nullable
as double,returnedValue: null == returnedValue ? _self.returnedValue : returnedValue // ignore: cast_nullable_to_non_nullable
as double,netPayable: null == netPayable ? _self.netPayable : netPayable // ignore: cast_nullable_to_non_nullable
as double,amountPaid: null == amountPaid ? _self.amountPaid : amountPaid // ignore: cast_nullable_to_non_nullable
as double,previousPaidTotal: null == previousPaidTotal ? _self.previousPaidTotal : previousPaidTotal // ignore: cast_nullable_to_non_nullable
as double,balanceAfterPayment: null == balanceAfterPayment ? _self.balanceAfterPayment : balanceAfterPayment // ignore: cast_nullable_to_non_nullable
as double,paymentMode: null == paymentMode ? _self.paymentMode : paymentMode // ignore: cast_nullable_to_non_nullable
as PaymentMode,transactionRef: freezed == transactionRef ? _self.transactionRef : transactionRef // ignore: cast_nullable_to_non_nullable
as String?,collectedByCoordinatorName: null == collectedByCoordinatorName ? _self.collectedByCoordinatorName : collectedByCoordinatorName // ignore: cast_nullable_to_non_nullable
as String,paidAt: null == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

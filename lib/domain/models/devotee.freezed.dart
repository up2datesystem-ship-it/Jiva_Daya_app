// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'devotee.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Devotee {

 String get id; String get fullName; String get phoneNumber; String? get groupOrCounselor; bool get isBlacklisted; String? get blacklistReason; int get totalBooksTaken; int get totalBooksReturned; double get currentPendingDue;
/// Create a copy of Devotee
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevoteeCopyWith<Devotee> get copyWith => _$DevoteeCopyWithImpl<Devotee>(this as Devotee, _$identity);

  /// Serializes this Devotee to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Devotee&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.groupOrCounselor, groupOrCounselor) || other.groupOrCounselor == groupOrCounselor)&&(identical(other.isBlacklisted, isBlacklisted) || other.isBlacklisted == isBlacklisted)&&(identical(other.blacklistReason, blacklistReason) || other.blacklistReason == blacklistReason)&&(identical(other.totalBooksTaken, totalBooksTaken) || other.totalBooksTaken == totalBooksTaken)&&(identical(other.totalBooksReturned, totalBooksReturned) || other.totalBooksReturned == totalBooksReturned)&&(identical(other.currentPendingDue, currentPendingDue) || other.currentPendingDue == currentPendingDue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fullName,phoneNumber,groupOrCounselor,isBlacklisted,blacklistReason,totalBooksTaken,totalBooksReturned,currentPendingDue);

@override
String toString() {
  return 'Devotee(id: $id, fullName: $fullName, phoneNumber: $phoneNumber, groupOrCounselor: $groupOrCounselor, isBlacklisted: $isBlacklisted, blacklistReason: $blacklistReason, totalBooksTaken: $totalBooksTaken, totalBooksReturned: $totalBooksReturned, currentPendingDue: $currentPendingDue)';
}


}

/// @nodoc
abstract mixin class $DevoteeCopyWith<$Res>  {
  factory $DevoteeCopyWith(Devotee value, $Res Function(Devotee) _then) = _$DevoteeCopyWithImpl;
@useResult
$Res call({
 String id, String fullName, String phoneNumber, String? groupOrCounselor, bool isBlacklisted, String? blacklistReason, int totalBooksTaken, int totalBooksReturned, double currentPendingDue
});




}
/// @nodoc
class _$DevoteeCopyWithImpl<$Res>
    implements $DevoteeCopyWith<$Res> {
  _$DevoteeCopyWithImpl(this._self, this._then);

  final Devotee _self;
  final $Res Function(Devotee) _then;

/// Create a copy of Devotee
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fullName = null,Object? phoneNumber = null,Object? groupOrCounselor = freezed,Object? isBlacklisted = null,Object? blacklistReason = freezed,Object? totalBooksTaken = null,Object? totalBooksReturned = null,Object? currentPendingDue = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: null == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String,groupOrCounselor: freezed == groupOrCounselor ? _self.groupOrCounselor : groupOrCounselor // ignore: cast_nullable_to_non_nullable
as String?,isBlacklisted: null == isBlacklisted ? _self.isBlacklisted : isBlacklisted // ignore: cast_nullable_to_non_nullable
as bool,blacklistReason: freezed == blacklistReason ? _self.blacklistReason : blacklistReason // ignore: cast_nullable_to_non_nullable
as String?,totalBooksTaken: null == totalBooksTaken ? _self.totalBooksTaken : totalBooksTaken // ignore: cast_nullable_to_non_nullable
as int,totalBooksReturned: null == totalBooksReturned ? _self.totalBooksReturned : totalBooksReturned // ignore: cast_nullable_to_non_nullable
as int,currentPendingDue: null == currentPendingDue ? _self.currentPendingDue : currentPendingDue // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [Devotee].
extension DevoteePatterns on Devotee {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Devotee value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Devotee() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Devotee value)  $default,){
final _that = this;
switch (_that) {
case _Devotee():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Devotee value)?  $default,){
final _that = this;
switch (_that) {
case _Devotee() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String fullName,  String phoneNumber,  String? groupOrCounselor,  bool isBlacklisted,  String? blacklistReason,  int totalBooksTaken,  int totalBooksReturned,  double currentPendingDue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Devotee() when $default != null:
return $default(_that.id,_that.fullName,_that.phoneNumber,_that.groupOrCounselor,_that.isBlacklisted,_that.blacklistReason,_that.totalBooksTaken,_that.totalBooksReturned,_that.currentPendingDue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String fullName,  String phoneNumber,  String? groupOrCounselor,  bool isBlacklisted,  String? blacklistReason,  int totalBooksTaken,  int totalBooksReturned,  double currentPendingDue)  $default,) {final _that = this;
switch (_that) {
case _Devotee():
return $default(_that.id,_that.fullName,_that.phoneNumber,_that.groupOrCounselor,_that.isBlacklisted,_that.blacklistReason,_that.totalBooksTaken,_that.totalBooksReturned,_that.currentPendingDue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String fullName,  String phoneNumber,  String? groupOrCounselor,  bool isBlacklisted,  String? blacklistReason,  int totalBooksTaken,  int totalBooksReturned,  double currentPendingDue)?  $default,) {final _that = this;
switch (_that) {
case _Devotee() when $default != null:
return $default(_that.id,_that.fullName,_that.phoneNumber,_that.groupOrCounselor,_that.isBlacklisted,_that.blacklistReason,_that.totalBooksTaken,_that.totalBooksReturned,_that.currentPendingDue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Devotee implements Devotee {
  const _Devotee({required this.id, required this.fullName, required this.phoneNumber, this.groupOrCounselor, this.isBlacklisted = false, this.blacklistReason, this.totalBooksTaken = 0, this.totalBooksReturned = 0, this.currentPendingDue = 0});
  factory _Devotee.fromJson(Map<String, dynamic> json) => _$DevoteeFromJson(json);

@override final  String id;
@override final  String fullName;
@override final  String phoneNumber;
@override final  String? groupOrCounselor;
@override@JsonKey() final  bool isBlacklisted;
@override final  String? blacklistReason;
@override@JsonKey() final  int totalBooksTaken;
@override@JsonKey() final  int totalBooksReturned;
@override@JsonKey() final  double currentPendingDue;

/// Create a copy of Devotee
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DevoteeCopyWith<_Devotee> get copyWith => __$DevoteeCopyWithImpl<_Devotee>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DevoteeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Devotee&&(identical(other.id, id) || other.id == id)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.groupOrCounselor, groupOrCounselor) || other.groupOrCounselor == groupOrCounselor)&&(identical(other.isBlacklisted, isBlacklisted) || other.isBlacklisted == isBlacklisted)&&(identical(other.blacklistReason, blacklistReason) || other.blacklistReason == blacklistReason)&&(identical(other.totalBooksTaken, totalBooksTaken) || other.totalBooksTaken == totalBooksTaken)&&(identical(other.totalBooksReturned, totalBooksReturned) || other.totalBooksReturned == totalBooksReturned)&&(identical(other.currentPendingDue, currentPendingDue) || other.currentPendingDue == currentPendingDue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fullName,phoneNumber,groupOrCounselor,isBlacklisted,blacklistReason,totalBooksTaken,totalBooksReturned,currentPendingDue);

@override
String toString() {
  return 'Devotee(id: $id, fullName: $fullName, phoneNumber: $phoneNumber, groupOrCounselor: $groupOrCounselor, isBlacklisted: $isBlacklisted, blacklistReason: $blacklistReason, totalBooksTaken: $totalBooksTaken, totalBooksReturned: $totalBooksReturned, currentPendingDue: $currentPendingDue)';
}


}

/// @nodoc
abstract mixin class _$DevoteeCopyWith<$Res> implements $DevoteeCopyWith<$Res> {
  factory _$DevoteeCopyWith(_Devotee value, $Res Function(_Devotee) _then) = __$DevoteeCopyWithImpl;
@override @useResult
$Res call({
 String id, String fullName, String phoneNumber, String? groupOrCounselor, bool isBlacklisted, String? blacklistReason, int totalBooksTaken, int totalBooksReturned, double currentPendingDue
});




}
/// @nodoc
class __$DevoteeCopyWithImpl<$Res>
    implements _$DevoteeCopyWith<$Res> {
  __$DevoteeCopyWithImpl(this._self, this._then);

  final _Devotee _self;
  final $Res Function(_Devotee) _then;

/// Create a copy of Devotee
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fullName = null,Object? phoneNumber = null,Object? groupOrCounselor = freezed,Object? isBlacklisted = null,Object? blacklistReason = freezed,Object? totalBooksTaken = null,Object? totalBooksReturned = null,Object? currentPendingDue = null,}) {
  return _then(_Devotee(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,phoneNumber: null == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String,groupOrCounselor: freezed == groupOrCounselor ? _self.groupOrCounselor : groupOrCounselor // ignore: cast_nullable_to_non_nullable
as String?,isBlacklisted: null == isBlacklisted ? _self.isBlacklisted : isBlacklisted // ignore: cast_nullable_to_non_nullable
as bool,blacklistReason: freezed == blacklistReason ? _self.blacklistReason : blacklistReason // ignore: cast_nullable_to_non_nullable
as String?,totalBooksTaken: null == totalBooksTaken ? _self.totalBooksTaken : totalBooksTaken // ignore: cast_nullable_to_non_nullable
as int,totalBooksReturned: null == totalBooksReturned ? _self.totalBooksReturned : totalBooksReturned // ignore: cast_nullable_to_non_nullable
as int,currentPendingDue: null == currentPendingDue ? _self.currentPendingDue : currentPendingDue // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on

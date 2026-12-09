// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'devotee.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Devotee _$DevoteeFromJson(Map<String, dynamic> json) => _Devotee(
  id: json['id'] as String,
  fullName: json['fullName'] as String,
  phoneNumber: json['phoneNumber'] as String,
  groupOrCounselor: json['groupOrCounselor'] as String?,
  isBlacklisted: json['isBlacklisted'] as bool? ?? false,
  blacklistReason: json['blacklistReason'] as String?,
  totalBooksTaken: (json['totalBooksTaken'] as num?)?.toInt() ?? 0,
  totalBooksReturned: (json['totalBooksReturned'] as num?)?.toInt() ?? 0,
  currentPendingDue: (json['currentPendingDue'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$DevoteeToJson(_Devotee instance) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'phoneNumber': instance.phoneNumber,
  'groupOrCounselor': instance.groupOrCounselor,
  'isBlacklisted': instance.isBlacklisted,
  'blacklistReason': instance.blacklistReason,
  'totalBooksTaken': instance.totalBooksTaken,
  'totalBooksReturned': instance.totalBooksReturned,
  'currentPendingDue': instance.currentPendingDue,
};

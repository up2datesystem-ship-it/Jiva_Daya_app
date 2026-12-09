import 'package:freezed_annotation/freezed_annotation.dart';

part 'devotee.freezed.dart';
part 'devotee.g.dart';

@freezed
abstract class Devotee with _$Devotee {
  const factory Devotee({
    required String id,
    required String fullName,
    required String phoneNumber,
    String? groupOrCounselor,
    @Default(false) bool isBlacklisted,
    String? blacklistReason,
    @Default(0) int totalBooksTaken,
    @Default(0) int totalBooksReturned,
    @Default(0) double currentPendingDue,
  }) = _Devotee;

  factory Devotee.fromJson(Map<String, dynamic> json) =>
      _$DevoteeFromJson(json);
}

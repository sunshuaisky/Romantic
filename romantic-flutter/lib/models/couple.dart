import 'package:freezed_annotation/freezed_annotation.dart';

part 'couple.freezed.dart';
part 'couple.g.dart';

@freezed
abstract class CoupleInfo with _$CoupleInfo {
  const factory CoupleInfo({
    required String coupleId,
    required String partnerId,
    String? anniversary,
    required String boundAt,
    @Default('') String userNickname,
    @Default('') String userAvatar,
    @Default('') String partnerNickname,
    @Default('') String partnerAvatar,
  }) = _CoupleInfo;

  factory CoupleInfo.fromJson(Map<String, dynamic> json) =>
      _$CoupleInfoFromJson(json);
}

@freezed
abstract class InviteResult with _$InviteResult {
  const factory InviteResult({
    required String inviteCode,
    required String expiresAt,
  }) = _InviteResult;

  factory InviteResult.fromJson(Map<String, dynamic> json) =>
      _$InviteResultFromJson(json);
}

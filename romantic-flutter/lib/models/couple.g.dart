// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'couple.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CoupleInfo _$CoupleInfoFromJson(Map<String, dynamic> json) => _CoupleInfo(
  coupleId: json['coupleId'] as String,
  partnerId: json['partnerId'] as String,
  anniversary: json['anniversary'] as String?,
  boundAt: json['boundAt'] as String,
  userNickname: json['userNickname'] as String? ?? '',
  userAvatar: json['userAvatar'] as String? ?? '',
  partnerNickname: json['partnerNickname'] as String? ?? '',
  partnerAvatar: json['partnerAvatar'] as String? ?? '',
);

Map<String, dynamic> _$CoupleInfoToJson(_CoupleInfo instance) =>
    <String, dynamic>{
      'coupleId': instance.coupleId,
      'partnerId': instance.partnerId,
      'anniversary': instance.anniversary,
      'boundAt': instance.boundAt,
      'userNickname': instance.userNickname,
      'userAvatar': instance.userAvatar,
      'partnerNickname': instance.partnerNickname,
      'partnerAvatar': instance.partnerAvatar,
    };

_InviteResult _$InviteResultFromJson(Map<String, dynamic> json) =>
    _InviteResult(
      inviteCode: json['inviteCode'] as String,
      expiresAt: json['expiresAt'] as String,
    );

Map<String, dynamic> _$InviteResultToJson(_InviteResult instance) =>
    <String, dynamic>{
      'inviteCode': instance.inviteCode,
      'expiresAt': instance.expiresAt,
    };

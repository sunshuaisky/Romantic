// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: json['id'] as String,
  nickname: json['nickname'] as String? ?? '',
  avatar: json['avatar'] as String? ?? '',
  gender: json['gender'] as String? ?? 'unknown',
  birthday: json['birthday'] as String?,
  signature: json['signature'] as String?,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'nickname': instance.nickname,
  'avatar': instance.avatar,
  'gender': instance.gender,
  'birthday': instance.birthday,
  'signature': instance.signature,
  'phone': instance.phone,
};

_UpdateUserParams _$UpdateUserParamsFromJson(Map<String, dynamic> json) =>
    _UpdateUserParams(
      nickname: json['nickname'] as String?,
      avatar: json['avatar'] as String?,
      gender: json['gender'] as String?,
      birthday: json['birthday'] as String?,
      signature: json['signature'] as String?,
    );

Map<String, dynamic> _$UpdateUserParamsToJson(_UpdateUserParams instance) =>
    <String, dynamic>{
      'nickname': instance.nickname,
      'avatar': instance.avatar,
      'gender': instance.gender,
      'birthday': instance.birthday,
      'signature': instance.signature,
    };

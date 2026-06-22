// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'points.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PointsBalance _$PointsBalanceFromJson(Map<String, dynamic> json) =>
    _PointsBalance(
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      totalEarned: (json['totalEarned'] as num?)?.toInt() ?? 0,
      totalSpent: (json['totalSpent'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PointsBalanceToJson(_PointsBalance instance) =>
    <String, dynamic>{
      'balance': instance.balance,
      'totalEarned': instance.totalEarned,
      'totalSpent': instance.totalSpent,
    };

_PointsRecord _$PointsRecordFromJson(Map<String, dynamic> json) =>
    _PointsRecord(
      id: json['id'] as String,
      userId: json['userId'] as String,
      coupleId: json['coupleId'] as String,
      type: $enumDecode(_$PointsTypeEnumMap, json['type']),
      source: $enumDecode(_$PointsSourceEnumMap, json['source']),
      amount: (json['amount'] as num).toInt(),
      balanceAfter: (json['balanceAfter'] as num).toInt(),
      referenceId: json['referenceId'] as String?,
      remark: json['remark'] as String? ?? '',
      createdAt: json['createdAt'] as String,
    );

Map<String, dynamic> _$PointsRecordToJson(_PointsRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'coupleId': instance.coupleId,
      'type': _$PointsTypeEnumMap[instance.type]!,
      'source': _$PointsSourceEnumMap[instance.source]!,
      'amount': instance.amount,
      'balanceAfter': instance.balanceAfter,
      'referenceId': instance.referenceId,
      'remark': instance.remark,
      'createdAt': instance.createdAt,
    };

const _$PointsTypeEnumMap = {
  PointsType.earn: 'earn',
  PointsType.spend: 'spend',
  PointsType.refund: 'refund',
};

const _$PointsSourceEnumMap = {
  PointsSource.taskReward: 'task_reward',
  PointsSource.giftExchange: 'gift_exchange',
  PointsSource.systemGrant: 'system_grant',
  PointsSource.manualAdjust: 'manual_adjust',
};

_PointsRanking _$PointsRankingFromJson(Map<String, dynamic> json) =>
    _PointsRanking(
      userId: json['userId'] as String,
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      totalEarned: (json['totalEarned'] as num?)?.toInt() ?? 0,
      totalSpent: (json['totalSpent'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PointsRankingToJson(_PointsRanking instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'balance': instance.balance,
      'totalEarned': instance.totalEarned,
      'totalSpent': instance.totalSpent,
    };

_QueryPointsParams _$QueryPointsParamsFromJson(Map<String, dynamic> json) =>
    _QueryPointsParams(
      page: (json['page'] as num?)?.toInt(),
      pageSize: (json['pageSize'] as num?)?.toInt(),
      type: $enumDecodeNullable(_$PointsTypeEnumMap, json['type']),
      source: $enumDecodeNullable(_$PointsSourceEnumMap, json['source']),
    );

Map<String, dynamic> _$QueryPointsParamsToJson(_QueryPointsParams instance) =>
    <String, dynamic>{
      'page': instance.page,
      'pageSize': instance.pageSize,
      'type': _$PointsTypeEnumMap[instance.type],
      'source': _$PointsSourceEnumMap[instance.source],
    };

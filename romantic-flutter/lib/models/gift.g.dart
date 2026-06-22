// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Gift _$GiftFromJson(Map<String, dynamic> json) => _Gift(
  id: json['id'] as String,
  coupleId: json['coupleId'] as String,
  creatorId: json['creatorId'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  image: json['image'] as String? ?? '',
  pointsCost: (json['pointsCost'] as num?)?.toInt() ?? 0,
  quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  remainingQuantity: (json['remainingQuantity'] as num?)?.toInt() ?? 1,
  pricedBy: json['pricedBy'] as String?,
  pricedAt: json['pricedAt'] as String?,
  isActive: json['isActive'] as bool? ?? true,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$GiftToJson(_Gift instance) => <String, dynamic>{
  'id': instance.id,
  'coupleId': instance.coupleId,
  'creatorId': instance.creatorId,
  'name': instance.name,
  'description': instance.description,
  'image': instance.image,
  'pointsCost': instance.pointsCost,
  'quantity': instance.quantity,
  'remainingQuantity': instance.remainingQuantity,
  'pricedBy': instance.pricedBy,
  'pricedAt': instance.pricedAt,
  'isActive': instance.isActive,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

_CreateGiftParams _$CreateGiftParamsFromJson(Map<String, dynamic> json) =>
    _CreateGiftParams(
      name: json['name'] as String,
      description: json['description'] as String?,
      image: json['image'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );

Map<String, dynamic> _$CreateGiftParamsToJson(_CreateGiftParams instance) =>
    <String, dynamic>{
      'name': instance.name,
      'description': instance.description,
      'image': instance.image,
      'quantity': instance.quantity,
    };

_SetGiftPriceParams _$SetGiftPriceParamsFromJson(Map<String, dynamic> json) =>
    _SetGiftPriceParams(pointsCost: (json['pointsCost'] as num).toInt());

Map<String, dynamic> _$SetGiftPriceParamsToJson(_SetGiftPriceParams instance) =>
    <String, dynamic>{'pointsCost': instance.pointsCost};

_GiftExchange _$GiftExchangeFromJson(Map<String, dynamic> json) =>
    _GiftExchange(
      id: json['id'] as String,
      coupleId: json['coupleId'] as String,
      userId: json['userId'] as String,
      giftId: json['giftId'] as String,
      giftName: json['giftName'] as String,
      pointsCost: (json['pointsCost'] as num?)?.toInt() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      status:
          $enumDecodeNullable(_$ExchangeStatusEnumMap, json['status']) ??
          ExchangeStatus.pending,
      cancelReason: json['cancelReason'] as String?,
      confirmedAt: json['confirmedAt'] as String?,
      receivedAt: json['receivedAt'] as String?,
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );

Map<String, dynamic> _$GiftExchangeToJson(_GiftExchange instance) =>
    <String, dynamic>{
      'id': instance.id,
      'coupleId': instance.coupleId,
      'userId': instance.userId,
      'giftId': instance.giftId,
      'giftName': instance.giftName,
      'pointsCost': instance.pointsCost,
      'quantity': instance.quantity,
      'status': _$ExchangeStatusEnumMap[instance.status]!,
      'cancelReason': instance.cancelReason,
      'confirmedAt': instance.confirmedAt,
      'receivedAt': instance.receivedAt,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };

const _$ExchangeStatusEnumMap = {
  ExchangeStatus.pending: 'pending',
  ExchangeStatus.confirmed: 'confirmed',
  ExchangeStatus.completed: 'completed',
  ExchangeStatus.cancelled: 'cancelled',
};

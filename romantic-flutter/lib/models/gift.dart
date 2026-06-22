import 'package:freezed_annotation/freezed_annotation.dart';

part 'gift.freezed.dart';
part 'gift.g.dart';

enum ExchangeStatus { pending, confirmed, completed, cancelled }

@freezed
abstract class Gift with _$Gift {
  const factory Gift({
    required String id,
    required String coupleId,
    required String creatorId,
    required String name,
    String? description,
    @Default('') String image,
    @Default(0) int pointsCost,
    @Default(1) int quantity,
    @Default(1) int remainingQuantity,
    String? pricedBy,
    String? pricedAt,
    @Default(true) bool isActive,
    required String createdAt,
    required String updatedAt,
  }) = _Gift;

  factory Gift.fromJson(Map<String, dynamic> json) => _$GiftFromJson(json);
}

@freezed
abstract class CreateGiftParams with _$CreateGiftParams {
  const factory CreateGiftParams({
    required String name,
    String? description,
    String? image,
    @Default(1) int quantity,
  }) = _CreateGiftParams;

  factory CreateGiftParams.fromJson(Map<String, dynamic> json) =>
      _$CreateGiftParamsFromJson(json);
}

@freezed
abstract class SetGiftPriceParams with _$SetGiftPriceParams {
  const factory SetGiftPriceParams({required int pointsCost}) =
      _SetGiftPriceParams;

  factory SetGiftPriceParams.fromJson(Map<String, dynamic> json) =>
      _$SetGiftPriceParamsFromJson(json);
}

@freezed
abstract class GiftExchange with _$GiftExchange {
  const factory GiftExchange({
    required String id,
    required String coupleId,
    required String userId,
    required String giftId,
    required String giftName,
    @Default(0) int pointsCost,
    @Default(1) int quantity,
    @Default(ExchangeStatus.pending) ExchangeStatus status,
    String? cancelReason,
    String? confirmedAt,
    String? receivedAt,
    required String createdAt,
    required String updatedAt,
  }) = _GiftExchange;

  factory GiftExchange.fromJson(Map<String, dynamic> json) =>
      _$GiftExchangeFromJson(json);
}

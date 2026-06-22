import 'dart:io';

import 'package:dio/dio.dart';

import '../core/network/api_client.dart';
import '../models/gift.dart';
import '../models/page_result.dart';

class GiftService {
  final ApiClient _client = ApiClient.instance;

  /// 上传礼物图片
  Future<String> uploadImage(File file) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        await file.readAsBytes(),
        filename: file.path.split('/').last,
      ),
    });
    final result = await _client.post<dynamic>('/upload', data: formData);
    if (result is String && result.trim().isNotEmpty) return result;
    if (result is Map) {
      for (final key in const ['url', 'path', 'image']) {
        final value = result[key];
        if (value is String && value.trim().isNotEmpty) return value;
      }
    }
    throw const FormatException('上传响应缺少图片地址');
  }

  /// 创建礼物
  Future<Gift> createGift(CreateGiftParams params) async {
    final data = params.toJson()..removeWhere((_, v) => v == null);
    return _client.post<Gift>(
      '/gift',
      data: data,
      fromJson: (json) => Gift.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 设定积分价格
  Future<Gift> setGiftPrice(String giftId, int pointsCost) async {
    return _client.patch<Gift>(
      '/gift/$giftId/price',
      data: {'pointsCost': pointsCost},
      fromJson: (json) => Gift.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 获取礼物列表
  Future<PageResult<Gift>> getGiftList({int? page, int? pageSize}) async {
    return _client.get<PageResult<Gift>>(
      '/gift',
      queryParameters: {'page': ?page, 'pageSize': ?pageSize},
      fromJson: (json) => PageResult<Gift>.fromJson(
        json as Map<String, dynamic>,
        (obj) => Gift.fromJson(obj as Map<String, dynamic>),
      ),
    );
  }

  /// 获取礼物详情
  Future<Gift> getGiftDetail(String id) async {
    return _client.get<Gift>(
      '/gift/$id',
      fromJson: (json) => Gift.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 兑换礼物
  Future<GiftExchange> exchangeGift(String giftId, {int quantity = 1}) async {
    return _client.post<GiftExchange>(
      '/gift/$giftId/exchange',
      data: {'quantity': quantity},
      fromJson: (json) => GiftExchange.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 获取我兑换的记录
  Future<PageResult<GiftExchange>> getMyExchanges({
    int? page,
    int? pageSize,
  }) async {
    return _client.get<PageResult<GiftExchange>>(
      '/gift/exchanges/my',
      queryParameters: {'page': ?page, 'pageSize': ?pageSize},
      fromJson: (json) => PageResult<GiftExchange>.fromJson(
        json as Map<String, dynamic>,
        (obj) => GiftExchange.fromJson(obj as Map<String, dynamic>),
      ),
    );
  }

  /// 获取我发布的商品的兑换记录
  Future<PageResult<GiftExchange>> getGiftExchanges({
    int? page,
    int? pageSize,
  }) async {
    return _client.get<PageResult<GiftExchange>>(
      '/gift/exchanges/gift',
      queryParameters: {'page': ?page, 'pageSize': ?pageSize},
      fromJson: (json) => PageResult<GiftExchange>.fromJson(
        json as Map<String, dynamic>,
        (obj) => GiftExchange.fromJson(obj as Map<String, dynamic>),
      ),
    );
  }

  /// 确认兑换 (发布者确认)
  Future<GiftExchange> confirmExchange(String exchangeId) async {
    return _client.patch<GiftExchange>(
      '/gift/exchange/$exchangeId/confirm',
      fromJson: (json) => GiftExchange.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 确认收到 (兑换者确认)
  Future<GiftExchange> receiveExchange(String exchangeId) async {
    return _client.patch<GiftExchange>(
      '/gift/exchange/$exchangeId/receive',
      fromJson: (json) => GiftExchange.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 取消兑换
  Future<GiftExchange> cancelExchange(
    String exchangeId, {
    String? reason,
  }) async {
    return _client.patch<GiftExchange>(
      '/gift/exchange/$exchangeId/cancel',
      data: reason != null ? {'reason': reason} : null,
      fromJson: (json) => GiftExchange.fromJson(json as Map<String, dynamic>),
    );
  }
}

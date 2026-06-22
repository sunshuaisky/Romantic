import '../core/network/api_client.dart';
import '../models/points.dart';
import '../models/page_result.dart';

class PointsService {
  final ApiClient _client = ApiClient.instance;

  /// 获取积分余额
  Future<PointsBalance> getBalance() async {
    return _client.get<PointsBalance>(
      '/points/balance',
      fromJson: (json) => PointsBalance.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 获取积分记录
  Future<PageResult<PointsRecord>> getRecords({
    QueryPointsParams? query,
  }) async {
    return _client.get<PageResult<PointsRecord>>(
      '/points/records',
      queryParameters: query?.toJson(),
      fromJson: (json) => PageResult<PointsRecord>.fromJson(
        json as Map<String, dynamic>,
        (obj) => PointsRecord.fromJson(obj as Map<String, dynamic>),
      ),
    );
  }

  /// 获取情侣积分排行
  Future<List<PointsRanking>> getRanking() async {
    return _client.get<List<PointsRanking>>(
      '/points/ranking',
      fromJson: (json) => (json as List)
          .map((e) => PointsRanking.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

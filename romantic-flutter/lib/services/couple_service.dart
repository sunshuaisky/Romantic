import '../core/network/api_client.dart';
import '../models/couple.dart';

class CoupleService {
  final ApiClient _client = ApiClient.instance;

  /// 生成邀请码
  Future<InviteResult> generateInvite() async {
    return _client.post<InviteResult>(
      '/couple/invite',
      fromJson: (json) => InviteResult.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 绑定情侣
  Future<CoupleInfo> bind(String inviteCode) async {
    return _client.post<CoupleInfo>(
      '/couple/bind',
      data: {'inviteCode': inviteCode},
      fromJson: (json) => CoupleInfo.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 解除绑定
  Future<void> unbind() async {
    await _client.delete<dynamic>('/couple/unbind');
  }

  /// 获取情侣信息
  Future<CoupleInfo?> getCoupleInfo() async {
    try {
      return await _client.get<CoupleInfo>(
        '/couple/info',
        fromJson: (json) {
          if (json == null) throw Exception('No couple info');
          return CoupleInfo.fromJson(json as Map<String, dynamic>);
        },
      );
    } catch (_) {
      return null;
    }
  }

  /// 更新情侣信息 (纪念日)
  Future<CoupleInfo> updateCoupleInfo({String? anniversary}) async {
    return _client.put<CoupleInfo>(
      '/couple/info',
      data: {'anniversary': ?anniversary},
      fromJson: (json) => CoupleInfo.fromJson(json as Map<String, dynamic>),
    );
  }
}

import type {
  IPageResult,
  IPointsBalance,
  IPointsRanking,
  IPointsRecord,
  IQueryPointsParams,
} from './types/romantic'
import { http } from '@/http/http'

/** 获取积分余额 */
export function getPointsBalance() {
  return http.get<IPointsBalance>('/points/balance')
}

/** 获取积分记录 */
export function getPointsRecords(query?: IQueryPointsParams) {
  return http.get<IPageResult<IPointsRecord>>('/points/records', query)
}

/** 获取情侣积分排行 */
export function getPointsRanking() {
  return http.get<IPointsRanking[]>('/points/ranking')
}

import type {
  ICreateGiftParams,
  IGift,
  IGiftExchange,
  IPageResult,
  ISetGiftPriceParams,
} from './types/romantic'
import { http } from '@/http/http'

/** 创建礼物（不需要积分和库存） */
export function createGift(data: ICreateGiftParams) {
  return http.post<IGift>('/gift', data)
}

/** 设定积分价格 */
export function setGiftPrice(giftId: string, data: ISetGiftPriceParams) {
  return http.patch<IGift>(`/gift/${giftId}/price`, data)
}

/** 获取礼物列表 */
export function getGiftList(query?: { page?: number, pageSize?: number }) {
  return http.get<IPageResult<IGift>>('/gift', query)
}

/** 获取礼物详情 */
export function getGiftDetail(id: string) {
  return http.get<IGift>(`/gift/${id}`)
}

/** 兑换礼物 */
export function exchangeGift(giftId: string, quantity: number = 1) {
  return http.post<IGiftExchange>(`/gift/${giftId}/exchange`, { quantity })
}

/** 获取我兑换的记录 */
export function getMyExchanges(query?: { page?: number, pageSize?: number }) {
  return http.get<IPageResult<IGiftExchange>>('/gift/exchanges/my', query)
}

/** 获取我发布的商品的兑换记录 */
export function getGiftExchanges(query?: { page?: number, pageSize?: number }) {
  return http.get<IPageResult<IGiftExchange>>('/gift/exchanges/gift', query)
}

/** 确认兑换（发布者确认） */
export function confirmExchange(exchangeId: string) {
  return http.patch<IGiftExchange>(`/gift/exchange/${exchangeId}/confirm`)
}

/** 确认收到（兑换者确认） */
export function receiveExchange(exchangeId: string) {
  return http.patch<IGiftExchange>(`/gift/exchange/${exchangeId}/receive`)
}

/** 取消兑换 */
export function cancelExchange(exchangeId: string, reason?: string) {
  return http.patch<IGiftExchange>(`/gift/exchange/${exchangeId}/cancel`, reason ? { reason } : undefined)
}

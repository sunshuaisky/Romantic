import type { ICoupleInfo, IInviteResult } from './types/romantic'
import { http } from '@/http/http'

/** 生成邀请码 */
export function generateInvite() {
  return http.post<IInviteResult>('/couple/invite')
}

/** 绑定情侣 */
export function bindCouple(inviteCode: string) {
  return http.post<ICoupleInfo>('/couple/bind', { inviteCode })
}

/** 解除绑定 */
export function unbindCouple() {
  return http.delete<void>('/couple/unbind')
}

/** 获取情侣信息 */
export function getCoupleInfo() {
  return http.get<ICoupleInfo | null>('/couple/info')
}

/** 更新情侣信息 */
export function updateCoupleInfo(data: { anniversary?: string }) {
  return http.put<ICoupleInfo>('/couple/info', data)
}

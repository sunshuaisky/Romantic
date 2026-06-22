import type { IWxLoginResult } from './types/romantic'
import { http } from '@/http/http'

/** 微信登录 */
export function wxLoginRomantic(data: { code: string, nickname?: string, avatar?: string }) {
  return http.post<IWxLoginResult>('/auth/wx-login', data)
}

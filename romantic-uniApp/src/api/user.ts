import type { IUpdateUserParams, IUser } from './types/romantic'
import { http } from '@/http/http'

/** 获取个人资料 */
export function getUserProfile() {
  return http.get<IUser>('/user/profile')
}

/** 更新个人资料 */
export function updateUserProfile(data: IUpdateUserParams) {
  return http.put<IUser>('/user/profile', data)
}

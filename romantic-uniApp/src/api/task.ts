import type {
  ICreateTaskParams,
  IPageResult,
  IQueryTaskParams,
  ITask,
  ITaskStats,
} from './types/romantic'
import { http } from '@/http/http'

/** 创建任务 */
export function createTask(data: ICreateTaskParams) {
  return http.post<ITask>('/task', data)
}

/** 获取任务列表 */
export function getTaskList(query?: IQueryTaskParams) {
  return http.get<IPageResult<ITask>>('/task', query)
}

/** 获取任务详情 */
export function getTaskDetail(id: string) {
  return http.get<ITask>(`/task/${id}`)
}

/** 获取任务统计 */
export function getTaskStats() {
  return http.get<ITaskStats>('/task/stats')
}

/** 接受任务 */
export function acceptTask(id: string) {
  return http.put<ITask>(`/task/${id}/accept`)
}

/** 开始任务 */
export function startTask(id: string) {
  return http.put<ITask>(`/task/${id}/start`)
}

/** 完成任务 */
export function completeTask(id: string) {
  return http.put<ITask>(`/task/${id}/complete`)
}

/** 确认任务 */
export function confirmTask(id: string) {
  return http.put<ITask>(`/task/${id}/confirm`)
}

/** 拒绝任务 */
export function rejectTask(id: string, reason?: string) {
  return http.put<ITask>(`/task/${id}/reject`, { reason })
}

/** 取消任务 */
export function cancelTask(id: string) {
  return http.put<ITask>(`/task/${id}/cancel`)
}

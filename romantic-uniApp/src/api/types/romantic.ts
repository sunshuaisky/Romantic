// 用户相关类型
export interface IUser {
  id: string
  nickname: string
  avatar: string
  gender: string
  birthday?: string
  signature?: string
}

export interface IUpdateUserParams {
  nickname?: string
  avatar?: string
  gender?: string
  birthday?: string
  signature?: string
}

// 情侣关系类型
export interface ICoupleInfo {
  coupleId: string
  partnerId: string
  anniversary?: string
  boundAt: string
  userNickname?: string
  userAvatar?: string
  partnerNickname?: string
  partnerAvatar?: string
}

export interface IInviteResult {
  inviteCode: string
  expiresAt: string
}

// 任务相关类型
export type TaskStatus = 'pending' | 'accepted' | 'in_progress' | 'completed' | 'confirmed' | 'rejected' | 'cancelled'
export type TaskCategory = 'housework' | 'romance' | 'health' | 'learning' | 'custom'

export interface ITask {
  id: string
  coupleId: string
  creatorId: string
  assigneeId: string
  title: string
  description?: string
  category: TaskCategory
  points: number
  status: TaskStatus
  deadline?: string
  completedAt?: string
  confirmedAt?: string
  rejectReason?: string
  createdAt: string
  updatedAt: string
}

export interface ICreateTaskParams {
  title: string
  description?: string
  category?: TaskCategory
  points?: number
  assigneeId: string
  deadline?: string
}

export interface IQueryTaskParams {
  page?: number
  pageSize?: number
  status?: TaskStatus
  category?: TaskCategory
  role?: 'creator' | 'assignee'
}

export interface ITaskStats {
  total: number
  completed: number
  pending: number
  inProgress: number
}

// 积分相关类型
export type PointsType = 'earn' | 'spend' | 'refund'
export type PointsSource = 'task_reward' | 'gift_exchange' | 'system_grant' | 'manual_adjust'

export interface IPointsBalance {
  balance: number
  totalEarned: number
  totalSpent: number
}

export interface IPointsRecord {
  id: string
  userId: string
  coupleId: string
  type: PointsType
  source: PointsSource
  amount: number
  balanceAfter: number
  referenceId?: string
  remark: string
  createdAt: string
}

export interface IQueryPointsParams {
  page?: number
  pageSize?: number
  type?: PointsType
  source?: PointsSource
}

export interface IPointsRanking {
  userId: string
  balance: number
  totalEarned: number
  totalSpent: number
}

// 礼物相关类型
export interface IGift {
  id: string
  coupleId: string
  creatorId: string
  name: string
  description?: string
  image: string
  pointsCost: number // 0 表示未定价
  quantity: number // 礼物总数量
  remainingQuantity: number // 剩余可兑换数量
  pricedBy?: string // 设定积分的用户ID
  pricedAt?: string // 设定积分的时间
  isActive: boolean
  createdAt: string
  updatedAt: string
}

export interface ICreateGiftParams {
  name: string
  description?: string
  image?: string
  quantity?: number
}

export interface ISetGiftPriceParams {
  pointsCost: number
}

export interface IUpdateGiftParams {
  name?: string
  description?: string
  image?: string
  isActive?: boolean
}

// 兑换状态: pending(待确认) -> confirmed(已确认) -> completed(已完成)
export type ExchangeStatus = 'pending' | 'confirmed' | 'completed' | 'cancelled'

export interface IGiftExchange {
  id: string
  coupleId: string
  userId: string // 兑换者
  giftId: string
  giftName: string
  pointsCost: number
  quantity: number // 兑换数量
  status: ExchangeStatus
  cancelReason?: string // 拒绝/取消原因
  confirmedAt?: string // 发布者确认时间
  receivedAt?: string // 兑换者确认收到时间
  createdAt: string
  updatedAt: string
}

// 微信登录响应
export interface IWxLoginResult {
  token: string
  user: IUser
}

// 分页结果
export interface IPageResult<T> {
  list: T[]
  total: number
  page: number
  pageSize: number
}

<script lang="ts" setup>
import type { IGift, IGiftExchange, ITask } from '@/api/types/romantic'
import { getGiftExchanges, getGiftList, getMyExchanges } from '@/api/gift'
import { getTaskList } from '@/api/task'
import { useRomanticAuth } from '@/hooks/useRomanticAuth'
import { useCoupleStore } from '@/store/couple'
import { usePointsStore } from '@/store/points'
import { useTokenStore } from '@/store/token'
import { useUserStore } from '@/store/user'
import { getEnvBaseUrl } from '@/utils'

defineOptions({
  name: 'Home',
})
definePage({
  type: 'home',
  style: {
    navigationBarTitleText: '首页',
  },
})

const coupleStore = useCoupleStore()
const pointsStore = usePointsStore()
const tokenStore = useTokenStore()
const userStore = useUserStore()
const { wxLogin } = useRomanticAuth()

const loading = ref(false)
const showNicknameModal = ref(false)
const tempAvatar = ref('')
const nicknameInput = ref('')
const isSubmitting = ref(false)
const pendingExchanges = ref<IGiftExchange[]>([])
const pendingPriceGifts = ref<IGift[]>([])
const pendingConfirmTasks = ref<ITask[]>([])

// 计算在一起的天数
const togetherDays = computed(() => {
  if (!coupleStore.coupleInfo?.boundAt)
    return 0
  const boundDate = new Date(coupleStore.coupleInfo.boundAt)
  const now = new Date()
  const diff = now.getTime() - boundDate.getTime()
  return Math.floor(diff / (1000 * 60 * 60 * 24))
})

// 纪念日倒计时
const anniversaryCountdown = computed(() => {
  if (!coupleStore.coupleInfo?.anniversary)
    return null
  const anniversary = new Date(coupleStore.coupleInfo.anniversary)
  const now = new Date()
  const thisYear = new Date(now.getFullYear(), anniversary.getMonth(), anniversary.getDate())
  if (thisYear.getTime() < now.getTime()) {
    thisYear.setFullYear(thisYear.getFullYear() + 1)
  }
  const diff = thisYear.getTime() - now.getTime()
  return Math.ceil(diff / (1000 * 60 * 60 * 24))
})

async function fetchData() {
  if (!tokenStore.hasLogin)
    return
  loading.value = true
  try {
    await coupleStore.fetchCoupleInfo()
    if (coupleStore.isBound) {
      await pointsStore.fetchBalance()
      await Promise.all([fetchGiftData(), fetchTaskData()])
    }
  }
  catch (e) {
    console.error('fetchData error', e)
  }
  finally {
    loading.value = false
  }
}

// 选择头像后弹出昵称输入
function onChooseAvatar(e: any) {
  const { avatarUrl } = e.detail
  tempAvatar.value = avatarUrl
  nicknameInput.value = ''
  showNicknameModal.value = true
}

// 昵称输入
function onNicknameInput(e: any) {
  nicknameInput.value = e.detail.value
}

// 确认登录
async function confirmLogin() {
  const nickname = nicknameInput.value.trim()
  if (!nickname) {
    uni.showToast({ title: '请输入昵称', icon: 'none' })
    return
  }

  if (isSubmitting.value)
    return
  isSubmitting.value = true
  showNicknameModal.value = false

  try {
    uni.showLoading({ title: '登录中...' })

    const res = await wxLogin({
      nickname,
      avatar: tempAvatar.value,
    })
    if (!res)
      return
    await fetchData()
  }
  catch (e: any) {
    console.error('登录失败', e)
    uni.showToast({ title: e?.message || '登录失败', icon: 'none' })
  }
  finally {
    uni.hideLoading()
    isSubmitting.value = false
  }
}

function goToBind() {
  uni.navigateTo({ url: '/pages/couple/bind' })
}

function resolveAvatarUrl(avatar: string) {
  if (avatar.startsWith('http'))
    return avatar
  return `${getEnvBaseUrl()}${avatar}`
}

function goToTask() {
  uni.switchTab({ url: '/pages/task/task' })
}

function goToGift() {
  uni.switchTab({ url: '/pages/gift/gift' })
}

function goToGiftDetail(id: string) {
  uni.navigateTo({ url: `/pages/gift/detail?id=${id}` })
}

function goToTaskDetail(id: string) {
  uni.navigateTo({ url: `/pages/task/detail?id=${id}` })
}

async function fetchTaskData() {
  try {
    const userId = String(userStore.userInfo?.userId)
    const res = await getTaskList({ status: 'completed', pageSize: 5 })
    pendingConfirmTasks.value = res.list.filter(t =>
      String(t.creatorId) === userId,
    ).slice(0, 3)
  }
  catch (e) {
    console.error(e)
  }
}

async function fetchGiftData() {
  try {
    const userId = String(userStore.userInfo?.userId)
    const giftRes = await getGiftList({ page: 1, pageSize: 50 })
    pendingPriceGifts.value = giftRes.list.filter(g =>
      String(g.creatorId) !== userId && (!g.pointsCost || g.pointsCost === 0),
    ).slice(0, 3)

    const [myEx, giftEx] = await Promise.all([
      getMyExchanges({ page: 1, pageSize: 50 }),
      getGiftExchanges({ page: 1, pageSize: 50 }),
    ])
    const allPending = new Map<string, IGiftExchange>()
    for (const e of myEx.list) {
      if (e.status === 'pending')
        allPending.set(e.id, e)
    }
    for (const e of giftEx.list) {
      if (e.status === 'pending')
        allPending.set(e.id, e)
    }
    pendingExchanges.value = [...allPending.values()].slice(0, 3)
  }
  catch (e) {
    console.error(e)
  }
}

onShow(() => {
  tokenStore.updateNowTime()
  fetchData()
})
</script>

<template>
  <view class="min-h-screen from-romantic-blush via-white to-romantic-peach/30 bg-gradient-to-b pb-safe">
    <!-- 未登录状态 -->
    <view v-if="!tokenStore.hasLogin" class="min-h-[70vh] flex flex-col items-center justify-center px-8">
      <!-- 爱心动画容器 -->
      <view class="relative mb-8 h-32 w-32">
        <view class="absolute inset-0 animate-pulse rounded-full from-romantic-rose/20 to-romantic-pink/20 bg-gradient-to-br" />
        <view class="absolute inset-2 rounded-full from-romantic-rose/30 to-romantic-pink/30 bg-gradient-to-br" />
        <view class="absolute inset-0 center">
          <text class="i-carbon-favorite-filled text-6xl text-primary" />
        </view>
      </view>
      <text class="mb-2 text-xl text-text font-bold">情侣专属空间</text>
      <text class="mb-8 text-center text-sm text-text-muted">登录后开启你们的甜蜜之旅</text>
      <!-- 点击直接选择头像并登录 -->
      <button
        open-type="chooseAvatar"
        class="w-60 rounded-full bg-primary py-3.5 text-center text-base text-white font-medium shadow-lg shadow-primary/30"
        @chooseavatar="onChooseAvatar"
      >
        微信登录
      </button>
    </view>

    <!-- 已登录但未绑定状态 -->
    <view v-else-if="!coupleStore.isBound" class="min-h-[70vh] flex flex-col items-center justify-center px-8">
      <!-- 爱心动画容器 -->
      <view class="relative mb-8 h-32 w-32">
        <view class="absolute inset-0 animate-pulse rounded-full from-romantic-rose/20 to-romantic-pink/20 bg-gradient-to-br" />
        <view class="absolute inset-2 rounded-full from-romantic-rose/30 to-romantic-pink/30 bg-gradient-to-br" />
        <view class="absolute inset-0 center">
          <text class="i-carbon-favorite-filled text-6xl text-primary" />
        </view>
      </view>
      <text class="mb-2 text-xl text-text font-bold">还没有绑定另一半</text>
      <text class="mb-8 text-center text-sm text-text-muted">邀请 TA 一起开始甜蜜之旅吧</text>
      <wd-button type="primary" size="large" round custom-class="!bg-primary !shadow-lg" @click="goToBind">
        去绑定
      </wd-button>
    </view>

    <!-- 已绑定状态 -->
    <view v-else class="px-4 pt-6">
      <!-- 情侣信息卡片 - 白色背景饱满版 -->
      <view class="soft-shadow-md mb-4 overflow-hidden rounded-3xl bg-white px-6 py-7">
        <view class="flex items-center justify-center">
          <!-- 我的头像 + 昵称 -->
          <view class="flex flex-col items-center">
            <view class="avatar-glow-ring">
              <image
                v-if="coupleStore.coupleInfo?.userAvatar"
                :src="resolveAvatarUrl(coupleStore.coupleInfo.userAvatar)"
                class="h-[68px] w-[68px] border-2 border-white rounded-full"
                mode="aspectFill"
              />
              <view v-else class="h-[68px] w-[68px] center border-2 border-white rounded-full bg-romantic-blush">
                <text class="i-carbon-person text-3xl text-text-muted" />
              </view>
            </view>
            <text class="mt-2.5 text-[15px] text-text font-bold">{{ coupleStore.coupleInfo?.userNickname || '我' }}</text>
          </view>
          <!-- 爱心连接 -->
          <view class="mx-5 h-10 w-10 center rounded-full from-primary to-romantic-pink bg-gradient-to-br shadow-primary">
            <text class="i-carbon-favorite-filled text-lg text-white" />
          </view>
          <!-- TA头像 + 昵称 -->
          <view class="flex flex-col items-center">
            <view class="avatar-glow-ring">
              <image
                v-if="coupleStore.coupleInfo?.partnerAvatar"
                :src="resolveAvatarUrl(coupleStore.coupleInfo.partnerAvatar)"
                class="h-[68px] w-[68px] border-2 border-white rounded-full"
                mode="aspectFill"
              />
              <view v-else class="h-[68px] w-[68px] center border-2 border-white rounded-full bg-romantic-blush">
                <text class="i-carbon-person text-3xl text-text-muted" />
              </view>
            </view>
            <text class="mt-2.5 text-[15px] text-text font-bold">{{ coupleStore.coupleInfo?.partnerNickname || 'TA' }}</text>
          </view>
        </view>
      </view>

      <!-- 积分概览卡片 -->
      <view class="mb-4 glass-card p-5 soft-shadow">
        <view class="mb-4 flex items-center justify-between">
          <view class="flex items-center gap-2">
            <view class="h-8 w-8 center rounded-full bg-accent/10">
              <text class="i-carbon-star-filled text-lg text-accent" />
            </view>
            <text class="text-base text-text font-bold">我的积分</text>
          </view>
          <text class="text-2xl text-accent font-bold">{{ pointsStore.balance.balance }}</text>
        </view>
        <view class="flex rounded-xl bg-romantic-blush/50 p-3">
          <view class="flex-1 text-center">
            <text class="block text-lg text-primary font-bold">{{ pointsStore.balance.totalEarned }}</text>
            <text class="text-xs text-text-muted">累计获得</text>
          </view>
          <view class="w-px bg-romantic-peach" />
          <view class="flex-1 text-center">
            <text class="block text-lg text-accent font-bold">{{ pointsStore.balance.totalSpent }}</text>
            <text class="text-xs text-text-muted">累计消费</text>
          </view>
        </view>
      </view>

      <!-- 快捷入口 -->
      <view class="grid grid-cols-2 gap-3">
        <view
          class="flex flex-col cursor-pointer items-center glass-card py-6 soft-shadow transition-transform active:scale-98"
          @click="goToTask"
        >
          <view class="mb-3 h-14 w-14 center rounded-2xl from-accent to-amber-400 bg-gradient-to-br shadow-md">
            <text class="i-carbon-task text-2xl text-white" />
          </view>
          <text class="text-sm text-text font-medium">任务中心</text>
          <text class="mt-1 text-xs text-text-muted">完成任务赚积分</text>
        </view>
        <view
          class="flex flex-col cursor-pointer items-center glass-card py-6 soft-shadow transition-transform active:scale-98"
          @click="goToGift"
        >
          <view class="mb-3 h-14 w-14 center rounded-2xl from-romantic-rose to-romantic-pink bg-gradient-to-br shadow-md">
            <text class="i-carbon-gift text-2xl text-white" />
          </view>
          <text class="text-sm text-text font-medium">礼物</text>
          <text class="mt-1 text-xs text-text-muted">用积分兑好礼</text>
        </view>
      </view>

      <!-- 待确认的任务 -->
      <view v-if="pendingConfirmTasks.length > 0" class="mt-4">
        <view class="mb-3 flex items-center justify-between">
          <view class="flex items-center gap-2">
            <text class="i-carbon-checkmark-outline text-lg text-[#F59E0B]" />
            <text class="text-sm text-text font-bold">待确认的任务</text>
          </view>
          <view class="flex cursor-pointer items-center gap-0.5" @click="goToTask">
            <text class="text-xs text-text-muted">查看全部</text>
            <text class="i-carbon-chevron-right text-xs text-text-muted" />
          </view>
        </view>
        <view class="space-y-2">
          <view
            v-for="task in pendingConfirmTasks"
            :key="task.id"
            class="flex cursor-pointer items-center gap-3 glass-card p-4 soft-shadow"
            @click="goToTaskDetail(task.id)"
          >
            <view class="h-10 w-10 flex items-center justify-center rounded-xl bg-[#FEF3C7]">
              <text class="i-carbon-checkmark-outline text-lg text-[#F59E0B]" />
            </view>
            <view class="flex-1">
              <text class="block text-sm text-text font-bold">{{ task.title }}</text>
              <view class="mt-0.5 flex items-center gap-1">
                <text class="i-carbon-star-filled text-xs text-accent" />
                <text class="text-xs text-accent">{{ task.points }} 积分</text>
                <text class="ml-1 text-xs text-[#D97706]">执行者已完成，等待你确认</text>
              </view>
            </view>
            <text class="i-carbon-chevron-right text-sm text-text-muted" />
          </view>
        </view>
      </view>

      <!-- 待确认的兑换 -->
      <view v-if="pendingExchanges.length > 0" class="mt-4">
        <view class="mb-3 flex items-center justify-between">
          <view class="flex items-center gap-2">
            <text class="i-carbon-pending text-lg text-[#F59E0B]" />
            <text class="text-sm text-text font-bold">待确认的兑换</text>
          </view>
          <view class="flex cursor-pointer items-center gap-0.5" @click="goToGift">
            <text class="text-xs text-text-muted">查看全部</text>
            <text class="i-carbon-chevron-right text-xs text-text-muted" />
          </view>
        </view>
        <view class="space-y-2">
          <view
            v-for="exchange in pendingExchanges"
            :key="exchange.id"
            class="flex cursor-pointer items-center gap-3 glass-card p-4 soft-shadow"
            @click="goToGiftDetail(exchange.giftId)"
          >
            <view class="h-10 w-10 flex items-center justify-center rounded-xl bg-[#FEF3C7]">
              <text class="i-carbon-pending text-lg text-[#F59E0B]" />
            </view>
            <view class="flex-1">
              <text class="block text-sm text-text font-bold">{{ exchange.giftName }}</text>
              <view class="mt-0.5 flex items-center gap-1">
                <text class="i-carbon-star-filled text-xs text-accent" />
                <text class="text-xs text-accent">{{ exchange.pointsCost }} 积分</text>
                <text class="ml-1 text-xs text-[#D97706]">
                  {{ String(exchange.userId) === String(userStore.userInfo?.userId) ? '等待对方确认' : '等待你确认' }}
                </text>
              </view>
            </view>
            <text class="i-carbon-chevron-right text-sm text-text-muted" />
          </view>
        </view>
      </view>

      <!-- 待定价的礼物 -->
      <view v-if="pendingPriceGifts.length > 0" class="mt-4">
        <view class="mb-3 flex items-center justify-between">
          <view class="flex items-center gap-2">
            <text class="i-carbon-edit text-lg text-accent" />
            <text class="text-sm text-text font-bold">待定价的礼物</text>
          </view>
          <view class="flex cursor-pointer items-center gap-0.5" @click="goToGift">
            <text class="text-xs text-text-muted">查看全部</text>
            <text class="i-carbon-chevron-right text-xs text-text-muted" />
          </view>
        </view>
        <view class="space-y-2">
          <view
            v-for="gift in pendingPriceGifts"
            :key="gift.id"
            class="flex cursor-pointer items-center gap-3 glass-card p-4 soft-shadow"
            @click="goToGiftDetail(gift.id)"
          >
            <view class="h-10 w-10 flex items-center justify-center rounded-xl bg-accent/10">
              <text class="i-carbon-gift text-lg text-accent" />
            </view>
            <view class="flex-1">
              <text class="block text-sm text-text font-bold">{{ gift.name }}</text>
              <text class="mt-0.5 text-xs text-accent/70">TA发布的，等待你定价</text>
            </view>
            <text class="i-carbon-chevron-right text-sm text-text-muted" />
          </view>
        </view>
      </view>
    </view>

    <!-- 昵称输入弹窗 -->
    <wd-popup v-model="showNicknameModal" position="bottom" round custom-style="padding: 0; padding-bottom: env(safe-area-inset-bottom);" :z-index="2000">
      <view class="nickname-modal">
        <!-- 顶部装饰渐变 -->
        <view class="modal-header">
          <view class="header-decoration">
            <view class="deco-circle deco-1" />
            <view class="deco-circle deco-2" />
          </view>
          <text class="header-title">完善个人信息</text>
          <text class="header-subtitle">设置你的昵称，开启甜蜜之旅</text>
        </view>

        <!-- 头像预览 -->
        <view class="avatar-preview">
          <image :src="tempAvatar" class="avatar-img" mode="aspectFill" />
          <view class="avatar-badge">
            <text class="i-carbon-checkmark-filled text-xs text-white" />
          </view>
        </view>

        <!-- 昵称输入 -->
        <view class="input-section">
          <view class="input-wrapper">
            <text class="i-carbon-user mr-3 text-lg text-gray-400" />
            <input
              type="nickname"
              :value="nicknameInput"
              placeholder="点击获取微信昵称"
              class="nickname-input"
              @input="onNicknameInput"
              @confirm="confirmLogin"
            >
          </view>
          <text class="input-hint">点击输入框可快速使用微信昵称</text>
        </view>

        <!-- 确认按钮 -->
        <view class="button-section">
          <button
            class="confirm-btn"
            :class="{ 'btn-disabled': !nicknameInput.trim() || isSubmitting }"
            :disabled="!nicknameInput.trim() || isSubmitting"
            @click="confirmLogin"
          >
            <text v-if="isSubmitting" class="i-carbon-renew mr-2 animate-spin" />
            <text>{{ isSubmitting ? '登录中...' : '确认登录' }}</text>
          </button>
        </view>
      </view>
    </wd-popup>
  </view>
</template>

<style scoped lang="scss">
.avatar-glow-ring {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 76px;
  height: 76px;
  border-radius: 50%;
  background: linear-gradient(135deg, #e11d48, #fb7185);
}

.nickname-modal {
  padding: 0 24px 24px;
}

.modal-header {
  position: relative;
  padding: 24px 0 20px;
  text-align: center;
}

.header-decoration {
  position: absolute;
  top: 0;
  left: 50%;
  transform: translateX(-50%);
  width: 200px;
  height: 100px;
  overflow: hidden;
  pointer-events: none;
}

.deco-circle {
  position: absolute;
  border-radius: 50%;
  opacity: 0.6;

  &.deco-1 {
    width: 80px;
    height: 80px;
    background: linear-gradient(135deg, rgba(225, 29, 72, 0.2), rgba(251, 113, 133, 0.1));
    top: -20px;
    left: 20px;
  }

  &.deco-2 {
    width: 60px;
    height: 60px;
    background: linear-gradient(135deg, rgba(251, 113, 133, 0.15), rgba(225, 29, 72, 0.1));
    top: 10px;
    right: 30px;
  }
}

.header-title {
  position: relative;
  display: block;
  font-size: 20px;
  font-weight: 700;
  color: #1f2937;
  margin-bottom: 6px;
}

.header-subtitle {
  position: relative;
  display: block;
  font-size: 13px;
  color: #9ca3af;
}

.avatar-preview {
  position: relative;
  width: 80px;
  height: 80px;
  margin: 0 auto 20px;
}

.avatar-img {
  width: 100%;
  height: 100%;
  border-radius: 50%;
  border: 3px solid white;
  box-shadow: 0 4px 12px rgba(225, 29, 72, 0.2);
}

.avatar-badge {
  position: absolute;
  bottom: 0;
  right: 0;
  width: 24px;
  height: 24px;
  background: linear-gradient(135deg, #e11d48, #fb7185);
  border-radius: 50%;
  border: 2px solid white;
  display: flex;
  align-items: center;
  justify-content: center;
}

.input-section {
  margin-bottom: 20px;
}

.input-wrapper {
  display: flex;
  align-items: center;
  background: #f9fafb;
  border: 1.5px solid #e5e7eb;
  border-radius: 14px;
  padding: 0 16px;
  transition: all 0.2s ease;

  &:focus-within {
    border-color: #e11d48;
    background: white;
    box-shadow: 0 0 0 3px rgba(225, 29, 72, 0.1);
  }
}

.nickname-input {
  flex: 1;
  height: 48px;
  font-size: 15px;
  color: #1f2937;
}

.input-hint {
  display: block;
  margin-top: 8px;
  font-size: 12px;
  color: #9ca3af;
  text-align: center;
}

.button-section {
  padding-top: 4px;
}

.confirm-btn {
  width: 100%;
  height: 50px;
  background: linear-gradient(135deg, #e11d48, #fb7185);
  border-radius: 14px;
  border: none;
  font-size: 16px;
  font-weight: 600;
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s ease;

  &:active:not(.btn-disabled) {
    transform: scale(0.98);
    opacity: 0.9;
  }

  &.btn-disabled {
    background: #e5e7eb;
    color: #9ca3af;
  }
}
</style>

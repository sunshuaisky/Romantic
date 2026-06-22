<script lang="ts" setup>
import type { IPointsRecord, ITaskStats } from '@/api/types/romantic'
import { getPointsRecords } from '@/api/points'
import { getTaskStats } from '@/api/task'
import { updateUserProfile } from '@/api/user'
import { useRomanticAuth } from '@/hooks/useRomanticAuth'
import { useCoupleStore } from '@/store/couple'
import { usePointsStore } from '@/store/points'
import { useTokenStore } from '@/store/token'
import { useUserStore } from '@/store/user'
import { uploadFileUrl, useUpload } from '@/utils/uploadFile'

definePage({
  style: {
    navigationBarTitleText: '我的',
  },
})

const tokenStore = useTokenStore()
const userStore = useUserStore()
const coupleStore = useCoupleStore()
const pointsStore = usePointsStore()
const { loginLoading, wxLogin } = useRomanticAuth()

const taskStats = ref<ITaskStats | null>(null)
const recentRecords = ref<IPointsRecord[]>([])
const nicknameDialogVisible = ref(false)
const nicknameInput = ref('')

async function fetchData() {
  if (!tokenStore.hasLogin || !coupleStore.isBound)
    return
  try {
    // 确保用户信息已加载
    await userStore.fetchUserInfo()
    const [stats, records] = await Promise.all([
      getTaskStats(),
      getPointsRecords({ page: 1, pageSize: 5 }),
    ])
    taskStats.value = stats
    recentRecords.value = records.list
    await pointsStore.fetchBalance()
  }
  catch (e) {
    console.error(e)
  }
}

// 微信登录
async function handleWxLogin() {
  const res = await wxLogin()
  if (res)
    await fetchData()
}

function handleLogout() {
  uni.showModal({
    title: '提示',
    content: '确定要退出登录吗？',
    success: async (res) => {
      if (res.confirm) {
        await tokenStore.logout()
        coupleStore.clearCoupleInfo()
        pointsStore.clearPoints()
        uni.switchTab({ url: '/pages/index/index' })
      }
    },
  })
}

function handleUnbind() {
  uni.showModal({
    title: '解除绑定',
    content: '确定要解除情侣关系吗？解绑后数据将被保留，可以重新绑定。',
    success: async (res) => {
      if (res.confirm) {
        try {
          await coupleStore.unbind()
          uni.showToast({ title: '已解绑', icon: 'success' })
        }
        catch (e) {
          console.error(e)
        }
      }
    },
  })
}

const sourceLabels: Record<string, string> = {
  task_reward: '任务奖励',
  gift_exchange: '礼物兑换',
  system_grant: '系统发放',
  manual_adjust: '手动调整',
}

function goToExchanges() {
  uni.navigateTo({ url: '/pages/gift/exchanges' })
}

// 头像上传
function handleAvatarUpload() {
  const { run } = useUpload<{ avatar: string }>(
    uploadFileUrl.USER_AVATAR,
    {},
    {
      maxSize: 5,
      sourceType: ['album', 'camera'],
      onSuccess: (res: any) => {
        userStore.setUserAvatar(res.avatar)
        uni.showToast({ title: '头像已更新', icon: 'success' })
      },
      onError: () => {
        uni.showToast({ title: '上传失败', icon: 'none' })
      },
    },
  )
  run()
}

// 昵称编辑
function openNicknameDialog() {
  nicknameInput.value = userStore.userInfo.nickname || ''
  nicknameDialogVisible.value = true
}

async function handleNicknameConfirm() {
  const name = nicknameInput.value.trim()
  if (!name) {
    uni.showToast({ title: '请输入昵称', icon: 'none' })
    return
  }
  try {
    await updateUserProfile({ nickname: name })
    userStore.setUserInfo({ ...userStore.userInfo, nickname: name })
    nicknameDialogVisible.value = false
    uni.showToast({ title: '昵称已更新', icon: 'success' })
  }
  catch (e) {
    console.error(e)
    uni.showToast({ title: '更新失败', icon: 'none' })
  }
}

function resolveAvatarUrl(avatar: string) {
  if (avatar.startsWith('http'))
    return avatar
  return `http://localhost:3000${avatar}`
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
      <view class="relative mb-8 h-32 w-32">
        <view class="absolute inset-0 animate-pulse rounded-full from-romantic-rose/20 to-romantic-pink/20 bg-gradient-to-br" />
        <view class="absolute inset-2 rounded-full from-romantic-rose/30 to-romantic-pink/30 bg-gradient-to-br" />
        <view class="absolute inset-0 center">
          <text class="i-carbon-favorite-filled text-6xl text-primary" />
        </view>
      </view>
      <text class="mb-2 text-xl text-text font-bold">请先登录</text>
      <text class="mb-8 text-center text-sm text-text-muted">登录后查看个人信息</text>
      <wd-button
        type="primary"
        size="large"
        round
        custom-class="!bg-primary !shadow-lg"
        @click="handleWxLogin"
      >
        微信登录
      </wd-button>
    </view>

    <!-- 已登录状态 -->
    <view v-else>
      <!-- 合并用户+积分卡片 - 白色背景 -->
      <view class="px-4 pt-safe">
        <view class="soft-shadow-md mt-3 overflow-hidden rounded-2xl bg-white">
          <view class="px-5 pb-4 pt-5">
            <!-- 上部：头像 + 用户信息 + 积分 -->
            <view class="flex items-center">
              <!-- 头像 - 点击可编辑 -->
              <view class="relative" @click="handleAvatarUpload">
                <view class="avatar-ring-me-white">
                  <image
                    v-if="userStore.userInfo.avatar"
                    :src="resolveAvatarUrl(userStore.userInfo.avatar)"
                    class="h-13 w-13 border-2 border-white rounded-full"
                    mode="aspectFill"
                  />
                  <view v-else class="h-13 w-13 center border-2 border-white rounded-full bg-romantic-blush">
                    <text class="i-carbon-person text-2xl text-text-muted" />
                  </view>
                </view>
                <!-- 编辑图标 -->
                <view class="absolute h-5 w-5 center rounded-full bg-white shadow -bottom-0.5 -right-0.5">
                  <text :class="coupleStore.isBound ? 'i-carbon-favorite-filled' : 'i-carbon-camera'" class="text-xs text-primary" />
                </view>
              </view>

              <view class="ml-4 flex-1">
                <!-- 用户昵称 - 点击可编辑 -->
                <view class="mb-1.5 flex items-center gap-1" @click="openNicknameDialog">
                  <text class="text-lg text-text font-bold">
                    {{ userStore.userInfo.nickname || '未设置昵称' }}
                  </text>
                  <text class="i-carbon-edit text-xs text-text-muted" />
                </view>
                <!-- 积分余额 -->
                <view class="inline-flex items-center gap-1 rounded-xl bg-romantic-blush px-3 py-1.5">
                  <text class="i-carbon-star-filled text-sm text-accent" />
                  <text class="text-base text-primary font-bold">{{ pointsStore.balance.balance || 0 }}</text>
                  <text class="text-xs text-text-muted">积分</text>
                </view>
              </view>
            </view>

            <!-- 下部：统计行 -->
            <view v-if="coupleStore.isBound" class="bg-romantic-mist mt-4 flex rounded-2xl py-3.5">
              <view class="flex-1 text-center">
                <view class="flex items-center justify-center gap-1">
                  <text class="i-carbon-checkmark-filled text-sm text-primary/80" />
                  <text class="text-lg text-primary font-bold">{{ taskStats?.completed || 0 }}</text>
                </view>
                <text class="mt-1 block text-xs text-text-muted font-medium">完成任务</text>
              </view>
              <view class="w-px bg-romantic-peach/50" />
              <view class="flex-1 text-center">
                <view class="flex items-center justify-center gap-1">
                  <text class="i-carbon-play-filled text-sm text-accent/80" />
                  <text class="text-lg text-accent font-bold">{{ taskStats?.inProgress || 0 }}</text>
                </view>
                <text class="mt-1 block text-xs text-text-muted font-medium">进行中</text>
              </view>
              <view class="w-px bg-romantic-peach/50" />
              <view class="flex-1 text-center">
                <view class="flex items-center justify-center gap-1">
                  <text class="i-carbon-arrow-up text-sm text-primary/80" />
                  <text class="text-lg text-primary font-bold">{{ pointsStore.balance.totalEarned || 0 }}</text>
                </view>
                <text class="mt-1 block text-xs text-text-muted font-medium">累计获得</text>
              </view>
            </view>
          </view>
        </view>
      </view>

      <!-- 最近积分记录 -->
      <view v-if="coupleStore.isBound && recentRecords.length > 0" class="mx-4 mt-4">
        <view class="overflow-hidden glass-card soft-shadow">
          <view class="flex items-center gap-2 border-b border-romantic-peach/30 px-4 py-3">
            <view class="h-8 w-8 center rounded-lg bg-primary/10">
              <text class="i-carbon-chart-line text-base text-primary" />
            </view>
            <text class="text-sm text-text font-bold">最近积分变动</text>
          </view>
          <view class="px-4">
            <view
              v-for="(record, index) in recentRecords"
              :key="record.id"
              class="flex items-center justify-between py-3"
              :class="index < recentRecords.length - 1 ? 'border-b border-romantic-peach/30' : ''"
            >
              <view class="flex items-center gap-3">
                <view
                  class="h-9 w-9 center rounded-full"
                  :class="record.type === 'spend' ? 'bg-danger/10' : 'bg-primary/10'"
                >
                  <text
                    class="text-base"
                    :class="record.type === 'spend' ? 'i-carbon-arrow-up text-danger' : 'i-carbon-arrow-down text-primary'"
                  />
                </view>
                <view>
                  <text class="block text-sm text-text font-medium">{{ sourceLabels[record.source] || record.source }}</text>
                  <text class="text-xs text-text-muted">{{ record.remark }}</text>
                </view>
              </view>
              <text
                class="text-base font-bold"
                :class="record.type === 'spend' ? 'text-danger' : 'text-primary'"
              >
                {{ record.type === 'spend' ? '-' : '+' }}{{ record.amount }}
              </text>
            </view>
          </view>
        </view>
      </view>

      <!-- 功能入口 -->
      <view class="mx-4 mt-4">
        <view class="overflow-hidden glass-card soft-shadow">
          <view
            v-if="coupleStore.isBound"
            class="flex cursor-pointer items-center justify-between px-4 py-4 transition-colors active:bg-romantic-blush/50"
            @click="goToExchanges"
          >
            <view class="flex items-center gap-3">
              <view class="h-9 w-9 center rounded-xl bg-accent/10">
                <text class="i-carbon-receipt text-lg text-accent" />
              </view>
              <text class="text-sm text-text">我的兑换记录</text>
            </view>
            <text class="i-carbon-chevron-right text-text-muted" />
          </view>

          <view class="mx-4 h-px bg-romantic-peach/50" />

          <view
            v-if="coupleStore.isBound"
            class="flex cursor-pointer items-center justify-between px-4 py-4 transition-colors active:bg-romantic-blush/50"
            @click="handleUnbind"
          >
            <view class="flex items-center gap-3">
              <view class="h-9 w-9 center rounded-xl bg-danger/10">
                <text class="i-carbon-unlink text-lg text-danger" />
              </view>
              <text class="text-sm text-danger">解除绑定</text>
            </view>
            <text class="i-carbon-chevron-right text-text-muted" />
          </view>

          <view v-if="coupleStore.isBound" class="mx-4 h-px bg-romantic-peach/50" />

          <view
            class="flex cursor-pointer items-center justify-between px-4 py-4 transition-colors active:bg-romantic-blush/50"
            @click="handleLogout"
          >
            <view class="flex items-center gap-3">
              <view class="h-9 w-9 center rounded-xl bg-gray-100">
                <text class="i-carbon-logout text-lg text-text-muted" />
              </view>
              <text class="text-sm text-text-muted">退出登录</text>
            </view>
            <text class="i-carbon-chevron-right text-text-muted" />
          </view>
        </view>
      </view>

      <!-- 底部版本信息 -->
      <view class="mt-8 pb-8 text-center">
        <text class="text-xs text-text-muted/50">Romantic v1.0.0</text>
      </view>
    </view>

    <!-- 昵称编辑弹框 -->
    <wd-popup v-model="nicknameDialogVisible" position="center" custom-style="border-radius: 16px; width: 80%;">
      <view class="p-5">
        <text class="mb-4 block text-center text-base text-text font-bold">修改昵称</text>
        <wd-input
          v-model="nicknameInput"
          placeholder="请输入昵称"
          :maxlength="20"
          clearable
          custom-class="!rounded-xl"
        />
        <view class="mt-4 flex gap-3">
          <wd-button plain block custom-class="!flex-1 !rounded-xl" @click="nicknameDialogVisible = false">
            取消
          </wd-button>
          <wd-button block type="primary" custom-class="!flex-1 !rounded-xl !bg-primary" @click="handleNicknameConfirm">
            确定
          </wd-button>
        </view>
      </view>
    </wd-popup>
  </view>
</template>

<style scoped>
.avatar-ring-me-white {
  position: relative;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 56px;
  height: 56px;
  border-radius: 50%;
  background: linear-gradient(135deg, #e11d48, #fb7185);
}
.avatar-ring-me-white image,
.avatar-ring-me-white view {
  border-radius: 50%;
}
</style>

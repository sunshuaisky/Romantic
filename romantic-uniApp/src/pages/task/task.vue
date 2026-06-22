<script lang="ts" setup>
import type { IQueryTaskParams, ITask, TaskStatus } from '@/api/types/romantic'
import { acceptTask, cancelTask, completeTask, confirmTask, getTaskList, rejectTask, startTask } from '@/api/task'
import { useRomanticAuth } from '@/hooks/useRomanticAuth'
import { useCoupleStore } from '@/store/couple'
import { useTokenStore } from '@/store/token'
import { useUserStore } from '@/store/user'

definePage({
  style: {
    navigationBarTitleText: '任务中心',
  },
})

const coupleStore = useCoupleStore()
const tokenStore = useTokenStore()
const userStore = useUserStore()
const { loginLoading, wxLogin } = useRomanticAuth()

const activeTab = ref<'all' | 'mine' | 'created'>('all')
const taskList = ref<ITask[]>([])
const loading = ref(false)
const page = ref(1)
const finished = ref(false)

const statusLabels: Record<TaskStatus, string> = {
  pending: '待接受',
  accepted: '已接受',
  in_progress: '进行中',
  completed: '待确认',
  confirmed: '已完成',
  rejected: '已拒绝',
  cancelled: '已取消',
}

const statusColors: Record<TaskStatus, string> = {
  pending: 'bg-warning/10 text-warning',
  accepted: 'bg-violet-400/10 text-violet-400',
  in_progress: 'bg-purple-500/10 text-purple-500',
  completed: 'bg-accent/10 text-accent',
  confirmed: 'bg-success/10 text-success',
  rejected: 'bg-danger/10 text-danger',
  cancelled: 'bg-gray-200 text-gray-400',
}

async function fetchTasks(isRefresh = false) {
  if (!coupleStore.isBound)
    return
  if (isRefresh) {
    page.value = 1
    finished.value = false
  }
  loading.value = true
  try {
    const query: IQueryTaskParams = { page: page.value, pageSize: 10 }
    if (activeTab.value === 'mine')
      query.role = 'assignee'
    else if (activeTab.value === 'created')
      query.role = 'creator'

    const res = await getTaskList(query)
    if (isRefresh) {
      taskList.value = res.list
    }
    else {
      taskList.value.push(...res.list)
    }
    if (taskList.value.length >= res.total) {
      finished.value = true
    }
  }
  catch (e) {
    console.error(e)
  }
  finally {
    loading.value = false
  }
}

// 微信登录
async function handleWxLogin() {
  const res = await wxLogin()
  if (res)
    await fetchTasks(true)
}

function switchTab(tab: typeof activeTab.value) {
  activeTab.value = tab
  fetchTasks(true)
}

// 任务操作
async function handleAction(task: ITask, action: string) {
  try {
    const actionMap: Record<string, (id: string) => Promise<ITask>> = {
      accept: acceptTask,
      start: startTask,
      complete: completeTask,
      confirm: confirmTask,
      reject: rejectTask,
      cancel: cancelTask,
    }
    const fn = actionMap[action]
    if (fn) {
      await fn(task.id)
      uni.showToast({ title: '操作成功', icon: 'success' })
      fetchTasks(true)
    }
  }
  catch (e) {
    console.error(e)
  }
}

function goCreate() {
  uni.navigateTo({ url: '/pages/task/create' })
}

function goDetail(id: string) {
  uni.navigateTo({ url: `/pages/task/detail?id=${id}` })
}

function goToBind() {
  uni.navigateTo({ url: '/pages/couple/bind' })
}

onShow(() => {
  tokenStore.updateNowTime()
  fetchTasks(true)
})
</script>

<template>
  <view class="min-h-screen from-romantic-blush via-white to-romantic-peach/30 bg-gradient-to-b pb-safe">
    <!-- 未登录提示 -->
    <view v-if="!tokenStore.hasLogin" class="min-h-[70vh] flex flex-col items-center justify-center px-8">
      <view class="relative mb-8 h-32 w-32">
        <view class="absolute inset-0 animate-pulse rounded-full from-romantic-rose/20 to-romantic-pink/20 bg-gradient-to-br" />
        <view class="absolute inset-2 rounded-full from-romantic-rose/30 to-romantic-pink/30 bg-gradient-to-br" />
        <view class="absolute inset-0 center">
          <text class="i-carbon-favorite-filled text-6xl text-primary" />
        </view>
      </view>
      <text class="mb-2 text-xl text-text font-bold">请先登录</text>
      <text class="mb-8 text-center text-sm text-text-muted">登录后可一起完成任务赚积分</text>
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

    <!-- 未绑定提示 -->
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
      <text class="mb-8 text-center text-sm text-text-muted">绑定后可一起完成任务赚积分</text>
      <wd-button type="primary" size="large" round custom-class="!bg-primary !shadow-lg" @click="goToBind">
        去绑定
      </wd-button>
    </view>

    <view v-else>
      <!-- Tab 切换 -->
      <view class="sticky top-0 z-10 bg-white/95 px-4 pb-2.5 pt-3 shadow-sm backdrop-blur-sm">
        <view class="flex gap-2 rounded-xl bg-romantic-peach/40 p-1">
          <view
            v-for="tab in [{ key: 'all', label: '全部', icon: 'i-carbon-list' }, { key: 'mine', label: '我执行的', icon: 'i-carbon-task' }, { key: 'created', label: '我创建的', icon: 'i-carbon-star' }]"
            :key="tab.key"
            class="flex flex-1 cursor-pointer items-center justify-center gap-1.5 rounded-lg py-2 text-sm transition-all"
            :class="activeTab === tab.key
              ? 'bg-white text-primary font-bold shadow-sm'
              : 'text-text-muted active:bg-white/50'"
            @click="switchTab(tab.key as typeof activeTab)"
          >
            <text :class="tab.icon" class="text-xs" />
            <text>{{ tab.label }}</text>
          </view>
        </view>
      </view>

      <!-- 任务列表 -->
      <view class="px-4 pt-4">
        <view
          v-for="task in taskList"
          :key="task.id"
          class="mb-3 cursor-pointer overflow-hidden glass-card soft-shadow transition-transform active:scale-99"
          @click="goDetail(task.id)"
        >
          <!-- 左侧色条 -->
          <view class="flex">
            <view class="w-1 shrink-0" :class="task.status === 'confirmed' ? 'bg-success' : task.status === 'in_progress' ? 'bg-purple-500' : 'bg-primary'" />
            <view class="flex-1 p-4">
              <view class="mb-2 flex items-start justify-between gap-2">
                <text class="line-clamp-1 flex-1 text-base text-text font-bold">{{ task.title }}</text>
                <view class="shrink-0 rounded-full px-2.5 py-1 text-xs font-medium" :class="statusColors[task.status]">
                  {{ statusLabels[task.status] }}
                </view>
              </view>

              <view v-if="task.description" class="mb-3">
                <text class="line-clamp-2 text-sm text-text-muted">{{ task.description }}</text>
              </view>

              <view class="flex items-center justify-between">
                <view class="flex items-center gap-3">
                  <view class="flex items-center gap-1 rounded-full bg-accent/10 px-2 py-0.5">
                    <text class="i-carbon-star-filled text-xs text-accent" />
                    <text class="text-xs text-accent font-medium">+{{ task.points }}</text>
                  </view>
                  <text v-if="task.deadline" class="flex items-center gap-1 text-xs text-text-muted">
                    <text class="i-carbon-time" />
                    {{ new Date(task.deadline).toLocaleDateString() }}
                  </text>
                </view>

                <!-- 操作按钮 -->
                <view class="flex gap-2" @click.stop>
                  <!-- 执行者操作: 接受/开始/完成 -->
                  <wd-button v-if="task.status === 'pending' && task.assigneeId === String(userStore.userInfo.userId)" size="small" custom-class="!bg-primary !text-white !rounded-full !px-4" @click="handleAction(task, 'accept')">
                    接受
                  </wd-button>
                  <wd-button v-if="task.status === 'accepted' && task.assigneeId === String(userStore.userInfo.userId)" size="small" custom-class="!bg-violet-400 !text-white !rounded-full !px-4" @click="handleAction(task, 'start')">
                    开始
                  </wd-button>
                  <wd-button v-if="task.status === 'in_progress' && task.assigneeId === String(userStore.userInfo.userId)" size="small" custom-class="!bg-accent !text-white !rounded-full !px-4" @click="handleAction(task, 'complete')">
                    完成
                  </wd-button>
                  <!-- 创建者操作: 确认/拒绝 -->
                  <wd-button v-if="task.status === 'completed' && task.creatorId === String(userStore.userInfo.userId)" size="small" custom-class="!bg-primary !text-white !rounded-full !px-3" @click="handleAction(task, 'confirm')">
                    确认
                  </wd-button>
                  <wd-button v-if="task.status === 'completed' && task.creatorId === String(userStore.userInfo.userId)" size="small" custom-class="!bg-danger !text-white !rounded-full !px-3" @click="handleAction(task, 'reject')">
                    拒绝
                  </wd-button>
                </view>
              </view>
            </view>
          </view>
        </view>

        <view v-if="!loading && taskList.length === 0" class="flex flex-col items-center py-20">
          <view class="mb-4 h-20 w-20 center rounded-full bg-romantic-peach/50">
            <text class="i-carbon-task text-4xl text-text-muted" />
          </view>
          <text class="text-sm text-text-muted">暂无任务，快去创建一个吧</text>
        </view>
      </view>

      <!-- 创建按钮 -->
      <view class="btn-float" @click="goCreate">
        <text class="i-carbon-add text-2xl text-white" />
      </view>
    </view>
  </view>
</template>

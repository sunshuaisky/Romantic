<script lang="ts" setup>
import type { ITask, TaskStatus } from '@/api/types/romantic'
import { acceptTask, cancelTask, completeTask, confirmTask, getTaskDetail, rejectTask, startTask } from '@/api/task'
import { useUserStore } from '@/store/user'

definePage({
  style: {
    navigationBarTitleText: '任务详情',
  },
})

const userStore = useUserStore()
const task = ref<ITask | null>(null)
const loading = ref(false)

const isAssignee = computed(() => task.value?.assigneeId === String(userStore.userInfo.userId))
const isCreator = computed(() => task.value?.creatorId === String(userStore.userInfo.userId))

const roleLabel = computed(() => {
  if (isCreator.value)
    return '我创建的'
  if (isAssignee.value)
    return '我执行的'
  return ''
})

const statusLabels: Record<TaskStatus, string> = {
  pending: '待接受',
  accepted: '已接受',
  in_progress: '进行中',
  completed: '待确认',
  confirmed: '已完成',
  rejected: '已拒绝',
  cancelled: '已取消',
}

const statusTheme: Record<TaskStatus, { color: string, bg: string, border: string }> = {
  pending: { color: 'text-amber-600', bg: 'bg-amber-50', border: 'border-amber-200' },
  accepted: { color: 'text-violet-500', bg: 'bg-violet-50', border: 'border-violet-200' },
  in_progress: { color: 'text-purple-600', bg: 'bg-purple-50', border: 'border-purple-200' },
  completed: { color: 'text-orange-600', bg: 'bg-orange-50', border: 'border-orange-200' },
  confirmed: { color: 'text-pink-500', bg: 'bg-pink-50', border: 'border-pink-200' },
  rejected: { color: 'text-red-600', bg: 'bg-red-50', border: 'border-red-200' },
  cancelled: { color: 'text-gray-500', bg: 'bg-gray-50', border: 'border-gray-200' },
}

const statusIcons: Record<TaskStatus, string> = {
  pending: 'i-carbon-time',
  accepted: 'i-carbon-checkmark',
  in_progress: 'i-carbon-arrow-up',
  completed: 'i-carbon-star',
  confirmed: 'i-carbon-trophy',
  rejected: 'i-carbon-close',
  cancelled: 'i-carbon-close',
}

const categoryLabels: Record<string, { label: string, icon: string }> = {
  housework: { label: '家务', icon: 'i-carbon-home' },
  romance: { label: '浪漫', icon: 'i-carbon-favorite-filled' },
  health: { label: '健康', icon: 'i-carbon-trophy' },
  learning: { label: '学习', icon: 'i-carbon-chart-line' },
  custom: { label: '自定义', icon: 'i-carbon-star' },
}

// 任务进度步骤
const progressSteps = computed(() => {
  if (!task.value)
    return []
  const steps = [
    { key: 'pending', label: '已发布', done: true },
    { key: 'accepted', label: '已接受', done: ['accepted', 'in_progress', 'completed', 'confirmed'].includes(task.value.status) },
    { key: 'in_progress', label: '执行中', done: ['in_progress', 'completed', 'confirmed'].includes(task.value.status) },
    { key: 'completed', label: '已完成', done: ['completed', 'confirmed'].includes(task.value.status) },
    { key: 'confirmed', label: '已确认', done: task.value.status === 'confirmed' },
  ]
  return steps
})

const showProgress = computed(() => {
  if (!task.value)
    return false
  return !['rejected', 'cancelled'].includes(task.value.status)
})

async function fetchDetail(id: string) {
  loading.value = true
  try {
    task.value = await getTaskDetail(id)
  }
  catch (e) {
    console.error(e)
  }
  finally {
    loading.value = false
  }
}

const rejectReason = ref('')
const showRejectDialog = ref(false)

async function handleAction(action: string) {
  if (!task.value)
    return
  // 拒绝操作需要填写原因
  if (action === 'reject') {
    rejectReason.value = ''
    showRejectDialog.value = true
    return
  }
  try {
    const actionMap: Record<string, (id: string) => Promise<ITask>> = {
      accept: acceptTask,
      start: startTask,
      complete: completeTask,
      confirm: confirmTask,
      cancel: cancelTask,
    }
    const fn = actionMap[action]
    if (fn) {
      await fn(task.value.id)
      uni.showToast({ title: '操作成功', icon: 'success' })
      fetchDetail(task.value.id)
    }
  }
  catch (e) {
    console.error(e)
  }
}

async function handleRejectConfirm() {
  if (!task.value)
    return
  const reason = rejectReason.value.trim()
  if (!reason) {
    uni.showToast({ title: '请填写拒绝原因', icon: 'none' })
    return
  }
  try {
    await rejectTask(task.value.id, reason)
    showRejectDialog.value = false
    uni.showToast({ title: '操作成功', icon: 'success' })
    fetchDetail(task.value.id)
  }
  catch (e) {
    console.error(e)
  }
}

onLoad((options) => {
  if (options?.id) {
    fetchDetail(options.id as string)
  }
})
</script>

<template>
  <view class="min-h-screen bg-romantic-blush/50 pb-safe">
    <view v-if="task" class="px-4 pb-6 pt-4">
      <!-- 状态 + 标题卡片 -->
      <view class="mb-3 border border-gray-100 rounded-2xl bg-white p-5 shadow-sm">
        <view class="mb-4 flex items-center justify-between">
          <!-- 状态标签 -->
          <view
            class="flex items-center gap-1.5 border rounded-lg px-3 py-1.5"
            :class="[statusTheme[task.status].bg, statusTheme[task.status].border]"
          >
            <text :class="[statusIcons[task.status], statusTheme[task.status].color]" class="text-sm" />
            <text :class="statusTheme[task.status].color" class="text-xs font-bold">{{ statusLabels[task.status] }}</text>
          </view>
          <!-- 角色 -->
          <view v-if="roleLabel" class="rounded-lg bg-romantic-peach/60 px-2.5 py-1">
            <text class="text-2xs text-primary font-medium">{{ roleLabel }}</text>
          </view>
        </view>
        <!-- 标题 -->
        <text class="text-xl text-gray-900 font-bold leading-snug">{{ task.title }}</text>
        <text v-if="task.description" class="mt-2.5 block text-sm text-gray-500 leading-relaxed">{{ task.description }}</text>
      </view>

      <!-- 积分 + 分类 -->
      <view class="mb-3 flex gap-3">
        <view class="flex-1 border border-gray-100 rounded-2xl bg-white p-4 shadow-sm">
          <text class="text-2xs text-gray-400 font-medium">奖励积分</text>
          <view class="mt-2 flex items-baseline gap-1">
            <text class="i-carbon-star-filled self-center text-base text-accent" />
            <text class="text-3xl text-gray-900 font-bold">{{ task.points }}</text>
          </view>
        </view>
        <view class="flex-1 border border-gray-100 rounded-2xl bg-white p-4 shadow-sm">
          <text class="text-2xs text-gray-400 font-medium">任务分类</text>
          <view class="mt-2 flex items-center gap-2">
            <view class="h-7 w-7 flex items-center justify-center rounded-lg bg-primary/10">
              <text :class="categoryLabels[task.category]?.icon" class="text-sm text-primary" />
            </view>
            <text class="text-base text-gray-900 font-bold">{{ categoryLabels[task.category]?.label || task.category }}</text>
          </view>
        </view>
      </view>

      <!-- 进度条 -->
      <view v-if="showProgress" class="mb-3 border border-gray-100 rounded-2xl bg-white p-5 shadow-sm">
        <text class="text-2xs text-gray-400 font-medium">任务进度</text>
        <view class="mt-3 flex items-center">
          <view v-for="(step, idx) in progressSteps" :key="step.key" class="flex items-center" :class="idx < progressSteps.length - 1 ? 'flex-1' : ''">
            <!-- 圆点 -->
            <view
              class="h-6 w-6 flex shrink-0 items-center justify-center rounded-full text-2xs font-bold"
              :class="step.done ? 'bg-primary text-white' : 'bg-gray-100 text-gray-400'"
            >
              <text v-if="step.done" class="i-carbon-checkmark text-xs" />
              <text v-else>{{ idx + 1 }}</text>
            </view>
            <!-- 连接线 -->
            <view v-if="idx < progressSteps.length - 1" class="mx-1 h-0.5 flex-1 rounded-full" :class="step.done ? 'bg-primary' : 'bg-gray-100'" />
          </view>
        </view>
        <view class="mt-2 flex">
          <view v-for="(step, idx) in progressSteps" :key="step.key" :class="idx < progressSteps.length - 1 ? 'flex-1' : ''">
            <text class="text-3xs" :class="step.done ? 'text-primary font-medium' : 'text-gray-300'">{{ step.label }}</text>
          </view>
        </view>
      </view>

      <!-- 时间信息 -->
      <view class="mb-3 border border-gray-100 rounded-2xl bg-white px-5 shadow-sm divide-y divide-gray-50">
        <view class="flex items-center justify-between py-3.5">
          <view class="flex items-center gap-2">
            <text class="i-carbon-time text-sm text-gray-400" />
            <text class="text-sm text-gray-500">创建时间</text>
          </view>
          <text class="text-sm text-gray-700">{{ new Date(task.createdAt).toLocaleDateString() }}</text>
        </view>
        <view v-if="task.deadline" class="flex items-center justify-between py-3.5">
          <view class="flex items-center gap-2">
            <text class="i-carbon-calendar text-sm text-warning" />
            <text class="text-sm text-gray-500">截止时间</text>
          </view>
          <text class="text-sm text-gray-700">{{ new Date(task.deadline).toLocaleDateString() }}</text>
        </view>
        <view v-if="task.completedAt" class="flex items-center justify-between py-3.5">
          <view class="flex items-center gap-2">
            <text class="i-carbon-checkmark text-sm text-accent" />
            <text class="text-sm text-gray-500">完成时间</text>
          </view>
          <text class="text-sm text-accent font-medium">{{ new Date(task.completedAt).toLocaleDateString() }}</text>
        </view>
      </view>

      <!-- 拒绝原因 -->
      <view v-if="task.status === 'rejected' && task.rejectReason" class="mb-3 border border-red-100 rounded-2xl bg-white p-5 shadow-sm">
        <view class="mb-2.5 flex items-center gap-2">
          <view class="h-7 w-7 flex items-center justify-center rounded-lg bg-red-50">
            <text class="i-carbon-warning text-sm text-red-500" />
          </view>
          <text class="text-sm text-red-500 font-bold">拒绝原因</text>
        </view>
        <view class="border border-red-100 rounded-xl bg-red-50/50 p-3">
          <text class="text-sm text-gray-600 leading-relaxed">{{ task.rejectReason }}</text>
        </view>
      </view>

      <!-- 操作按钮 -->
      <view class="mt-5 flex flex-col gap-3">
        <!-- 执行者操作 -->
        <wd-button
          v-if="task.status === 'rejected' && isAssignee"
          type="primary"
          size="large"
          block
          custom-class="!bg-primary !shadow-lg !mt-2 !rounded-lg"
          @click="handleAction('accept')"
        >
          <text class="i-carbon-reset mr-2 text-sm" />
          重新接受
        </wd-button>
        <wd-button
          v-if="task.status === 'pending' && isAssignee"
          type="primary"
          size="large"
          block
          custom-class="!bg-primary !shadow-lg !mt-2 !rounded-lg"
          @click="handleAction('accept')"
        >
          <text class="i-carbon-favorite-filled mr-2 text-sm" />
          接受任务
        </wd-button>
        <wd-button
          v-if="task.status === 'accepted' && isAssignee"
          type="primary"
          size="large"
          block
          custom-class="!bg-primary !shadow-lg !mt-2 !rounded-lg"
          @click="handleAction('start')"
        >
          <text class="i-carbon-arrow-up mr-2 text-sm" />
          开始执行
        </wd-button>
        <wd-button
          v-if="task.status === 'in_progress' && isAssignee"
          type="primary"
          size="large"
          block
          custom-class="!bg-primary !shadow-lg !mt-2 !rounded-lg"
          @click="handleAction('complete')"
        >
          <text class="i-carbon-star mr-2 text-sm" />
          标记完成
        </wd-button>
        <!-- 创建者操作 -->
        <wd-button
          v-if="task.status === 'completed' && isCreator"
          type="primary"
          size="large"
          block
          custom-class="!bg-primary !shadow-lg !mt-2 !rounded-lg"
          @click="handleAction('confirm')"
        >
          <text class="i-carbon-trophy mr-2 text-sm" />
          确认完成
        </wd-button>
        <wd-button
          v-if="task.status === 'completed' && isCreator"
          size="large"
          block
          custom-class="!bg-primary !shadow-lg !mt-2 !rounded-lg"
          @click="handleAction('reject')"
        >
          <text class="i-carbon-close mr-2 text-sm" />
          拒绝
        </wd-button>
        <wd-button
          v-if="['pending', 'accepted', 'in_progress'].includes(task.status) && isCreator"
          size="large"
          block
          custom-class="!bg-primary !shadow-lg !mt-2 !rounded-lg"
          @click="handleAction('cancel')"
        >
          <text class="i-carbon-close mr-2 text-sm" />
          取消任务
        </wd-button>
      </view>

      <!-- 拒绝原因弹窗 -->
      <wd-popup v-model="showRejectDialog" position="bottom" custom-style="border-radius: 16px 16px 0 0; padding: 20px;">
        <view class="mb-4">
          <text class="text-lg text-gray-900 font-bold">拒绝任务</text>
        </view>
        <textarea
          v-model="rejectReason"
          class="min-h-[100px] w-full border border-gray-200 rounded-xl p-3 text-sm text-gray-700"
          placeholder="请填写拒绝原因..."
          :maxlength="200"
        />
        <view class="mt-4 flex gap-3">
          <wd-button size="large" block custom-class="!rounded-lg" @click="showRejectDialog = false">
            取消
          </wd-button>
          <wd-button type="error" size="large" block custom-class="!rounded-lg" @click="handleRejectConfirm">
            确认拒绝
          </wd-button>
        </view>
      </wd-popup>
    </view>
  </view>
</template>

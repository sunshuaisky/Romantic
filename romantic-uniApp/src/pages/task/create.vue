<script lang="ts" setup>
import type { TaskCategory } from '@/api/types/romantic'
import { createTask } from '@/api/task'
import { useCoupleStore } from '@/store/couple'

definePage({
  style: {
    navigationBarTitleText: '创建任务',
  },
})

const coupleStore = useCoupleStore()

const form = ref({
  title: '',
  description: '',
  category: 'custom' as TaskCategory,
  points: 10,
  deadline: '',
})

const loading = ref(false)

const categories = [
  { value: 'housework', label: '家务', icon: 'i-carbon-home' },
  { value: 'romance', label: '浪漫', icon: 'i-carbon-favorite-filled' },
  { value: 'health', label: '健康', icon: 'i-carbon-trophy' },
  { value: 'learning', label: '学习', icon: 'i-carbon-chart-line' },
  { value: 'custom', label: '自定义', icon: 'i-carbon-star' },
]

async function handleSubmit() {
  if (!form.value.title.trim()) {
    uni.showToast({ title: '请输入任务标题', icon: 'none' })
    return
  }
  loading.value = true
  try {
    await createTask({
      title: form.value.title,
      description: form.value.description || undefined,
      category: form.value.category,
      points: form.value.points,
      assigneeId: coupleStore.partnerId,
      deadline: form.value.deadline || undefined,
    })
    uni.showToast({ title: '创建成功', icon: 'success' })
    setTimeout(() => {
      uni.navigateBack()
    }, 1500)
  }
  catch (e) {
    console.error(e)
  }
  finally {
    loading.value = false
  }
}
</script>

<template>
  <view class="min-h-screen from-romantic-blush via-white to-romantic-peach/30 bg-gradient-to-b px-4 py-5 pb-safe">
    <!-- 顶部装饰 -->
    <view class="mb-5 flex items-center gap-3 px-1">
      <view class="h-11 w-11 flex items-center justify-center rounded-full bg-primary/10">
        <text class="i-carbon-task text-xl text-primary" />
      </view>
      <view>
        <text class="text-lg text-text font-bold">给 TA 派个任务</text>
        <text class="mt-0.5 block text-xs text-text-muted">完成后可获得积分奖励</text>
      </view>
    </view>

    <!-- 表单卡片 -->
    <view class="mb-4 glass-card p-5 soft-shadow">
      <wd-input
        v-model="form.title"
        label="任务标题"
        placeholder="请输入任务标题"
        :maxlength="100"
        clearable
      />

      <wd-textarea
        v-model="form.description"
        label="任务描述"
        placeholder="请输入任务描述（选填）"
        :maxlength="500"
      />
    </view>

    <!-- 分类选择 -->
    <view class="mb-4 glass-card p-5 soft-shadow">
      <text class="mb-3 block text-sm text-text font-medium">任务分类</text>
      <view class="flex flex-wrap gap-2.5">
        <view
          v-for="cat in categories"
          :key="cat.value"
          class="flex cursor-pointer items-center gap-1.5 rounded-full px-4 py-2 text-sm transition-all"
          :class="form.category === cat.value
            ? 'bg-primary text-white shadow-sm'
            : 'bg-romantic-peach/40 text-text-muted active:bg-romantic-peach/70'"
          @click="form.category = cat.value as TaskCategory"
        >
          <text :class="cat.icon" class="text-sm" />
          <text>{{ cat.label }}</text>
        </view>
      </view>
    </view>

    <!-- 积分设置 -->
    <view class="mb-4 glass-card p-5 soft-shadow">
      <view class="mb-3 flex items-center justify-between">
        <text class="text-sm text-text font-medium">奖励积分</text>
        <view class="flex items-center gap-1 rounded-full bg-accent/10 px-3 py-1">
          <text class="i-carbon-star-filled text-xs text-accent" />
          <text class="text-sm text-accent font-bold">{{ form.points }}</text>
        </view>
      </view>
      <wd-slider v-model="form.points" :min="1" :max="100" :step="1" />
      <view class="mt-2 flex justify-between text-2xs text-text-muted">
        <text>简单小事</text>
        <text>超级挑战</text>
      </view>
    </view>

    <!-- 提交按钮 -->
    <wd-button
      type="primary"
      size="large"
      block
      :loading="loading"
      custom-class="!bg-primary !shadow-lg !mt-2 !rounded-lg"
      @click="handleSubmit"
    >
      <text class="i-carbon-favorite-filled mr-2 text-sm" />
      创建任务
    </wd-button>
  </view>
</template>

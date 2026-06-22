<script lang="ts" setup>
import { createGift } from '@/api/gift'

definePage({
  style: {
    navigationBarTitleText: '添加礼物',
  },
})

const form = ref({
  name: '',
  description: '',
})

const loading = ref(false)

async function handleSubmit() {
  if (!form.value.name.trim()) {
    uni.showToast({ title: '请输入礼物名称', icon: 'none' })
    return
  }
  loading.value = true
  try {
    await createGift({
      name: form.value.name,
      description: form.value.description || undefined,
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
        <text class="i-carbon-gift text-xl text-primary" />
      </view>
      <view>
        <text class="text-lg text-text font-bold">给 TA 添加礼物</text>
        <text class="mt-0.5 block text-xs text-text-muted">发布后由 TA 设定积分价格</text>
      </view>
    </view>

    <!-- 表单卡片 -->
    <view class="mb-4 glass-card p-5 soft-shadow">
      <wd-input
        v-model="form.name"
        label="礼物名称"
        placeholder="请输入礼物名称"
        :maxlength="100"
        clearable
      />

      <wd-textarea
        v-model="form.description"
        label="详细描述"
        placeholder="描述礼物的详细信息（选填）"
        :maxlength="500"
      />
    </view>

    <!-- 提示卡片 -->
    <view class="mb-4 glass-card px-5 py-4 soft-shadow">
      <view class="flex items-start gap-2.5">
        <text class="i-carbon-information mt-0.5 shrink-0 text-base text-primary" />
        <text class="text-sm text-text-muted leading-relaxed">礼物发布后，由你的另一半设定兑换所需积分</text>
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
      <text class="i-carbon-gift mr-2 text-sm" />
      发布礼物
    </wd-button>
  </view>
</template>

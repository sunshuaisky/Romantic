<script lang="ts" setup>
import type { IGiftExchange } from '@/api/types/romantic'
import { getMyExchanges } from '@/api/gift'

definePage({
  style: {
    navigationBarTitleText: '兑换记录',
  },
})

const myExchanges = ref<IGiftExchange[]>([])
const loading = ref(false)

async function fetchExchanges() {
  loading.value = true
  try {
    const res = await getMyExchanges({ page: 1, pageSize: 50 })
    myExchanges.value = res.list.filter(e => e.status === 'completed')
  }
  catch (e) {
    console.error(e)
  }
  finally {
    loading.value = false
  }
}

onLoad(() => {
  fetchExchanges()
})
</script>

<template>
  <view class="min-h-screen from-romantic-blush via-white to-romantic-peach/30 bg-gradient-to-b pb-safe">
    <!-- 我兑换的 -->
    <view class="px-4 pt-4">
      <view v-if="myExchanges.length === 0 && !loading" class="flex flex-col items-center py-16">
        <view class="mb-4 h-16 w-16 center rounded-full bg-romantic-peach/50">
          <text class="i-carbon-gift text-3xl text-text-muted" />
        </view>
        <text class="text-sm text-text-muted">暂无兑换记录</text>
      </view>

      <view
        v-for="exchange in myExchanges"
        :key="exchange.id"
        class="mb-3 overflow-hidden glass-card p-4 soft-shadow"
      >
        <view class="mb-2 flex items-center justify-between">
          <text class="text-text font-bold">{{ exchange.giftName }}</text>
          <text class="text-sm text-pink-500">已完成</text>
        </view>
        <view class="mb-2 flex items-center justify-between">
          <view class="flex items-center gap-1">
            <text class="i-carbon-star-filled text-xs text-accent" />
            <text class="text-sm text-accent">{{ exchange.pointsCost }} 积分</text>
          </view>
          <text class="text-xs text-text-muted">{{ new Date(exchange.createdAt).toLocaleDateString() }}</text>
        </view>

        <view class="mt-3 rounded-xl bg-pink-50 px-3 py-2">
          <text class="text-xs text-pink-600">已完成，感谢使用！</text>
        </view>
      </view>
    </view>
  </view>
</template>

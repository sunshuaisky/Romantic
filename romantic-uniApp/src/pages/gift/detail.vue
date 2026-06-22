<script lang="ts" setup>
import type { IGift, IGiftExchange } from '@/api/types/romantic'
import { cancelExchange, confirmExchange, exchangeGift, getGiftDetail, getGiftExchanges, getMyExchanges, setGiftPrice } from '@/api/gift'
import { usePointsStore } from '@/store/points'
import { useUserStore } from '@/store/user'

definePage({
  style: {
    navigationBarTitleText: '礼物详情',
  },
})

const pointsStore = usePointsStore()
const userStore = useUserStore()

const gift = ref<IGift | null>(null)
const pendingExchanges = ref<IGiftExchange[]>([])
const loading = ref(false)
const giftId = ref('')

// 是否是创建者
const isCreator = computed(() =>
  gift.value ? String(gift.value.creatorId) === String(userStore.userInfo?.userId) : false,
)

// 定价弹窗
const showPriceModal = ref(false)
const priceInput = ref(50)
const priceLoading = ref(false)

// 兑换弹窗
const showExchangeModal = ref(false)
const exchangeQuantity = ref(1)
const maxExchangeQuantity = computed(() => {
  if (!gift.value)
    return 0
  const g = gift.value
  const maxByPoints = g.pointsCost > 0 ? Math.floor(pointsStore.balance.balance / g.pointsCost) : 0
  return Math.min(maxByPoints, g.remainingQuantity)
})
const exchangeTotalCost = computed(() => {
  if (!gift.value)
    return 0
  return gift.value.pointsCost * exchangeQuantity.value
})

async function fetchDetail() {
  if (!giftId.value)
    return
  loading.value = true
  try {
    gift.value = await getGiftDetail(giftId.value)
    // 获取该礼物相关的待确认兑换记录
    const [myEx, giftEx] = await Promise.all([
      getMyExchanges({ page: 1, pageSize: 50 }),
      getGiftExchanges({ page: 1, pageSize: 50 }),
    ])
    const allPending = new Map<string, IGiftExchange>()
    for (const e of myEx.list) {
      if (e.giftId === giftId.value && e.status === 'pending')
        allPending.set(e.id, e)
    }
    for (const e of giftEx.list) {
      if (e.giftId === giftId.value && e.status === 'pending')
        allPending.set(e.id, e)
    }
    pendingExchanges.value = [...allPending.values()]
    await pointsStore.fetchBalance()
  }
  catch (e) {
    console.error(e)
  }
  finally {
    loading.value = false
  }
}

function formatTime(iso: string) {
  const dt = new Date(iso)
  const pad = (n: number) => String(n).padStart(2, '0')
  return `${dt.getFullYear()}-${pad(dt.getMonth() + 1)}-${pad(dt.getDate())} ${pad(dt.getHours())}:${pad(dt.getMinutes())}`
}

// 定价
function openPriceModal() {
  priceInput.value = 50
  showPriceModal.value = true
}

async function handleSetPrice() {
  if (!gift.value || priceInput.value <= 0)
    return
  priceLoading.value = true
  try {
    await setGiftPrice(gift.value.id, { pointsCost: priceInput.value })
    uni.showToast({ title: '定价成功', icon: 'success' })
    showPriceModal.value = false
    fetchDetail()
  }
  catch (e) {
    console.error(e)
  }
  finally {
    priceLoading.value = false
  }
}

// 兑换
function handleExchange() {
  if (!gift.value)
    return
  const g = gift.value
  const maxByPoints = g.pointsCost > 0 ? Math.floor(pointsStore.balance.balance / g.pointsCost) : 0
  const maxQty = Math.min(maxByPoints, g.remainingQuantity)
  if (maxQty <= 0) {
    uni.showToast({ title: '积分不足', icon: 'none' })
    return
  }

  if (g.remainingQuantity > 1) {
    exchangeQuantity.value = 1
    showExchangeModal.value = true
  }
  else {
    uni.showModal({
      title: '确认兑换',
      content: `确定要花费 ${g.pointsCost} 积分兑换「${g.name}」吗？`,
      success: async (res) => {
        if (res.confirm) {
          try {
            await exchangeGift(g.id, 1)
            uni.showToast({ title: '兑换成功，等待对方确认', icon: 'success' })
            fetchDetail()
          }
          catch (e) {
            console.error(e)
          }
        }
      },
    })
  }
}

async function handleExchangeConfirm() {
  if (!gift.value)
    return
  try {
    await exchangeGift(gift.value.id, exchangeQuantity.value)
    uni.showToast({ title: '兑换成功，等待对方确认', icon: 'success' })
    showExchangeModal.value = false
    fetchDetail()
  }
  catch (e) {
    console.error(e)
  }
}

// 确认兑换
function handleConfirmExchange(exchange: IGiftExchange) {
  uni.showModal({
    title: '确认兑换',
    content: `确认「${exchange.giftName}」的兑换请求吗？`,
    success: async (res) => {
      if (res.confirm) {
        try {
          await confirmExchange(exchange.id)
          uni.showToast({ title: '已确认兑换', icon: 'success' })
          fetchDetail()
        }
        catch (e) {
          console.error(e)
        }
      }
    },
  })
}

// 拒绝兑换
const showRejectModal = ref(false)
const rejectingExchange = ref<IGiftExchange | null>(null)
const rejectReason = ref('')

function openRejectModal(exchange: IGiftExchange) {
  rejectingExchange.value = exchange
  rejectReason.value = ''
  showRejectModal.value = true
}

async function handleRejectConfirm() {
  if (!rejectingExchange.value || !rejectReason.value.trim()) {
    uni.showToast({ title: '请输入拒绝原因', icon: 'none' })
    return
  }
  try {
    await cancelExchange(rejectingExchange.value.id, rejectReason.value.trim())
    uni.showToast({ title: '已拒绝兑换', icon: 'success' })
    showRejectModal.value = false
    fetchDetail()
  }
  catch (e) {
    console.error(e)
  }
}

onLoad((options) => {
  giftId.value = options?.id || ''
  fetchDetail()
})
</script>

<template>
  <view class="min-h-screen from-romantic-blush via-white to-romantic-peach/30 bg-gradient-to-b pb-safe">
    <!-- 加载中 -->
    <view v-if="loading" class="min-h-[60vh] flex items-center justify-center">
      <wd-loading />
    </view>

    <!-- 加载失败 -->
    <view v-else-if="!gift" class="min-h-[60vh] flex flex-col items-center justify-center">
      <text class="text-sm text-text-muted">加载失败</text>
    </view>

    <view v-else>
      <!-- 礼物名称卡片 -->
      <view class="mx-4 mt-4 glass-card p-5 soft-shadow">
        <view class="flex items-center gap-4">
          <view class="h-14 w-14 flex items-center justify-center rounded-2xl from-primary/80 to-primary bg-gradient-to-br">
            <text class="i-carbon-gift text-3xl text-white" />
          </view>
          <view class="flex-1">
            <text class="block text-xl text-text font-bold">{{ gift.name }}</text>
            <text v-if="gift.description" class="mt-1 block text-sm text-text-muted">{{ gift.description }}</text>
          </view>
        </view>
      </view>

      <!-- 详情信息卡片 -->
      <view class="mx-4 mt-3 glass-card p-5 soft-shadow">
        <view class="flex items-center justify-between py-2">
          <text class="text-sm text-text-muted">积分价格</text>
          <text class="text-sm font-bold" :class="gift.pointsCost > 0 ? 'text-accent' : 'text-text-muted'">
            {{ gift.pointsCost > 0 ? `${gift.pointsCost} 积分` : '未定价' }}
          </text>
        </view>
        <view class="my-2 h-px bg-gray-100" />
        <view class="flex items-center justify-between py-2">
          <text class="text-sm text-text-muted">总数量</text>
          <text class="text-sm text-text font-bold">{{ gift.quantity }} 个</text>
        </view>
        <view class="my-2 h-px bg-gray-100" />
        <view class="flex items-center justify-between py-2">
          <text class="text-sm text-text-muted">剩余数量</text>
          <text class="text-sm font-bold" :class="gift.remainingQuantity > 0 ? 'text-primary' : 'text-red-500'">
            {{ gift.remainingQuantity }} 个
          </text>
        </view>
        <view class="my-2 h-px bg-gray-100" />
        <view class="flex items-center justify-between py-2">
          <text class="text-sm text-text-muted">创建时间</text>
          <text class="text-sm text-text-muted">{{ formatTime(gift.createdAt) }}</text>
        </view>
        <template v-if="gift.pricedAt">
          <view class="my-2 h-px bg-gray-100" />
          <view class="flex items-center justify-between py-2">
            <text class="text-sm text-text-muted">定价时间</text>
            <text class="text-sm text-text-muted">{{ formatTime(gift.pricedAt) }}</text>
          </view>
        </template>
      </view>

      <!-- 待确认兑换记录 -->
      <view v-if="pendingExchanges.length > 0" class="mx-4 mt-3 space-y-3">
        <view
          v-for="exchange in pendingExchanges"
          :key="exchange.id"
          class="glass-card p-4 soft-shadow"
        >
          <view class="flex items-center gap-3">
            <view class="h-10 w-10 flex items-center justify-center rounded-xl bg-[#FEF3C7]">
              <text class="i-carbon-pending text-xl text-[#F59E0B]" />
            </view>
            <view class="flex-1">
              <text class="block text-text font-bold">{{ exchange.giftName }}</text>
              <view class="mt-1 flex items-center gap-1">
                <text class="i-carbon-star-filled text-xs text-accent" />
                <text class="text-xs text-accent font-bold">{{ exchange.pointsCost }} 积分</text>
                <text v-if="exchange.quantity > 1" class="text-xs text-text-muted">x{{ exchange.quantity }}</text>
              </view>
            </view>
            <template v-if="String(exchange.userId) !== String(userStore.userInfo?.userId)">
              <view
                class="cursor-pointer rounded-lg bg-red-50 px-2.5 py-1.5 text-xs text-red-500 font-medium active:bg-red-100"
                @click="openRejectModal(exchange)"
              >
                拒绝
              </view>
              <view
                class="ml-1.5 cursor-pointer rounded-lg bg-primary/10 px-2.5 py-1.5 text-xs text-primary font-medium active:bg-primary/20"
                @click="handleConfirmExchange(exchange)"
              >
                确认
              </view>
            </template>
          </view>
          <view class="mt-2 rounded-lg bg-[#FEF3C7]/50 px-3 py-2">
            <text class="text-xs text-[#D97706]">
              {{ String(exchange.userId) === String(userStore.userInfo?.userId) ? '等待对方确认兑换请求' : '对方申请兑换，等待你确认' }}
            </text>
          </view>
        </view>
      </view>

      <!-- 状态提示卡片 -->
      <!-- 等待TA定价 -->
      <view v-if="isCreator && gift.pointsCost === 0" class="mx-4 mt-3 glass-card p-4 soft-shadow">
        <view class="flex items-center gap-3">
          <view class="h-10 w-10 flex items-center justify-center rounded-xl bg-gray-100">
            <text class="i-carbon-time text-xl text-text-muted" />
          </view>
          <view>
            <text class="block text-sm text-text-muted font-bold">等待TA定价</text>
            <text class="mt-1 block text-xs text-text-muted">对方还未为这个礼物定价</text>
          </view>
        </view>
      </view>

      <!-- 已兑完 -->
      <view v-if="isCreator && gift.pointsCost > 0 && gift.remainingQuantity === 0" class="mx-4 mt-3 glass-card p-4 soft-shadow">
        <view class="flex items-center gap-3">
          <view class="h-10 w-10 flex items-center justify-center rounded-xl bg-pink-50">
            <text class="i-carbon-checkmark-filled text-xl text-pink-500" />
          </view>
          <view>
            <text class="block text-sm text-pink-500 font-bold">已兑完</text>
            <text class="mt-1 block text-xs text-text-muted">所有数量已全部兑换</text>
          </view>
        </view>
      </view>

      <!-- 已定价（非创建者） -->
      <view v-if="!isCreator && gift.pointsCost > 0" class="mx-4 mt-3 glass-card p-4 soft-shadow">
        <view class="flex items-center gap-3">
          <view class="h-10 w-10 flex items-center justify-center rounded-xl bg-pink-50">
            <text class="i-carbon-checkmark-filled text-xl text-pink-500" />
          </view>
          <view>
            <text class="block text-sm text-pink-500 font-bold">已定价</text>
            <text class="mt-1 block text-xs text-text-muted">你已为这个礼物定价 {{ gift.pointsCost }} 积分</text>
          </view>
        </view>
      </view>

      <!-- 积分余额提示（可兑换时） -->
      <view v-if="isCreator && gift.pointsCost > 0 && gift.remainingQuantity > 0" class="mx-4 mt-3 glass-card p-4 soft-shadow">
        <view class="flex items-center gap-2">
          <text class="i-carbon-star-filled text-lg text-accent" />
          <text class="text-sm text-text-muted">当前积分: {{ pointsStore.balance.balance }}</text>
        </view>
      </view>

      <!-- 底部操作按钮 -->
      <!-- 定价按钮 -->
      <view v-if="!isCreator && gift.pointsCost === 0" class="fixed bottom-0 left-0 right-0 px-4 pt-3 pb-safe" style="z-index: 100;">
        <wd-button
          type="primary"
          size="large"
          round
          block
          icon="edit"
          custom-class="!bg-primary !shadow-lg !shadow-primary/30"
          @click="openPriceModal"
        >
          为这个礼物定价
        </wd-button>
      </view>

      <!-- 兑换按钮（无待确认兑换时才显示） -->
      <view v-if="isCreator && gift.pointsCost > 0 && gift.remainingQuantity > 0 && pendingExchanges.length === 0" class="fixed bottom-0 left-0 right-0 px-4 pt-3 pb-safe" style="z-index: 100;">
        <wd-button
          type="primary"
          size="large"
          round
          block
          icon="gift"
          custom-class="!bg-primary !shadow-lg !shadow-primary/30"
          @click="handleExchange"
        >
          兑换 ({{ gift.pointsCost }} 积分)
        </wd-button>
      </view>
    </view>

    <!-- 定价弹窗 -->
    <wd-popup v-model="showPriceModal" position="bottom" round custom-style="padding: 24px; padding-bottom: calc(24px + env(safe-area-inset-bottom));" :z-index="2000">
      <view class="flex flex-col items-center">
        <text class="mb-2 text-lg text-text font-bold">设定积分价格</text>
        <text class="mb-6 text-sm text-text-muted">为「{{ gift?.name }}」设定兑换所需积分</text>

        <view class="mb-6 w-full">
          <view class="mb-2 flex items-center justify-between">
            <text class="text-sm text-text-muted">积分</text>
            <text class="text-2xl text-accent font-bold">{{ priceInput }}</text>
          </view>
          <wd-slider v-model="priceInput" :min="10" :max="1000" :step="10" />
        </view>

        <wd-button
          type="primary"
          size="large"
          round
          block
          :loading="priceLoading"
          custom-class="!bg-primary !shadow-lg !shadow-primary/30"
          @click="handleSetPrice"
        >
          确认定价
        </wd-button>
      </view>
    </wd-popup>

    <!-- 兑换数量弹窗 -->
    <wd-popup v-model="showExchangeModal" position="bottom" round custom-style="padding: 24px; padding-bottom: calc(24px + env(safe-area-inset-bottom));" :z-index="2000">
      <view class="flex flex-col items-center">
        <text class="mb-2 text-lg text-text font-bold">确认兑换</text>
        <text class="mb-6 text-sm text-text-muted">兑换「{{ gift?.name }}」</text>

        <!-- 数量选择器 -->
        <view class="mb-2 flex items-center gap-4">
          <view
            class="h-10 w-10 flex cursor-pointer items-center justify-center rounded-xl transition-colors"
            :class="exchangeQuantity > 1 ? 'bg-primary/10 text-primary' : 'bg-gray-100 text-gray-300'"
            @click="exchangeQuantity > 1 && exchangeQuantity--"
          >
            <text class="i-carbon-subtract text-xl" />
          </view>
          <text class="text-2xl text-text font-bold">{{ exchangeQuantity }}</text>
          <view
            class="h-10 w-10 flex cursor-pointer items-center justify-center rounded-xl transition-colors"
            :class="exchangeQuantity < maxExchangeQuantity ? 'bg-primary/10 text-primary' : 'bg-gray-100 text-gray-300'"
            @click="exchangeQuantity < maxExchangeQuantity && exchangeQuantity++"
          >
            <text class="i-carbon-add text-xl" />
          </view>
        </view>
        <text class="mb-4 text-xs text-text-muted">剩余 {{ gift?.remainingQuantity }} 个，最多可兑 {{ maxExchangeQuantity }} 个</text>

        <!-- 积分计算 -->
        <view class="mb-6 w-full rounded-xl bg-accent/10 px-4 py-3 text-center">
          <view class="flex items-center justify-center gap-1">
            <text class="i-carbon-star-filled text-sm text-accent" />
            <text class="text-base text-accent font-bold">{{ gift?.pointsCost }} x {{ exchangeQuantity }} = {{ exchangeTotalCost }} 积分</text>
          </view>
        </view>

        <wd-button
          type="primary"
          size="large"
          round
          block
          custom-class="!bg-primary !shadow-lg !shadow-primary/30"
          @click="handleExchangeConfirm"
        >
          确认兑换
        </wd-button>
      </view>
    </wd-popup>
    <!-- 拒绝兑换弹窗 -->
    <wd-popup v-model="showRejectModal" position="bottom" round custom-style="padding: 24px; padding-bottom: calc(24px + env(safe-area-inset-bottom));" :z-index="2000">
      <view class="flex flex-col">
        <text class="mb-2 text-center text-lg text-text font-bold">拒绝兑换</text>
        <text class="mb-4 text-center text-sm text-text-muted">拒绝「{{ rejectingExchange?.giftName }}」的兑换请求</text>
        <wd-textarea
          v-model="rejectReason"
          placeholder="请输入拒绝原因（必填）"
          :maxlength="200"
          custom-class="mb-4"
        />
        <wd-button
          type="primary"
          size="large"
          round
          block
          custom-class="!bg-red-500 !shadow-lg !shadow-red-500/30"
          @click="handleRejectConfirm"
        >
          确认拒绝
        </wd-button>
      </view>
    </wd-popup>
  </view>
</template>

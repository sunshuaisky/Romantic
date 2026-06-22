<script lang="ts" setup>
import type { IGift, IGiftExchange } from '@/api/types/romantic'
import { cancelExchange, confirmExchange, exchangeGift, getGiftExchanges, getGiftList, getMyExchanges, setGiftPrice } from '@/api/gift'
import { useCoupleStore } from '@/store/couple'
import { usePointsStore } from '@/store/points'
import { useTokenStore } from '@/store/token'
import { useUserStore } from '@/store/user'

definePage({
  style: {
    navigationBarTitleText: '礼物',
  },
})

const coupleStore = useCoupleStore()
const pointsStore = usePointsStore()
const tokenStore = useTokenStore()
const userStore = useUserStore()

const giftList = ref<IGift[]>([])
const pendingExchanges = ref<IGiftExchange[]>([])
const loading = ref(false)

// 定价弹窗
const showPriceModal = ref(false)
const pricingGift = ref<IGift | null>(null)
const priceInput = ref(50)
const priceLoading = ref(false)

// 分类商品
const pendingPriceGifts = computed(() =>
  giftList.value.filter(g =>
    String(g.creatorId) !== String(userStore.userInfo?.userId)
    && (!g.pointsCost || g.pointsCost === 0),
  ),
)

const exchangeableGifts = computed(() =>
  giftList.value.filter(g =>
    String(g.creatorId) === String(userStore.userInfo?.userId)
    && g.pointsCost > 0
    && g.remainingQuantity > 0,
  ),
)

const myPendingGifts = computed(() =>
  giftList.value.filter(g =>
    String(g.creatorId) === String(userStore.userInfo?.userId)
    && (!g.pointsCost || g.pointsCost === 0),
  ),
)

async function fetchGifts() {
  if (!coupleStore.isBound)
    return
  loading.value = true
  try {
    const res = await getGiftList({ page: 1, pageSize: 50 })
    giftList.value = res.list
    // 获取待确认的兑换记录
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

// 打开定价弹窗
function openPriceModal(gift: IGift) {
  pricingGift.value = gift
  priceInput.value = 50
  showPriceModal.value = true
}

// 设定价格
async function handleSetPrice() {
  if (!pricingGift.value || priceInput.value <= 0)
    return

  priceLoading.value = true
  try {
    await setGiftPrice(pricingGift.value.id, { pointsCost: priceInput.value })
    uni.showToast({ title: '定价成功', icon: 'success' })
    showPriceModal.value = false
    fetchGifts()
  }
  catch (e) {
    console.error(e)
  }
  finally {
    priceLoading.value = false
  }
}

// 兑换数量弹窗
const showExchangeModal = ref(false)
const exchangingGift = ref<IGift | null>(null)
const exchangeQuantity = ref(1)
const maxExchangeQuantity = computed(() => {
  if (!exchangingGift.value)
    return 0
  const gift = exchangingGift.value
  const maxByPoints = gift.pointsCost > 0 ? Math.floor(pointsStore.balance.balance / gift.pointsCost) : 0
  return Math.min(maxByPoints, gift.remainingQuantity)
})
const exchangeTotalCost = computed(() => {
  if (!exchangingGift.value)
    return 0
  return exchangingGift.value.pointsCost * exchangeQuantity.value
})

// 兑换礼物
async function handleExchange(gift: IGift) {
  const maxByPoints = gift.pointsCost > 0 ? Math.floor(pointsStore.balance.balance / gift.pointsCost) : 0
  const maxQty = Math.min(maxByPoints, gift.remainingQuantity)
  if (maxQty <= 0) {
    uni.showToast({ title: '积分不足', icon: 'none' })
    return
  }

  if (gift.remainingQuantity > 1) {
    // 显示数量选择弹窗
    exchangingGift.value = gift
    exchangeQuantity.value = 1
    showExchangeModal.value = true
  }
  else {
    // 只有 1 个，直接确认
    uni.showModal({
      title: '确认兑换',
      content: `确定要花费 ${gift.pointsCost} 积分兑换「${gift.name}」吗？`,
      success: async (res) => {
        if (res.confirm) {
          try {
            await exchangeGift(gift.id, 1)
            uni.showToast({ title: '兑换成功，等待对方确认', icon: 'success' })
            fetchGifts()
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
  if (!exchangingGift.value)
    return
  try {
    await exchangeGift(exchangingGift.value.id, exchangeQuantity.value)
    uni.showToast({ title: '兑换成功，等待对方确认', icon: 'success' })
    showExchangeModal.value = false
    fetchGifts()
  }
  catch (e) {
    console.error(e)
  }
}

function goCreate() {
  uni.navigateTo({ url: '/pages/gift/create' })
}

function goExchanges() {
  uni.navigateTo({ url: '/pages/gift/exchanges' })
}

function goToBind() {
  uni.navigateTo({ url: '/pages/couple/bind' })
}

// 待确认 - 确认兑换
function handleConfirmExchange(exchange: IGiftExchange) {
  uni.showModal({
    title: '确认兑换',
    content: `确认「${exchange.giftName}」的兑换请求吗？`,
    success: async (res) => {
      if (res.confirm) {
        try {
          await confirmExchange(exchange.id)
          uni.showToast({ title: '已确认兑换', icon: 'success' })
          fetchGifts()
        }
        catch (e) {
          console.error(e)
        }
      }
    },
  })
}

// 待确认 - 拒绝兑换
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
    fetchGifts()
  }
  catch (e) {
    console.error(e)
  }
}

function goDetail(id: string) {
  uni.navigateTo({ url: `/pages/gift/detail?id=${id}` })
}

onShow(() => {
  tokenStore.updateNowTime()
  fetchGifts()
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
      <text class="mb-8 text-center text-sm text-text-muted">登录后可用积分兑换礼物</text>
    </view>

    <!-- 未绑定提示 -->
    <view v-else-if="!coupleStore.isBound" class="min-h-[70vh] flex flex-col items-center justify-center px-8">
      <view class="relative mb-8 h-32 w-32">
        <view class="absolute inset-0 animate-pulse rounded-full from-romantic-rose/20 to-romantic-pink/20 bg-gradient-to-br" />
        <view class="absolute inset-2 rounded-full from-romantic-rose/30 to-romantic-pink/30 bg-gradient-to-br" />
        <view class="absolute inset-0 center">
          <text class="i-carbon-favorite-filled text-6xl text-primary" />
        </view>
      </view>
      <text class="mb-2 text-xl text-text font-bold">还没有绑定另一半</text>
      <text class="mb-8 text-center text-sm text-text-muted">绑定后可用积分兑换礼物</text>
      <wd-button type="primary" size="large" round custom-class="!bg-primary !shadow-lg" @click="goToBind">
        去绑定
      </wd-button>
    </view>

    <view v-else>
      <!-- 积分余额卡片 -->
      <view class="mx-4 mt-4 overflow-hidden gradient-card rounded-2xl p-5 soft-shadow">
        <view class="relative">
          <view class="absolute h-20 w-20 rounded-full bg-white/10 -right-6 -top-6" />
          <view class="absolute h-16 w-16 rounded-full bg-white/10 -bottom-4 -left-4" />

          <view class="relative z-10 flex items-center justify-between">
            <view>
              <view class="mb-1 flex items-center gap-2">
                <text class="i-carbon-star-filled text-lg text-white/80" />
                <text class="text-sm text-white/80">我的积分</text>
              </view>
              <text class="text-3xl text-white font-bold">{{ pointsStore.balance.balance }}</text>
            </view>
            <view
              class="cursor-pointer rounded-full bg-white/20 px-4 py-2 backdrop-blur-sm transition-colors active:bg-white/30"
              @click="goExchanges"
            >
              <text class="text-sm text-white">兑换记录</text>
            </view>
          </view>
        </view>
      </view>

      <!-- 待确认 -->
      <view v-if="pendingExchanges.length > 0" class="px-4 pt-4">
        <view class="mb-3 flex items-center gap-2">
          <text class="i-carbon-pending text-lg text-[#F59E0B]" />
          <text class="text-sm text-text font-bold">待确认</text>
        </view>
        <view class="space-y-3">
          <view
            v-for="exchange in pendingExchanges"
            :key="exchange.id"
            class="glass-card p-4 soft-shadow"
            @click="goDetail(exchange.giftId)"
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
      </view>

      <!-- 待定价商品 -->
      <view v-if="pendingPriceGifts.length > 0" class="px-4 pt-4">
        <view class="mb-3 flex items-center gap-2">
          <text class="i-carbon-edit text-lg text-accent" />
          <text class="text-sm text-text font-bold">待定价（TA发布的）</text>
        </view>
        <view class="space-y-3">
          <view
            v-for="gift in pendingPriceGifts"
            :key="gift.id"
            class="flex items-center gap-4 glass-card p-4 soft-shadow"
            @click="goDetail(gift.id)"
          >
            <view class="h-14 w-14 flex items-center justify-center rounded-xl bg-romantic-blush">
              <text class="i-carbon-gift text-2xl text-primary" />
            </view>
            <view class="flex-1">
              <text class="block text-text font-bold">{{ gift.name }}</text>
              <text v-if="gift.description" class="line-clamp-1 mt-1 text-xs text-text-muted">{{ gift.description }}</text>
            </view>
            <wd-button size="small" type="primary" @click="openPriceModal(gift)">
              定价
            </wd-button>
          </view>
        </view>
      </view>

      <!-- 可兑换商品 -->
      <view v-if="exchangeableGifts.length > 0" class="px-4 pt-4">
        <view class="mb-3 flex items-center gap-2">
          <text class="i-carbon-gift text-lg text-primary" />
          <text class="text-sm text-text font-bold">可兑换（TA已定价）</text>
        </view>
        <view class="grid grid-cols-2 gap-3">
          <view
            v-for="gift in exchangeableGifts"
            :key="gift.id"
            class="overflow-hidden glass-card soft-shadow"
            @click="goDetail(gift.id)"
          >
            <view class="relative h-28 flex items-center justify-center from-romantic-peach/50 to-romantic-blush bg-gradient-to-br">
              <text class="i-carbon-gift text-5xl text-primary/60" />
            </view>
            <view class="p-3">
              <text class="mb-1 block truncate text-sm text-text font-bold">{{ gift.name }}</text>
              <text v-if="gift.description" class="mb-2 block truncate text-xs text-text-muted">{{ gift.description }}</text>
              <view class="flex items-center justify-between">
                <view class="flex items-center gap-1">
                  <text class="i-carbon-star-filled text-xs text-accent" />
                  <text class="text-sm text-accent font-bold">{{ gift.pointsCost }}</text>
                  <text class="ml-2 text-xs text-text-muted">剩余 {{ gift.remainingQuantity }} 个</text>
                </view>
                <view
                  class="cursor-pointer rounded-full px-3 py-1.5 text-xs font-medium transition-all active:scale-95"
                  :class="pointsStore.balance.balance >= gift.pointsCost
                    ? 'bg-primary text-white shadow-sm'
                    : 'bg-gray-100 text-gray-400'"
                  @click="handleExchange(gift)"
                >
                  兑换
                </view>
              </view>
            </view>
          </view>
        </view>
      </view>

      <!-- 等待TA定价 -->
      <view v-if="myPendingGifts.length > 0" class="px-4 pt-4">
        <view class="mb-3 flex items-center gap-2">
          <text class="i-carbon-time text-lg text-text-muted" />
          <text class="text-sm text-text font-bold">等待TA定价</text>
        </view>
        <view class="space-y-3">
          <view
            v-for="gift in myPendingGifts"
            :key="gift.id"
            class="flex items-center gap-4 glass-card p-4 soft-shadow"
            @click="goDetail(gift.id)"
          >
            <view class="h-14 w-14 flex items-center justify-center rounded-xl bg-gray-100">
              <text class="i-carbon-gift text-2xl text-gray-400" />
            </view>
            <view class="flex-1">
              <text class="block text-text font-bold">{{ gift.name }}</text>
              <text class="mt-1 text-xs text-text-muted">等待TA定价</text>
            </view>
          </view>
        </view>
      </view>

      <!-- 空状态 -->
      <view v-if="!loading && giftList.length === 0 && pendingExchanges.length === 0" class="flex flex-col items-center py-20">
        <view class="mb-4 h-20 w-20 center rounded-full bg-romantic-peach/50">
          <text class="i-carbon-gift text-4xl text-text-muted" />
        </view>
        <text class="text-sm text-text-muted">礼物空空如也，快去添加吧</text>
      </view>

      <!-- 添加按钮 -->
      <view class="btn-float" @click="goCreate">
        <text class="i-carbon-add text-2xl text-white" />
      </view>
    </view>

    <!-- 定价弹窗 -->
    <wd-popup v-model="showPriceModal" position="bottom" round custom-style="padding: 24px; padding-bottom: calc(24px + env(safe-area-inset-bottom));" :z-index="2000">
      <view class="flex flex-col items-center">
        <text class="mb-2 text-lg text-text font-bold">设定积分价格</text>
        <text class="mb-6 text-sm text-text-muted">为「{{ pricingGift?.name }}」设定兑换所需积分</text>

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
        <text class="mb-6 text-sm text-text-muted">兑换「{{ exchangingGift?.name }}」</text>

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
        <text class="mb-4 text-xs text-text-muted">剩余 {{ exchangingGift?.remainingQuantity }} 个，最多可兑 {{ maxExchangeQuantity }} 个</text>

        <!-- 积分计算 -->
        <view class="mb-6 w-full rounded-xl bg-accent/10 px-4 py-3 text-center">
          <view class="flex items-center justify-center gap-1">
            <text class="i-carbon-star-filled text-sm text-accent" />
            <text class="text-base text-accent font-bold">{{ exchangingGift?.pointsCost }} x {{ exchangeQuantity }} = {{ exchangeTotalCost }} 积分</text>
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

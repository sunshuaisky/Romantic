<script lang="ts" setup>
// @ts-expect-error uqrcodejs没有类型声明
import UQRCode from 'uqrcodejs'
import { useCoupleStore } from '@/store/couple'
import { useUserStore } from '@/store/user'

definePage({
  style: {
    navigationBarTitleText: '情侣绑定',
  },
})

const coupleStore = useCoupleStore()
const userStore = useUserStore()

const activeTab = ref<'invite' | 'bind'>('invite')
const inviteCode = ref('')
const inviteExpiresAt = ref('')
const qrCodeUrl = ref('')
const loading = ref(false)

// 6位邀请码数组
const codeDigits = ref<string[]>(['', '', '', '', '', ''])
const inputCode = computed(() => codeDigits.value.join(''))

// 从URL参数获取邀请码（扫码进入时）
onLoad((query) => {
  if (query?.code) {
    activeTab.value = 'bind'
    const code = String(query.code).toUpperCase().slice(0, 6)
    code.split('').forEach((char, i) => {
      if (i < 6)
        codeDigits.value[i] = char
    })
  }
})

// 处理输入
function handleDigitInput(index: number, value: string) {
  const char = value.replace(/[^a-z0-9]/gi, '').toUpperCase().slice(-1)
  codeDigits.value[index] = char

  if (char && index < 5) {
    nextTick(() => {
      const nextInput = document.querySelector(`#code-input-${index + 1}`) as HTMLInputElement
      nextInput?.focus()
    })
  }
}

// 处理删除键
function handleKeydown(index: number, e: KeyboardEvent) {
  if (e.key === 'Backspace' && !codeDigits.value[index] && index > 0) {
    nextTick(() => {
      const prevInput = document.querySelector(`#code-input-${index - 1}`) as HTMLInputElement
      prevInput?.focus()
    })
  }
}

// 粘贴处理
function handlePaste(e: ClipboardEvent) {
  e.preventDefault()
  const pasteData = e.clipboardData?.getData('text')?.replace(/[^a-z0-9]/gi, '').toUpperCase().slice(0, 6)
  if (pasteData) {
    pasteData.split('').forEach((char, i) => {
      if (i < 6)
        codeDigits.value[i] = char
    })
  }
}

// 生成邀请码和二维码
async function handleGenerateInvite() {
  loading.value = true
  try {
    const res = await coupleStore.generateInvite()
    inviteCode.value = res.inviteCode
    inviteExpiresAt.value = res.expiresAt

    // 生成二维码
    generateQRCode(res.inviteCode)
  }
  catch (e) {
    console.error(e)
  }
  finally {
    loading.value = false
  }
}

// 生成二维码
function generateQRCode(code: string) {
  // #ifdef H5
  const qrH5 = new UQRCode()
  qrH5.data = `${window.location.origin}/pages/couple/bind?code=${code}`
  qrH5.size = 200
  qrH5.make()
  qrCodeUrl.value = qrH5.toDataURL()
  // #endif

  // #ifdef MP-WEIXIN
  // 小程序使用原生分享，不需要二维码
  qrCodeUrl.value = 'mp-share' // 标记为小程序分享模式
  // #endif
}

// 复制邀请码
function handleCopy() {
  if (!inviteCode.value)
    return
  uni.setClipboardData({
    data: inviteCode.value,
    success: () => {
      uni.showToast({ title: '已复制', icon: 'success' })
    },
  })
}

// 分享邀请码
function handleShare() {
  // #ifdef MP-WEIXIN
  // 微信小程序分享
  // #endif

  // #ifdef H5
  // H5复制链接
  const shareUrl = `${window.location.origin}/pages/couple/bind?code=${inviteCode.value}`
  uni.setClipboardData({
    data: shareUrl,
    success: () => {
      uni.showToast({ title: '链接已复制', icon: 'success' })
    },
  })
  // #endif
}

// 绑定情侣
async function handleBind() {
  if (!inputCode.value || inputCode.value.length !== 6) {
    uni.showToast({ title: '请输入6位邀请码', icon: 'none' })
    return
  }
  loading.value = true
  try {
    await coupleStore.bind(inputCode.value)
    uni.showToast({ title: '绑定成功', icon: 'success' })
    setTimeout(() => {
      uni.switchTab({ url: '/pages/index/index' })
    }, 1500)
  }
  catch (e) {
    console.error(e)
  }
  finally {
    loading.value = false
  }
}

// 格式化过期时间
const formattedExpires = computed(() => {
  if (!inviteExpiresAt.value)
    return ''
  const date = new Date(inviteExpiresAt.value)
  return `${date.getMonth() + 1}月${date.getDate()}日 ${date.getHours()}:${String(date.getMinutes()).padStart(2, '0')}`
})

// 微信小程序分享
onShareAppMessage(() => {
  return {
    title: `${userStore.userInfo?.nickname || '我'}邀请你成为情侣`,
    path: `/pages/couple/bind?code=${inviteCode.value}`,
  }
})
</script>

<template>
  <view class="min-h-screen from-romantic-blush via-white to-romantic-peach/30 bg-gradient-to-b px-5 pb-safe">
    <!-- 顶部状态栏占位 + 间距 -->
    <view class="pt-safe">
      <view class="h-6" />
    </view>

    <!-- Tab 切换 -->
    <view class="mx-auto mb-6 max-w-xs flex rounded-2xl bg-white/80 p-1.5 shadow-sm backdrop-blur-sm">
      <view
        class="flex-1 cursor-pointer rounded-xl py-3 text-center text-sm transition-all"
        :class="activeTab === 'invite' ? 'bg-primary text-white font-bold shadow-md' : 'text-text-muted'"
        @click="activeTab = 'invite'"
      >
        邀请对方
      </view>
      <view
        class="flex-1 cursor-pointer rounded-xl py-3 text-center text-sm transition-all"
        :class="activeTab === 'bind' ? 'bg-primary text-white font-bold shadow-md' : 'text-text-muted'"
        @click="activeTab = 'bind'"
      >
        接受邀请
      </view>
    </view>

    <!-- 邀请对方 -->
    <view v-if="activeTab === 'invite'" class="flex flex-col items-center pt-4">
      <!-- 图标容器 -->
      <view class="relative mb-6">
        <view class="absolute inset-0 scale-150 rounded-full bg-primary/10 blur-xl" />
        <view class="relative h-20 w-20 center rounded-full from-romantic-rose to-romantic-pink bg-gradient-to-br shadow-lg">
          <text class="i-carbon-send-alt text-3xl text-white" />
        </view>
      </view>

      <text class="mb-2 text-lg text-text font-bold">邀请 TA 一起</text>
      <text class="mb-6 text-sm text-text-muted">生成邀请码，分享给你的另一半</text>

      <!-- 邀请码卡片 -->
      <view v-if="inviteCode" class="mb-6 w-full">
        <view class="overflow-hidden glass-card p-6 soft-shadow">
          <!-- 二维码 - 仅H5显示 -->
          <!-- #ifdef H5 -->
          <view v-if="qrCodeUrl" class="mb-4 flex justify-center">
            <image :src="qrCodeUrl" class="h-40 w-40 rounded-xl" />
          </view>
          <!-- #endif -->

          <!-- 小程序分享提示 -->
          <!-- #ifdef MP-WEIXIN -->
          <view class="mb-4 flex flex-col items-center">
            <view class="mb-3 h-16 w-16 center rounded-full bg-romantic-blush">
              <text class="i-carbon-share text-2xl text-primary" />
            </view>
            <text class="text-sm text-text-muted">点击下方"分享给TA"发送邀请</text>
          </view>
          <!-- #endif -->

          <!-- 邀请码 -->
          <text class="mb-2 block text-center text-xs text-text-muted">邀请码</text>
          <view class="mb-3 flex items-center justify-center gap-3">
            <text class="text-3xl text-primary font-bold tracking-[0.5em]">{{ inviteCode }}</text>
            <view
              class="h-10 w-10 center cursor-pointer rounded-full bg-romantic-blush transition-transform active:scale-95"
              @click="handleCopy"
            >
              <text class="i-carbon-copy text-lg text-primary" />
            </view>
          </view>

          <view class="flex items-center justify-center gap-1 text-xs text-text-muted">
            <text class="i-carbon-time" />
            <text>有效期至 {{ formattedExpires }}</text>
          </view>
        </view>

        <!-- 分享按钮组 -->
        <view class="mt-4 flex gap-3">
          <button
            class="flex flex-1 items-center justify-center gap-2 rounded-xl bg-white py-3.5 text-sm text-text font-medium shadow-sm transition-transform active:scale-98"
            @click="handleCopy"
          >
            <text class="i-carbon-copy text-lg text-primary" />
            复制邀请码
          </button>
          <!-- #ifdef MP-WEIXIN -->
          <button
            open-type="share"
            class="flex flex-1 items-center justify-center gap-2 rounded-xl bg-primary py-3.5 text-sm text-white font-medium shadow-md transition-transform active:scale-98"
          >
            <text class="i-carbon-share text-lg" />
            分享给TA
          </button>
          <!-- #endif -->
          <!-- #ifdef H5 -->
          <button
            class="flex flex-1 items-center justify-center gap-2 rounded-xl bg-primary py-3.5 text-sm text-white font-medium shadow-md transition-transform active:scale-98"
            @click="handleShare"
          >
            <text class="i-carbon-share text-lg" />
            复制链接
          </button>
          <!-- #endif -->
        </view>
      </view>

      <wd-button
        v-else
        type="primary"
        size="large"
        round
        :loading="loading"
        custom-class="!bg-primary !shadow-lg !shadow-primary/30"
        @click="handleGenerateInvite"
      >
        生成邀请码
      </wd-button>

      <view v-if="inviteCode" class="mt-4">
        <wd-button
          type="primary"
          size="large"
          round
          :loading="loading"
          custom-class="!bg-white !text-primary !shadow-md"
          @click="handleGenerateInvite"
        >
          重新生成
        </wd-button>
      </view>
    </view>

    <!-- 接受邀请 -->
    <view v-else class="flex flex-col items-center pt-4">
      <!-- 图标容器 -->
      <view class="relative mb-6">
        <view class="absolute inset-0 scale-150 rounded-full bg-primary/10 blur-xl" />
        <view class="relative h-20 w-20 center rounded-full from-romantic-rose to-romantic-pink bg-gradient-to-br shadow-lg">
          <text class="i-carbon-favorite-filled text-3xl text-white" />
        </view>
      </view>

      <text class="mb-2 text-lg text-text font-bold">接受邀请</text>
      <text class="mb-6 text-sm text-text-muted">输入或扫描对方的邀请码完成绑定</text>

      <!-- 6位邀请码输入框 -->
      <view class="mb-6 flex justify-center gap-2">
        <view
          v-for="(digit, index) in codeDigits"
          :key="index"
          class="code-box"
          :class="{ 'code-box-filled': digit }"
        >
          <input
            :id="`code-input-${index}`"
            type="text"
            :value="digit"
            :maxlength="1"
            class="code-input"
            @input="(e: any) => handleDigitInput(index, e.detail.value)"
            @keydown="(e: any) => handleKeydown(index, e)"
            @paste="(e: any) => handlePaste(e)"
          >
        </view>
      </view>

      <!-- 确认绑定按钮 -->
      <wd-button
        type="primary"
        size="large"
        round
        block
        :loading="loading"
        :disabled="inputCode.length !== 6"
        custom-class="!bg-primary !shadow-lg !shadow-primary/30"
        @click="handleBind"
      >
        确认绑定
      </wd-button>
    </view>

    <!-- 底部提示 -->
    <view class="mt-8 text-center">
      <text class="text-xs text-text-muted/60">绑定后可一起完成任务、兑换礼物</text>
    </view>
  </view>
</template>

<style scoped lang="scss">
.code-box {
  width: 44px;
  height: 54px;
  background: rgba(255, 255, 255, 0.9);
  border: 2px solid rgba(254, 205, 211, 0.6);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.2s ease;

  &:focus-within {
    border-color: #e11d48;
    box-shadow: 0 0 0 3px rgba(225, 29, 72, 0.1);
  }
}

.code-box-filled {
  border-color: #e11d48;
  background: rgba(255, 241, 242, 0.8);
}

.code-input {
  width: 100%;
  height: 100%;
  text-align: center;
  font-size: 24px;
  font-weight: bold;
  color: #e11d48;
  background: transparent;
  border: none;
  outline: none;
  caret-color: #e11d48;
}
</style>

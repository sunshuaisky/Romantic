<script setup lang="ts">
import { customTabbarEnable, needHideNativeTabbar, tabbarCacheEnable } from './config'
import { tabbarList, tabbarStore } from './store'

// #ifdef MP-WEIXIN
defineOptions({
  virtualHost: true,
})
// #endif

function handleClick(index: number) {
  if (index === tabbarStore.curIdx)
    return

  const list = tabbarList.value
  if (!list[index])
    return

  const url = list[index].pagePath
  tabbarStore.setCurIdx(index)

  if (tabbarCacheEnable) {
    uni.switchTab({ url })
  }
  else {
    uni.navigateTo({ url })
  }
}

// #ifndef MP-WEIXIN || MP-ALIPAY
onLoad(() => {
  needHideNativeTabbar
  && uni.hideTabBar({
    fail(err) {
      console.log('hideTabBar fail: ', err)
    },
  })
})
// #endif

// #ifdef MP-ALIPAY
onMounted(() => {
  customTabbarEnable
  && uni.hideTabBar({
    fail(err) {
      console.log('hideTabBar fail: ', err)
    },
  })
})
// #endif
</script>

<template>
  <view v-if="customTabbarEnable" class="h-80px pb-safe">
    <!-- 浮动悬浮式 Tabbar -->
    <view class="floating-tabbar" @touchmove.stop.prevent>
      <view class="tabbar-inner">
        <view
          v-for="(item, index) in tabbarList"
          :key="index"
          class="tab-item"
          :class="{ 'tab-active': tabbarStore.curIdx === index }"
          @click="handleClick(index)"
        >
          <!-- 光晕背景 -->
          <view v-if="tabbarStore.curIdx === index" class="tab-glow" />

          <!-- 图标 -->
          <view
            class="tab-icon"
            :class="[
              item.icon,
              tabbarStore.curIdx === index ? 'text-primary' : 'text-gray-400',
            ]"
          />

          <!-- 文字 -->
          <text
            class="tab-text"
            :class="tabbarStore.curIdx === index ? 'text-primary font-medium' : 'text-gray-400'"
          >
            {{ item.text }}
          </text>

          <!-- 角标 -->
          <view v-if="item.badge" class="tab-badge">
            <view v-if="item.badge === 'dot'" class="badge-dot" />
            <view v-else class="badge-num">
              {{ item.badge > 99 ? '99+' : item.badge }}
            </view>
          </view>
        </view>
      </view>
    </view>
  </view>
</template>

<style scoped lang="scss">
.floating-tabbar {
  position: fixed;
  bottom: 8px;
  left: 16px;
  right: 16px;
  z-index: 1000;
  padding-bottom: env(safe-area-inset-bottom);
}

.tabbar-inner {
  display: flex;
  align-items: center;
  justify-content: space-around;
  height: 64px;
  padding: 0 8px;
  background: rgba(255, 253, 249, 0.95);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border-radius: 24px;
  box-shadow:
    0 12px 34px rgba(154, 88, 72, 0.14),
    0 4px 16px rgba(97, 60, 66, 0.08),
    0 0 0 1px rgba(255, 255, 255, 0.8) inset;
}

.tab-item {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  flex: 1;
  height: 100%;
  cursor: pointer;
  transition: transform 0.2s ease;

  &:active {
    transform: scale(0.92);
  }
}

// 光晕效果
.tab-glow {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -55%);
  width: 40px;
  height: 40px;
  background: radial-gradient(circle, rgba(233, 85, 114, 0.22) 0%, rgba(255, 199, 170, 0.16) 48%, transparent 72%);
  border-radius: 50%;
  filter: blur(4px);
  z-index: 0;
  animation: glow-pulse 2s ease-in-out infinite;
}

@keyframes glow-pulse {
  0%,
  100% {
    opacity: 0.8;
    transform: translate(-50%, -55%) scale(1);
  }
  50% {
    opacity: 1;
    transform: translate(-50%, -55%) scale(1.1);
  }
}

.tab-icon {
  position: relative;
  z-index: 1;
  font-size: 22px;
  margin-bottom: 2px;
  transition: all 0.25s ease;
}

.tab-active .tab-icon {
  transform: scale(1.1);
}

.tab-text {
  position: relative;
  z-index: 1;
  font-size: 11px;
  transition: all 0.25s ease;
}

.tab-badge {
  position: absolute;
  top: 4px;
  right: 50%;
  transform: translateX(16px);
  z-index: 2;
}

.badge-dot {
  width: 8px;
  height: 8px;
  background: var(--r-color-danger);
  border-radius: 50%;
  border: 2px solid white;
  box-shadow: 0 2px 4px rgba(217, 71, 88, 0.32);
}

.badge-num {
  min-width: 18px;
  height: 18px;
  padding: 0 5px;
  background: var(--r-color-danger);
  border-radius: 9px;
  border: 2px solid white;
  font-size: 10px;
  font-weight: 600;
  color: white;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 2px 4px rgba(217, 71, 88, 0.32);
}
</style>

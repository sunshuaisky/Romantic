<script setup lang="ts">
import type { CustomTabBarItem } from './types'
import { tabbarStore } from './store'

const props = defineProps<{
  item: CustomTabBarItem
  index: number
  isBulge?: boolean
}>()

const isActive = computed(() => tabbarStore.curIdx === props.index)

function getImageByIndex(index: number, item: CustomTabBarItem) {
  if (!item.iconActive) {
    console.warn('image 模式下，需要配置 iconActive (高亮时的图片），否则无法切换高亮图片')
    return item.icon
  }
  return tabbarStore.curIdx === index ? item.iconActive : item.icon
}
</script>

<template>
  <view class="flex flex-col items-center justify-center py-1">
    <!-- 图标容器 -->
    <view
      class="relative mb-1 flex items-center justify-center transition-all duration-200"
      :class="[
        isActive ? 'scale-110' : 'scale-100',
      ]"
    >
      <!-- 选中态背景光晕 -->
      <view
        v-if="isActive && !isBulge"
        class="absolute inset-0 rounded-full bg-primary/10 blur-sm transition-opacity duration-300 -m-1"
      />

      <template v-if="item.iconType === 'uiLib'">
        <!-- UI库图标 -->
      </template>

      <template v-if="item.iconType === 'unocss' || item.iconType === 'iconfont'">
        <view
          :class="[
            item.icon,
            isBulge ? 'text-80px' : 'text-22px',
            isActive ? 'drop-shadow-sm' : '',
          ]"
          class="relative z-10 transition-all duration-200"
        />
      </template>

      <template v-if="item.iconType === 'image'">
        <image
          :src="getImageByIndex(index, item)"
          mode="scaleToFill"
          :class="isBulge ? 'h-80px w-80px' : 'h-24px w-24px'"
          class="relative z-10"
        />
      </template>
    </view>

    <!-- 文字 -->
    <view
      v-if="!isBulge"
      class="text-11px font-medium transition-all duration-200"
      :class="isActive ? 'opacity-100' : 'opacity-70'"
    >
      {{ item.text }}
    </view>

    <!-- 选中指示点 -->
    <view
      v-if="isActive && !isBulge"
      class="mt-1 h-1 w-1 rounded-full bg-primary transition-all duration-300"
    />

    <!-- 角标显示 -->
    <view v-if="item.badge" class="absolute -right-1 -top-1">
      <template v-if="item.badge === 'dot'">
        <view class="h-2 w-2 rounded-full bg-danger shadow-sm" />
      </template>
      <template v-else>
        <view class="box-border h-4 min-w-4 center rounded-full bg-danger px-1 text-center text-10px text-white font-medium shadow-sm">
          {{ item.badge > 99 ? '99+' : item.badge }}
        </view>
      </template>
    </view>
  </view>
</template>

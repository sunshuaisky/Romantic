import type { Preset } from 'unocss'
import { FileSystemIconLoader } from '@iconify/utils/lib/loader/node-loaders'

// https://www.npmjs.com/package/@uni-helper/unocss-preset-uni
import { presetUni } from '@uni-helper/unocss-preset-uni'
// @see https://unocss.dev/presets/legacy-compat
import { presetLegacyCompat } from '@unocss/preset-legacy-compat'
import {
  defineConfig,
  presetIcons,
  transformerDirectives,
  transformerVariantGroup,
} from 'unocss'

export default defineConfig({
  presets: [
    presetUni({
      attributify: false,
    }),
    presetIcons({
      scale: 1.2,
      warn: true,
      extraProperties: {
        'display': 'inline-block',
        'vertical-align': 'middle',
      },
      collections: {
        // 注册本地 SVG 图标集合, 从本地文件系统加载图标
        // 在 './src/static/my-icons' 目录下的所有 svg 文件将被注册为图标，
        // my-icons 是图标集合名称，使用 `i-my-icons-图标名` 调用
        'my-icons': FileSystemIconLoader(
          './src/static/my-icons',
          // 可选的，你可以提供一个 transform 回调来更改每个图标
          (svg) => {
            let svgStr = svg

            // 如果 SVG 文件未定义 `fill` 属性，则默认填充 `currentColor`, 这样图标颜色会继承文本颜色，方便在不同场景下适配
            svgStr = svgStr.includes('fill="')
              ? svgStr
              : svgStr.replace(/^<svg /, '<svg fill="currentColor" ')

            // 如果 svg 有 width, 和 height 属性，将这些属性改为 1em，否则无法显示图标
            svgStr = svgStr
              .replace(/(<svg.*?width=)"(.*?)"/, '$1"1em"')
              .replace(/(<svg.*?height=)"(.*?)"/, '$1"1em"')

            return svgStr
          },
        ),
      },
    }),
    // TODO: check 是否会有别的影响
    // 处理低端安卓机的样式问题
    // 将颜色函数 (rgb()和hsl()) 从空格分隔转换为逗号分隔，更好的兼容性app端，example：
    // `rgb(255 0 0)` -> `rgb(255, 0, 0)`
    // `rgba(255 0 0 / 0.5)` -> `rgba(255, 0, 0, 0.5)`
    presetLegacyCompat({
      commaStyleColorFunction: true,
      legacyColorSpace: true, // by QQ4群-量子蔷薇
      // @菲鸽 unocss 配置中，建议在 presetLegacyCompat 中添加 legacyColorSpace: true，以去除生成的颜色样式中的 in oklch 关键字，现在发现有些渐变色生成不符合预期
    }) as Preset,
  ],
  transformers: [
    // 启用指令功能：主要用于支持 @apply、@screen 和 theme() 等 CSS 指令
    transformerDirectives(),
    // 启用 () 分组功能
    // 支持css class组合，eg: `<div class="hover:(bg-gray-400 font-medium) font-(light mono)">测试 unocss</div>`
    transformerVariantGroup(),
  ],
  shortcuts: [
    {
      'center': 'flex justify-center items-center',
      // 温馨可爱设计系统
      'warm-card': 'border border-border rounded-4 bg-card shadow-soft',
      'soft-card': 'border border-border rounded-4 bg-card shadow-soft',
      // 兼容旧页面命名，视觉上改为温暖纸面卡片
      'glass-card': 'border border-border rounded-4 bg-card shadow-soft',
      'paper-card': 'border border-border rounded-4 bg-card shadow-soft',
      'dashed-card': 'border border-border-strong border-dashed rounded-4 bg-surface-warm',
      'gradient-card': 'rounded-4 bg-gradient-to-br from-primary-soft via-surface to-secondary-soft',
      'soft-shadow': 'shadow-[0_10rpx_28rpx_rgba(154,88,72,0.10)]',
      'soft-shadow-md': 'shadow-[0_18rpx_52rpx_rgba(154,88,72,0.16)]',
      'icon-well': 'h-10 w-10 center rounded-2 border border-primary/12 bg-primary-soft text-primary',
      'reward-chip': 'inline-flex items-center gap-1 rounded-full border border-reward/30 bg-reward-soft px-2.5 py-1 text-xs text-reward-deep font-bold',
      'cute-chip': 'inline-flex items-center gap-1 rounded-full border border-primary/14 bg-primary-soft px-3 py-1 text-xs text-primary-deep font-bold',
      'btn-float': 'fixed bottom-24 right-5 z-20 h-14 w-14 rounded-full bg-primary shadow-primary center active:scale-97 transition-transform',
    },
  ],
  // 动态图标需要在这里配置，或者写在vue页面中注释掉
  safelist: [
    'i-carbon-code',
    'i-carbon-home',
    'i-carbon-user',
    'i-carbon-ibm-watson-language-translator',
    'i-carbon-menu',
    'i-carbon-task',
    'i-carbon-gift',
    'i-carbon-star',
    'i-carbon-star-filled',
    'i-carbon-checkmark',
    'i-carbon-close',
    'i-carbon-add',
    'i-carbon-trophy',
    'i-carbon-time',
    'i-carbon-copy',
    'i-carbon-favorite',
    'i-carbon-favorite-filled',
    'i-carbon-calendar',
    'i-carbon-chart-line',
    'i-carbon-arrow-up',
    'i-carbon-arrow-down',
    'i-carbon-receipt',
    'i-carbon-unlink',
    'i-carbon-logout',
    'i-carbon-chevron-right',
  ],
  rules: [
    [
      'p-safe',
      {
        padding:
          'env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)',
      },
    ],
    ['pt-safe', { 'padding-top': 'env(safe-area-inset-top)' }],
    ['pb-safe', { 'padding-bottom': 'env(safe-area-inset-bottom)' }],
  ],
  theme: {
    colors: {
      /** 品牌主色 - 草莓糖浆 */
      'primary': '#E95572',
      'primary-deep': '#C93455',
      'primary-soft': '#FFE3EA',
      /** 品牌次色 - 蜜桃 */
      'secondary': '#FFC7AA',
      'secondary-soft': '#FFE3D1',
      /** 点缀色 - 蜂蜜 */
      'accent': '#F5B84B',
      'reward': {
        DEFAULT: '#F5B84B',
        soft: '#FFF0C2',
        deep: '#855A08',
      },
      /** 成功色 - 薄荷 */
      'success': '#72C9AD',
      'success-soft': '#DAF6ED',
      /** 警告色 */
      'warning': '#F5B84B',
      'warning-soft': '#FFF0C2',
      /** 错误色 */
      'danger': '#D94758',
      'danger-soft': '#FFE0E3',
      /** 信息色 */
      'info': '#79B8F2',
      'info-soft': '#DDECFF',
      /** 边框色 */
      'border': '#EFD6C8',
      'border-strong': '#E4BCAE',
      /** 卡片色 */
      'card': '#FFFEFA',
      /** 页面底色 */
      'surface': {
        DEFAULT: '#FFFDF9',
        warm: '#FFF8EF',
        peach: '#FFEFD9',
      },
      /** 文字色 */
      'text': {
        DEFAULT: '#613C42',
        light: '#825B61',
        muted: '#A98272',
      },
      /** 浪漫渐变色 */
      'romantic': {
        rose: '#E95572',
        pink: '#FF8FA3',
        peach: '#FFE3D1',
        blush: '#FFF8EF',
        honey: '#FFF0C2',
        mist: '#DAF6ED',
        sky: '#DDECFF',
      },
    },
    boxShadow: {
      soft: '0 10rpx 28rpx rgba(154,88,72,0.10)',
      lift: '0 18rpx 52rpx rgba(154,88,72,0.16)',
      pressed: '0 4rpx 14rpx rgba(154,88,72,0.08)',
      primary: '0 16rpx 36rpx rgba(233,85,114,0.22)',
    },
    borderRadius: {
      1: '10rpx',
      2: '16rpx',
      3: '24rpx',
      4: '32rpx',
    },
    fontSize: {
      /** 提供更小号的字体，用法如：text-2xs */
      '2xs': ['20rpx', '28rpx'],
      '3xs': ['18rpx', '26rpx'],
      'caption': ['20rpx', '28rpx'],
      'small': ['24rpx', '34rpx'],
      'body': ['28rpx', '40rpx'],
      'title': ['34rpx', '44rpx'],
      'heading': ['42rpx', '50rpx'],
      'display': ['56rpx', '66rpx'],
    },
  },
  // windows 系统会报错：[plugin:unocss:transformers:pre] Cannot overwrite a zero-length range - use append Left or prependRight instead.
  // 去掉下面的就正常了
  // content: {
  //   /**
  //    * 解决小程序报错 `./app.wxss(78:2814): unexpected unexpected at pos 5198`
  //    * 为什么同时使用include和exclude？虽然看起来多余，但同时配置两者是一种常见的 `防御性编程` 做法。
  //      1. 结构变化保障 : 如果未来项目结构发生变化，某些排除目录可能被移动到包含路径下，exclude配置可以确保它们仍被排除
  //      2. 明确性 : 明确列出要排除的目录使配置意图更加清晰
  //      3. 性能优化 : 避免处理不必要的文件，提高构建性能
  //      4. 防止冲突 : 排除第三方库和构建输出目录，避免潜在的CSS冲突
  //    */
  //   pipeline: {
  //     exclude: [
  //       'node_modules/**/*',
  //       'public/**/*',
  //       'dist/**/*',
  //     ],
  //     include: [
  //       './src/**/*',
  //     ],
  //   },
  // },
})

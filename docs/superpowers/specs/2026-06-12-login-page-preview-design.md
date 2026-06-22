# 登录页设计图补齐方案

## 目标

为 `design-previews` 补充登录页静态设计图，使预览集合覆盖当前 Flutter 应用的登录流程。

## 交付范围

- 新增 `design-previews/15-page-login.svg`。
- 更新 `design-previews/generate-page-previews.mjs`，让登录页由现有生成脚本统一产出。
- 更新 `design-previews/all-pages-overview.html`，加入登录页并将页面数量从 11 调整为 12。
- 更新 `design-previews/README.md`，记录登录页设计图。
- 不修改 Flutter 登录页或业务逻辑。

## 视觉设计

采用已确认的 A 方向，忠实映射当前 Flutter 登录页：

- 使用现有 `430 × 932` 手机画布、奶油色渐变背景和暖粉主色。
- 顶部使用三层圆形光晕与爱心图标，表达 Flutter 页面中的脉冲爱心动画静态状态。
- 居中显示“情侣专属空间”和“登录后开启你们的甜蜜之旅”。
- 使用两个独立圆角输入卡片展示手机号与验证码输入。
- 验证码卡片右侧展示“获取验证码”操作。
- 使用暖粉渐变全宽登录按钮。
- 底部展示服务协议与隐私政策提示。
- 登录页不显示顶部导航栏或底部标签栏。

## 一致性要求

- 复用生成脚本中的颜色、阴影、字体和图标方法。
- 文案与 `romantic-flutter/lib/screens/login/login_screen.dart` 保持一致。
- 文件命名延续当前序号，使用 `15-page-login.svg`，避免重排已有设计图。

## 验证

- 运行 `node design-previews/generate-page-previews.mjs`。
- 确认 `15-page-login.svg` 为合法 SVG，尺寸为 `430 × 932`。
- 确认总览页面包含 12 个页面条目并引用登录页。
- 确认 README 包含登录页说明。

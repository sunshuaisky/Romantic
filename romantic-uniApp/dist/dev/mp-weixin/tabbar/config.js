"use strict";
const TABBAR_STRATEGY_MAP = {
  NATIVE_TABBAR: 1,
  CUSTOM_TABBAR: 2
};
const selectedTabbarStrategy = TABBAR_STRATEGY_MAP.CUSTOM_TABBAR;
const nativeTabbarList = [
  {
    iconPath: "static/tabbar/home.png",
    selectedIconPath: "static/tabbar/homeHL.png",
    pagePath: "pages/index/index",
    text: "首页"
  },
  {
    iconPath: "static/tabbar/personal.png",
    selectedIconPath: "static/tabbar/personalHL.png",
    pagePath: "pages/me/me",
    text: "个人"
  }
];
const customTabbarList = [
  {
    text: "首页",
    pagePath: "pages/index/index",
    iconType: "unocss",
    icon: "i-carbon-home"
  },
  {
    text: "任务",
    pagePath: "pages/task/task",
    iconType: "unocss",
    icon: "i-carbon-task"
  },
  {
    text: "礼物",
    pagePath: "pages/gift/gift",
    iconType: "unocss",
    icon: "i-carbon-gift"
  },
  {
    text: "我的",
    pagePath: "pages/me/me",
    iconType: "unocss",
    icon: "i-carbon-user"
  }
];
const tabbarCacheEnable = [TABBAR_STRATEGY_MAP.NATIVE_TABBAR, TABBAR_STRATEGY_MAP.CUSTOM_TABBAR].includes(selectedTabbarStrategy);
const customTabbarEnable = [TABBAR_STRATEGY_MAP.CUSTOM_TABBAR].includes(selectedTabbarStrategy);
customTabbarEnable ? customTabbarList.map((item) => ({ text: item.text, pagePath: item.pagePath })) : nativeTabbarList;
const tabbarList = customTabbarEnable ? customTabbarList : nativeTabbarList;
exports.customTabbarEnable = customTabbarEnable;
exports.tabbarCacheEnable = tabbarCacheEnable;
exports.tabbarList = tabbarList;

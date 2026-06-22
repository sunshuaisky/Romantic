"use strict";
var __defProp = Object.defineProperty;
var __defProps = Object.defineProperties;
var __getOwnPropDescs = Object.getOwnPropertyDescriptors;
var __getOwnPropSymbols = Object.getOwnPropertySymbols;
var __hasOwnProp = Object.prototype.hasOwnProperty;
var __propIsEnum = Object.prototype.propertyIsEnumerable;
var __defNormalProp = (obj, key, value) => key in obj ? __defProp(obj, key, { enumerable: true, configurable: true, writable: true, value }) : obj[key] = value;
var __spreadValues = (a, b) => {
  for (var prop in b || (b = {}))
    if (__hasOwnProp.call(b, prop))
      __defNormalProp(a, prop, b[prop]);
  if (__getOwnPropSymbols)
    for (var prop of __getOwnPropSymbols(b)) {
      if (__propIsEnum.call(b, prop))
        __defNormalProp(a, prop, b[prop]);
    }
  return a;
};
var __spreadProps = (a, b) => __defProps(a, __getOwnPropDescs(b));
const common_vendor = require("../common/vendor.js");
const tabbar_config = require("./config.js");
const tabbar_store = require("./store.js");
const _sfc_main = /* @__PURE__ */ common_vendor.defineComponent(__spreadProps(__spreadValues({}, {
  virtualHost: true
}), {
  __name: "index",
  setup(__props) {
    function handleClick(index) {
      if (index === tabbar_store.tabbarStore.curIdx)
        return;
      const list = tabbar_store.tabbarList.value;
      if (!list[index])
        return;
      const url = list[index].pagePath;
      tabbar_store.tabbarStore.setCurIdx(index);
      if (tabbar_config.tabbarCacheEnable) {
        common_vendor.index.switchTab({ url });
      } else {
        common_vendor.index.navigateTo({ url });
      }
    }
    return (_ctx, _cache) => {
      return common_vendor.e({
        a: common_vendor.unref(tabbar_config.customTabbarEnable)
      }, common_vendor.unref(tabbar_config.customTabbarEnable) ? {
        b: common_vendor.f(common_vendor.unref(tabbar_store.tabbarList), (item, index, i0) => {
          return common_vendor.e({
            a: common_vendor.unref(tabbar_store.tabbarStore).curIdx === index
          }, common_vendor.unref(tabbar_store.tabbarStore).curIdx === index ? {} : {}, {
            b: common_vendor.n(item.icon),
            c: common_vendor.n(common_vendor.unref(tabbar_store.tabbarStore).curIdx === index ? "text-primary" : "text-gray-400"),
            d: common_vendor.t(item.text),
            e: common_vendor.n(common_vendor.unref(tabbar_store.tabbarStore).curIdx === index ? "text-primary font-medium" : "text-gray-400"),
            f: item.badge
          }, item.badge ? common_vendor.e({
            g: item.badge === "dot"
          }, item.badge === "dot" ? {} : {
            h: common_vendor.t(item.badge > 99 ? "99+" : item.badge)
          }) : {}, {
            i: index,
            j: common_vendor.unref(tabbar_store.tabbarStore).curIdx === index ? 1 : "",
            k: common_vendor.o(($event) => handleClick(index), index)
          });
        }),
        c: common_vendor.o(() => {
        }),
        d: common_vendor.gei(_ctx, "")
      } : {});
    };
  }
}));
exports._sfc_main = _sfc_main;

"use strict";
var __defProp = Object.defineProperty;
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
const common_vendor = require("../common/vendor.js");
const tabbar_store = require("../tabbar/store.js");
const utils_index = require("../utils/index.js");
const navigateToInterceptor = {
  // 注意，这里的url是 '/' 开头的，如 '/pages/index/index'，跟 'pages.json' 里面的 path 不同
  // 增加对相对路径的处理，BY 网友 @ideal
  invoke({ url, query }) {
    var _a;
    if (url === void 0) {
      return;
    }
    let { path, query: _query } = utils_index.parseUrlToObj(url);
    __spreadValues(__spreadValues({}, _query), query);
    if (!path.startsWith("/")) {
      const currentPath = ((_a = utils_index.getLastPage()) == null ? void 0 : _a.route) || "";
      const normalizedCurrentPath = currentPath.startsWith("/") ? currentPath : `/${currentPath}`;
      const baseDir = normalizedCurrentPath.substring(0, normalizedCurrentPath.lastIndexOf("/"));
      path = `${baseDir}/${path}`;
    }
    tabbar_store.tabbarStore.setAutoCurIdx(path);
  }
};
const routeInterceptor = {
  install() {
    common_vendor.index.addInterceptor("navigateTo", navigateToInterceptor);
    common_vendor.index.addInterceptor("reLaunch", navigateToInterceptor);
    common_vendor.index.addInterceptor("redirectTo", navigateToInterceptor);
    common_vendor.index.addInterceptor("switchTab", navigateToInterceptor);
  }
};
exports.navigateToInterceptor = navigateToInterceptor;
exports.routeInterceptor = routeInterceptor;

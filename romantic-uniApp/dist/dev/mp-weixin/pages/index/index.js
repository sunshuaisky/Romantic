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
var __async = (__this, __arguments, generator) => {
  return new Promise((resolve, reject) => {
    var fulfilled = (value) => {
      try {
        step(generator.next(value));
      } catch (e) {
        reject(e);
      }
    };
    var rejected = (value) => {
      try {
        step(generator.throw(value));
      } catch (e) {
        reject(e);
      }
    };
    var step = (x) => x.done ? resolve(x.value) : Promise.resolve(x.value).then(fulfilled, rejected);
    step((generator = generator.apply(__this, __arguments)).next());
  });
};
const common_vendor = require("../../common/vendor.js");
const store_couple = require("../../store/couple.js");
const store_points = require("../../store/points.js");
const store_token = require("../../store/token.js");
const store_user = require("../../store/user.js");
const api_auth = require("../../api/auth.js");
if (!Array) {
  const _easycom_wd_button2 = common_vendor.resolveComponent("wd-button");
  const _easycom_wd_popup2 = common_vendor.resolveComponent("wd-popup");
  const _component_layout_default_uni = common_vendor.resolveComponent("layout-default-uni");
  const _component_global_ku_root = common_vendor.resolveComponent("global-ku-root");
  (_easycom_wd_button2 + _easycom_wd_popup2 + _component_layout_default_uni + _component_global_ku_root)();
}
const _easycom_wd_button = () => "../../node-modules/wot-design-uni/components/wd-button/wd-button.js";
const _easycom_wd_popup = () => "../../node-modules/wot-design-uni/components/wd-popup/wd-popup.js";
if (!Math) {
  (_easycom_wd_button + _easycom_wd_popup)();
}
const _sfc_main = /* @__PURE__ */ common_vendor.defineComponent(__spreadProps(__spreadValues({}, {
  name: "Home"
}), {
  __name: "index",
  setup(__props) {
    const coupleStore = store_couple.useCoupleStore();
    const pointsStore = store_points.usePointsStore();
    const tokenStore = store_token.useTokenStore();
    const userStore = store_user.useUserStore();
    const loading = common_vendor.ref(false);
    const showNicknameModal = common_vendor.ref(false);
    const tempAvatar = common_vendor.ref("");
    const nicknameInput = common_vendor.ref("");
    const isSubmitting = common_vendor.ref(false);
    const togetherDays = common_vendor.computed(() => {
      var _a;
      if (!((_a = coupleStore.coupleInfo) == null ? void 0 : _a.boundAt))
        return 0;
      const boundDate = new Date(coupleStore.coupleInfo.boundAt);
      const now = /* @__PURE__ */ new Date();
      const diff = now.getTime() - boundDate.getTime();
      return Math.floor(diff / (1e3 * 60 * 60 * 24));
    });
    const anniversaryCountdown = common_vendor.computed(() => {
      var _a;
      if (!((_a = coupleStore.coupleInfo) == null ? void 0 : _a.anniversary))
        return null;
      const anniversary = new Date(coupleStore.coupleInfo.anniversary);
      const now = /* @__PURE__ */ new Date();
      const thisYear = new Date(now.getFullYear(), anniversary.getMonth(), anniversary.getDate());
      if (thisYear.getTime() < now.getTime()) {
        thisYear.setFullYear(thisYear.getFullYear() + 1);
      }
      const diff = thisYear.getTime() - now.getTime();
      return Math.ceil(diff / (1e3 * 60 * 60 * 24));
    });
    const fetchData = () => __async(this, null, function* () {
      if (!tokenStore.hasLogin)
        return;
      loading.value = true;
      try {
        yield coupleStore.fetchCoupleInfo();
        if (coupleStore.isBound) {
          yield pointsStore.fetchBalance();
        }
      } catch (e) {
        console.error("fetchData error", e);
      } finally {
        loading.value = false;
      }
    });
    const onChooseAvatar = (e) => {
      const { avatarUrl } = e.detail;
      tempAvatar.value = avatarUrl;
      nicknameInput.value = "";
      showNicknameModal.value = true;
    };
    const onNicknameInput = (e) => {
      nicknameInput.value = e.detail.value;
    };
    const confirmLogin = () => __async(this, null, function* () {
      const nickname = nicknameInput.value.trim();
      if (!nickname) {
        common_vendor.index.showToast({ title: "请输入昵称", icon: "none" });
        return;
      }
      if (isSubmitting.value)
        return;
      isSubmitting.value = true;
      showNicknameModal.value = false;
      try {
        common_vendor.index.showLoading({ title: "登录中..." });
        const code = yield new Promise((resolve, reject) => {
          common_vendor.index.login({
            success: (res2) => {
              if (res2.code)
                resolve(res2.code);
              else
                reject(new Error("获取登录凭证失败"));
            },
            fail: reject
          });
        });
        const res = yield api_auth.wxLoginRomantic({
          code,
          nickname,
          avatar: tempAvatar.value
        });
        tokenStore.setTokenInfo({ token: res.token, expiresIn: 7 * 24 * 60 * 60 });
        userStore.setUserInfo({
          userId: res.user.id,
          username: res.user.nickname,
          nickname: res.user.nickname,
          avatar: res.user.avatar
        });
        common_vendor.index.showToast({ title: "登录成功", icon: "success" });
        yield fetchData();
      } catch (e) {
        console.error("登录失败", e);
        common_vendor.index.showToast({ title: (e == null ? void 0 : e.message) || "登录失败", icon: "none" });
      } finally {
        common_vendor.index.hideLoading();
        isSubmitting.value = false;
      }
    });
    const goToBind = () => {
      common_vendor.index.navigateTo({ url: "/pages/couple/bind" });
    };
    const goToTask = () => {
      common_vendor.index.switchTab({ url: "/pages/task/task" });
    };
    const goToGift = () => {
      common_vendor.index.switchTab({ url: "/pages/gift/gift" });
    };
    common_vendor.onShow(() => {
      tokenStore.updateNowTime();
      fetchData();
    });
    return (_ctx, _cache) => {
      return common_vendor.e({
        a: !common_vendor.unref(tokenStore).hasLogin
      }, !common_vendor.unref(tokenStore).hasLogin ? {
        b: common_vendor.o(onChooseAvatar)
      } : !common_vendor.unref(coupleStore).isBound ? {
        d: common_vendor.o(goToBind),
        e: common_vendor.p({
          type: "primary",
          size: "large",
          round: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg"
        })
      } : common_vendor.e({
        f: common_vendor.t(common_vendor.unref(togetherDays)),
        g: common_vendor.unref(anniversaryCountdown) !== null
      }, common_vendor.unref(anniversaryCountdown) !== null ? {
        h: common_vendor.t(common_vendor.unref(anniversaryCountdown))
      } : {}, {
        i: common_vendor.t(common_vendor.unref(pointsStore).balance.balance),
        j: common_vendor.t(common_vendor.unref(pointsStore).balance.totalEarned),
        k: common_vendor.t(common_vendor.unref(pointsStore).balance.totalSpent),
        l: common_vendor.o(goToTask),
        m: common_vendor.o(goToGift)
      }), {
        c: !common_vendor.unref(coupleStore).isBound,
        n: common_vendor.unref(tempAvatar),
        o: common_vendor.unref(nicknameInput),
        p: common_vendor.o(onNicknameInput),
        q: common_vendor.o(confirmLogin),
        r: common_vendor.unref(isSubmitting)
      }, common_vendor.unref(isSubmitting) ? {} : {}, {
        s: common_vendor.t(common_vendor.unref(isSubmitting) ? "登录中..." : "确认登录"),
        t: !common_vendor.unref(nicknameInput).trim() || common_vendor.unref(isSubmitting) ? 1 : "",
        v: !common_vendor.unref(nicknameInput).trim() || common_vendor.unref(isSubmitting),
        w: common_vendor.o(confirmLogin),
        x: common_vendor.o(($event) => common_vendor.isRef(showNicknameModal) ? showNicknameModal.value = $event : null),
        y: common_vendor.p({
          position: "bottom",
          round: true,
          ["custom-style"]: "padding: 0; padding-bottom: env(safe-area-inset-bottom);",
          ["z-index"]: 2e3,
          modelValue: common_vendor.unref(showNicknameModal)
        }),
        z: common_vendor.gei(_ctx, "")
      });
    };
  }
}));
const MiniProgramPage = /* @__PURE__ */ common_vendor._export_sfc(_sfc_main, [["__scopeId", "data-v-83a5a03c"]]);
wx.createPage(MiniProgramPage);

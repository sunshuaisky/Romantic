"use strict";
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
const api_points = require("../../api/points.js");
const api_task = require("../../api/task.js");
const api_auth = require("../../api/auth.js");
if (!Array) {
  const _easycom_wd_button2 = common_vendor.resolveComponent("wd-button");
  const _component_layout_default_uni = common_vendor.resolveComponent("layout-default-uni");
  const _component_global_ku_root = common_vendor.resolveComponent("global-ku-root");
  (_easycom_wd_button2 + _component_layout_default_uni + _component_global_ku_root)();
}
const _easycom_wd_button = () => "../../node-modules/wot-design-uni/components/wd-button/wd-button.js";
if (!Math) {
  _easycom_wd_button();
}
const _sfc_main = /* @__PURE__ */ common_vendor.defineComponent({
  __name: "me",
  setup(__props) {
    const tokenStore = store_token.useTokenStore();
    const userStore = store_user.useUserStore();
    const coupleStore = store_couple.useCoupleStore();
    const pointsStore = store_points.usePointsStore();
    const taskStats = common_vendor.ref(null);
    const recentRecords = common_vendor.ref([]);
    const loginLoading = common_vendor.ref(false);
    const fetchData = () => __async(this, null, function* () {
      if (!tokenStore.hasLogin || !coupleStore.isBound)
        return;
      try {
        const [stats, records] = yield Promise.all([
          api_task.getTaskStats(),
          api_points.getPointsRecords({ page: 1, pageSize: 5 })
        ]);
        taskStats.value = stats;
        recentRecords.value = records.list;
        yield pointsStore.fetchBalance();
      } catch (e) {
        console.error(e);
      }
    });
    const handleWxLogin = () => __async(this, null, function* () {
      loginLoading.value = true;
      try {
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
        const res = yield api_auth.wxLoginRomantic({ code });
        tokenStore.setTokenInfo({ token: res.token, expiresIn: 7 * 24 * 60 * 60 });
        userStore.setUserInfo({
          userId: res.user.id,
          username: res.user.nickname,
          nickname: res.user.nickname,
          avatar: res.user.avatar
        });
        common_vendor.index.showToast({ title: "登录成功", icon: "success" });
        fetchData();
      } catch (e) {
        console.error("登录失败", e);
        common_vendor.index.showToast({ title: (e == null ? void 0 : e.message) || "登录失败", icon: "none" });
      } finally {
        loginLoading.value = false;
      }
    });
    const handleLogout = () => {
      common_vendor.index.showModal({
        title: "提示",
        content: "确定要退出登录吗？",
        success: (res) => __async(this, null, function* () {
          if (res.confirm) {
            yield tokenStore.logout();
            coupleStore.clearCoupleInfo();
            pointsStore.clearPoints();
            common_vendor.index.switchTab({ url: "/pages/index/index" });
          }
        })
      });
    };
    const handleUnbind = () => {
      common_vendor.index.showModal({
        title: "解除绑定",
        content: "确定要解除情侣关系吗？解绑后数据将被保留，可以重新绑定。",
        success: (res) => __async(this, null, function* () {
          if (res.confirm) {
            try {
              yield coupleStore.unbind();
              common_vendor.index.showToast({ title: "已解绑", icon: "success" });
            } catch (e) {
              console.error(e);
            }
          }
        })
      });
    };
    const sourceLabels = {
      task_reward: "任务奖励",
      gift_exchange: "礼物兑换",
      system_grant: "系统发放",
      manual_adjust: "手动调整"
    };
    const goToExchanges = () => {
      common_vendor.index.navigateTo({ url: "/pages/gift/exchanges" });
    };
    common_vendor.onShow(() => {
      tokenStore.updateNowTime();
      fetchData();
    });
    return (_ctx, _cache) => {
      var _a, _b;
      return common_vendor.e({
        a: !common_vendor.unref(tokenStore).hasLogin
      }, !common_vendor.unref(tokenStore).hasLogin ? {
        b: common_vendor.o(handleWxLogin),
        c: common_vendor.p({
          type: "primary",
          size: "large",
          round: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg"
        })
      } : common_vendor.e({
        d: common_vendor.unref(userStore).userInfo.avatar || "/static/images/default-avatar.png",
        e: common_vendor.unref(coupleStore).isBound
      }, common_vendor.unref(coupleStore).isBound ? {} : {}, {
        f: common_vendor.t(common_vendor.unref(userStore).userInfo.nickname || "微信用户"),
        g: common_vendor.t(common_vendor.unref(pointsStore).balance.balance || 0),
        h: common_vendor.unref(coupleStore).isBound
      }, common_vendor.unref(coupleStore).isBound ? {
        i: common_vendor.t(common_vendor.unref(pointsStore).balance.balance),
        j: common_vendor.t(((_a = common_vendor.unref(taskStats)) == null ? void 0 : _a.completed) || 0),
        k: common_vendor.t(((_b = common_vendor.unref(taskStats)) == null ? void 0 : _b.inProgress) || 0)
      } : {}, {
        l: common_vendor.unref(coupleStore).isBound && common_vendor.unref(recentRecords).length > 0
      }, common_vendor.unref(coupleStore).isBound && common_vendor.unref(recentRecords).length > 0 ? {
        m: common_vendor.f(common_vendor.unref(recentRecords), (record, index, i0) => {
          return {
            a: common_vendor.n(record.type === "earn" ? "i-carbon-arrow-down text-success" : "i-carbon-arrow-up text-danger"),
            b: common_vendor.n(record.type === "earn" ? "bg-success_a_10" : "bg-danger_a_10"),
            c: common_vendor.t(sourceLabels[record.source] || record.source),
            d: common_vendor.t(record.remark),
            e: common_vendor.t(record.type === "earn" ? "+" : "-"),
            f: common_vendor.t(record.amount),
            g: common_vendor.n(record.type === "earn" ? "text-success" : "text-danger"),
            h: record.id,
            i: common_vendor.n(index < common_vendor.unref(recentRecords).length - 1 ? "border-b border-romantic-peach_a_30" : "")
          };
        })
      } : {}, {
        n: common_vendor.unref(coupleStore).isBound
      }, common_vendor.unref(coupleStore).isBound ? {
        o: common_vendor.o(goToExchanges)
      } : {}, {
        p: common_vendor.unref(coupleStore).isBound
      }, common_vendor.unref(coupleStore).isBound ? {
        q: common_vendor.o(handleUnbind)
      } : {}, {
        r: common_vendor.unref(coupleStore).isBound
      }, common_vendor.unref(coupleStore).isBound ? {} : {}, {
        s: common_vendor.o(handleLogout)
      }), {
        t: common_vendor.gei(_ctx, "")
      });
    };
  }
});
wx.createPage(_sfc_main);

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
const api_task = require("../../api/task.js");
const store_couple = require("../../store/couple.js");
const store_token = require("../../store/token.js");
const store_user = require("../../store/user.js");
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
  __name: "task",
  setup(__props) {
    const coupleStore = store_couple.useCoupleStore();
    const tokenStore = store_token.useTokenStore();
    const userStore = store_user.useUserStore();
    const activeTab = common_vendor.ref("all");
    const taskList = common_vendor.ref([]);
    const loading = common_vendor.ref(false);
    const page = common_vendor.ref(1);
    const finished = common_vendor.ref(false);
    const loginLoading = common_vendor.ref(false);
    const statusLabels = {
      pending: "待接受",
      accepted: "已接受",
      in_progress: "进行中",
      completed: "待确认",
      confirmed: "已完成",
      rejected: "已拒绝",
      cancelled: "已取消"
    };
    const statusColors = {
      pending: "bg-warning_a_10 text-warning",
      accepted: "bg-blue-500_a_10 text-blue-500",
      in_progress: "bg-purple-500_a_10 text-purple-500",
      completed: "bg-accent_a_10 text-accent",
      confirmed: "bg-success_a_10 text-success",
      rejected: "bg-danger_a_10 text-danger",
      cancelled: "bg-gray-200 text-gray-400"
    };
    const fetchTasks = (isRefresh = false) => __async(this, null, function* () {
      if (!coupleStore.isBound)
        return;
      if (isRefresh) {
        page.value = 1;
        finished.value = false;
      }
      loading.value = true;
      try {
        const query = { page: page.value, pageSize: 10 };
        if (activeTab.value === "mine")
          query.role = "assignee";
        else if (activeTab.value === "created")
          query.role = "creator";
        const res = yield api_task.getTaskList(query);
        if (isRefresh) {
          taskList.value = res.list;
        } else {
          taskList.value.push(...res.list);
        }
        if (taskList.value.length >= res.total) {
          finished.value = true;
        }
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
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
      } catch (e) {
        console.error("登录失败", e);
        common_vendor.index.showToast({ title: (e == null ? void 0 : e.message) || "登录失败", icon: "none" });
      } finally {
        loginLoading.value = false;
      }
    });
    const switchTab = (tab) => {
      activeTab.value = tab;
      fetchTasks(true);
    };
    const handleAction = (task, action) => __async(this, null, function* () {
      try {
        const actionMap = {
          accept: api_task.acceptTask,
          start: api_task.startTask,
          complete: api_task.completeTask,
          confirm: api_task.confirmTask,
          reject: api_task.rejectTask,
          cancel: api_task.cancelTask
        };
        const fn = actionMap[action];
        if (fn) {
          yield fn(task.id);
          common_vendor.index.showToast({ title: "操作成功", icon: "success" });
          fetchTasks(true);
        }
      } catch (e) {
        console.error(e);
      }
    });
    const goCreate = () => {
      common_vendor.index.navigateTo({ url: "/pages/task/create" });
    };
    const goDetail = (id) => {
      common_vendor.index.navigateTo({ url: `/pages/task/detail?id=${id}` });
    };
    const goToBind = () => {
      common_vendor.index.navigateTo({ url: "/pages/couple/bind" });
    };
    common_vendor.onShow(() => {
      tokenStore.updateNowTime();
      fetchTasks(true);
    });
    return (_ctx, _cache) => {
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
      } : !common_vendor.unref(coupleStore).isBound ? {
        e: common_vendor.o(goToBind),
        f: common_vendor.p({
          type: "primary",
          size: "large",
          round: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg"
        })
      } : common_vendor.e({
        g: common_vendor.f([{
          key: "all",
          label: "全部",
          icon: "i-carbon-list"
        }, {
          key: "mine",
          label: "我执行的",
          icon: "i-carbon-task"
        }, {
          key: "created",
          label: "我创建的",
          icon: "i-carbon-star"
        }], (tab, k0, i0) => {
          return {
            a: common_vendor.n(tab.icon),
            b: common_vendor.t(tab.label),
            c: tab.key,
            d: common_vendor.n(common_vendor.unref(activeTab) === tab.key ? "bg-white text-primary font-bold shadow-sm" : "text-text-muted active_a_bg-white_a_50"),
            e: common_vendor.o(($event) => switchTab(tab.key), tab.key)
          };
        }),
        h: common_vendor.f(common_vendor.unref(taskList), (task, k0, i0) => {
          return common_vendor.e({
            a: common_vendor.n(task.status === "confirmed" ? "bg-success" : task.status === "in_progress" ? "bg-purple-500" : "bg-primary"),
            b: common_vendor.t(task.title),
            c: common_vendor.t(statusLabels[task.status]),
            d: common_vendor.n(statusColors[task.status]),
            e: task.description
          }, task.description ? {
            f: common_vendor.t(task.description)
          } : {}, {
            g: common_vendor.t(task.points),
            h: task.deadline
          }, task.deadline ? {
            i: common_vendor.t(new Date(task.deadline).toLocaleDateString())
          } : {}, {
            j: task.status === "pending" && task.assigneeId === String(common_vendor.unref(userStore).userInfo.userId)
          }, task.status === "pending" && task.assigneeId === String(common_vendor.unref(userStore).userInfo.userId) ? {
            k: common_vendor.o(($event) => handleAction(task, "accept"), task.id),
            l: "f62eec54-4-" + i0 + ",f62eec54-1",
            m: common_vendor.p({
              size: "small",
              ["custom-class"]: "_a_bg-primary _a_text-white _a_rounded-full _a_px-4"
            })
          } : {}, {
            n: task.status === "accepted" && task.assigneeId === String(common_vendor.unref(userStore).userInfo.userId)
          }, task.status === "accepted" && task.assigneeId === String(common_vendor.unref(userStore).userInfo.userId) ? {
            o: common_vendor.o(($event) => handleAction(task, "start"), task.id),
            p: "f62eec54-5-" + i0 + ",f62eec54-1",
            q: common_vendor.p({
              size: "small",
              ["custom-class"]: "_a_bg-blue-500 _a_text-white _a_rounded-full _a_px-4"
            })
          } : {}, {
            r: task.status === "in_progress" && task.assigneeId === String(common_vendor.unref(userStore).userInfo.userId)
          }, task.status === "in_progress" && task.assigneeId === String(common_vendor.unref(userStore).userInfo.userId) ? {
            s: common_vendor.o(($event) => handleAction(task, "complete"), task.id),
            t: "f62eec54-6-" + i0 + ",f62eec54-1",
            v: common_vendor.p({
              size: "small",
              ["custom-class"]: "_a_bg-success _a_text-white _a_rounded-full _a_px-4"
            })
          } : {}, {
            w: task.status === "completed" && task.creatorId === String(common_vendor.unref(userStore).userInfo.userId)
          }, task.status === "completed" && task.creatorId === String(common_vendor.unref(userStore).userInfo.userId) ? {
            x: common_vendor.o(($event) => handleAction(task, "confirm"), task.id),
            y: "f62eec54-7-" + i0 + ",f62eec54-1",
            z: common_vendor.p({
              size: "small",
              ["custom-class"]: "_a_bg-primary _a_text-white _a_rounded-full _a_px-3"
            })
          } : {}, {
            A: task.status === "completed" && task.creatorId === String(common_vendor.unref(userStore).userInfo.userId)
          }, task.status === "completed" && task.creatorId === String(common_vendor.unref(userStore).userInfo.userId) ? {
            B: common_vendor.o(($event) => handleAction(task, "reject"), task.id),
            C: "f62eec54-8-" + i0 + ",f62eec54-1",
            D: common_vendor.p({
              size: "small",
              ["custom-class"]: "_a_bg-danger _a_text-white _a_rounded-full _a_px-3"
            })
          } : {}, {
            E: common_vendor.o(() => {
            }, task.id),
            F: task.id,
            G: common_vendor.o(($event) => goDetail(task.id), task.id)
          });
        }),
        i: !common_vendor.unref(loading) && common_vendor.unref(taskList).length === 0
      }, !common_vendor.unref(loading) && common_vendor.unref(taskList).length === 0 ? {} : {}, {
        j: common_vendor.o(goCreate)
      }), {
        d: !common_vendor.unref(coupleStore).isBound,
        k: common_vendor.gei(_ctx, "")
      });
    };
  }
});
wx.createPage(_sfc_main);

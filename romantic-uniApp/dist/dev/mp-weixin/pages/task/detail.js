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
const store_user = require("../../store/user.js");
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
  __name: "detail",
  setup(__props) {
    const userStore = store_user.useUserStore();
    const task = common_vendor.ref(null);
    const loading = common_vendor.ref(false);
    const isAssignee = common_vendor.computed(() => {
      var _a;
      return ((_a = task.value) == null ? void 0 : _a.assigneeId) === String(userStore.userInfo.userId);
    });
    const isCreator = common_vendor.computed(() => {
      var _a;
      return ((_a = task.value) == null ? void 0 : _a.creatorId) === String(userStore.userInfo.userId);
    });
    const roleLabel = common_vendor.computed(() => {
      if (isCreator.value)
        return "我创建的";
      if (isAssignee.value)
        return "我执行的";
      return "";
    });
    const statusLabels = {
      pending: "待接受",
      accepted: "已接受",
      in_progress: "进行中",
      completed: "待确认",
      confirmed: "已完成",
      rejected: "已拒绝",
      cancelled: "已取消"
    };
    const statusTheme = {
      pending: { color: "text-amber-600", bg: "bg-amber-50", border: "border-amber-200" },
      accepted: { color: "text-blue-600", bg: "bg-blue-50", border: "border-blue-200" },
      in_progress: { color: "text-purple-600", bg: "bg-purple-50", border: "border-purple-200" },
      completed: { color: "text-orange-600", bg: "bg-orange-50", border: "border-orange-200" },
      confirmed: { color: "text-emerald-600", bg: "bg-emerald-50", border: "border-emerald-200" },
      rejected: { color: "text-red-600", bg: "bg-red-50", border: "border-red-200" },
      cancelled: { color: "text-gray-500", bg: "bg-gray-50", border: "border-gray-200" }
    };
    const statusIcons = {
      pending: "i-carbon-time",
      accepted: "i-carbon-checkmark",
      in_progress: "i-carbon-arrow-up",
      completed: "i-carbon-star",
      confirmed: "i-carbon-trophy",
      rejected: "i-carbon-close",
      cancelled: "i-carbon-close"
    };
    const categoryLabels = {
      housework: { label: "家务", icon: "i-carbon-home" },
      romance: { label: "浪漫", icon: "i-carbon-favorite-filled" },
      health: { label: "健康", icon: "i-carbon-trophy" },
      learning: { label: "学习", icon: "i-carbon-chart-line" },
      custom: { label: "自定义", icon: "i-carbon-star" }
    };
    const progressSteps = common_vendor.computed(() => {
      if (!task.value)
        return [];
      const steps = [
        { key: "pending", label: "已发布", done: true },
        { key: "accepted", label: "已接受", done: ["accepted", "in_progress", "completed", "confirmed"].includes(task.value.status) },
        { key: "in_progress", label: "执行中", done: ["in_progress", "completed", "confirmed"].includes(task.value.status) },
        { key: "completed", label: "已完成", done: ["completed", "confirmed"].includes(task.value.status) },
        { key: "confirmed", label: "已确认", done: task.value.status === "confirmed" }
      ];
      return steps;
    });
    const showProgress = common_vendor.computed(() => {
      if (!task.value)
        return false;
      return !["rejected", "cancelled"].includes(task.value.status);
    });
    const fetchDetail = (id) => __async(this, null, function* () {
      loading.value = true;
      try {
        task.value = yield api_task.getTaskDetail(id);
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    });
    const handleAction = (action) => __async(this, null, function* () {
      if (!task.value)
        return;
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
          yield fn(task.value.id);
          common_vendor.index.showToast({ title: "操作成功", icon: "success" });
          fetchDetail(task.value.id);
        }
      } catch (e) {
        console.error(e);
      }
    });
    common_vendor.onLoad((options) => {
      if (options == null ? void 0 : options.id) {
        fetchDetail(options.id);
      }
    });
    return (_ctx, _cache) => {
      var _a, _b;
      return common_vendor.e({
        a: common_vendor.unref(task)
      }, common_vendor.unref(task) ? common_vendor.e({
        b: common_vendor.n(statusIcons[common_vendor.unref(task).status]),
        c: common_vendor.n(statusTheme[common_vendor.unref(task).status].color),
        d: common_vendor.t(statusLabels[common_vendor.unref(task).status]),
        e: common_vendor.n(statusTheme[common_vendor.unref(task).status].color),
        f: common_vendor.n(statusTheme[common_vendor.unref(task).status].bg),
        g: common_vendor.n(statusTheme[common_vendor.unref(task).status].border),
        h: common_vendor.unref(roleLabel)
      }, common_vendor.unref(roleLabel) ? {
        i: common_vendor.t(common_vendor.unref(roleLabel))
      } : {}, {
        j: common_vendor.t(common_vendor.unref(task).title),
        k: common_vendor.unref(task).description
      }, common_vendor.unref(task).description ? {
        l: common_vendor.t(common_vendor.unref(task).description)
      } : {}, {
        m: common_vendor.t(common_vendor.unref(task).points),
        n: common_vendor.n((_a = categoryLabels[common_vendor.unref(task).category]) == null ? void 0 : _a.icon),
        o: common_vendor.t(((_b = categoryLabels[common_vendor.unref(task).category]) == null ? void 0 : _b.label) || common_vendor.unref(task).category),
        p: common_vendor.unref(showProgress)
      }, common_vendor.unref(showProgress) ? {
        q: common_vendor.f(common_vendor.unref(progressSteps), (step, idx, i0) => {
          return common_vendor.e({
            a: step.done
          }, step.done ? {} : {
            b: common_vendor.t(idx + 1)
          }, {
            c: common_vendor.n(step.done ? "bg-primary text-white" : "bg-gray-100 text-gray-400"),
            d: idx < common_vendor.unref(progressSteps).length - 1
          }, idx < common_vendor.unref(progressSteps).length - 1 ? {
            e: common_vendor.n(step.done ? "bg-primary" : "bg-gray-100")
          } : {}, {
            f: step.key,
            g: common_vendor.n(idx < common_vendor.unref(progressSteps).length - 1 ? "flex-1" : "")
          });
        }),
        r: common_vendor.f(common_vendor.unref(progressSteps), (step, idx, i0) => {
          return {
            a: common_vendor.t(step.label),
            b: common_vendor.n(step.done ? "text-primary font-medium" : "text-gray-300"),
            c: step.key,
            d: common_vendor.n(idx < common_vendor.unref(progressSteps).length - 1 ? "flex-1" : "")
          };
        })
      } : {}, {
        s: common_vendor.t(new Date(common_vendor.unref(task).createdAt).toLocaleDateString()),
        t: common_vendor.unref(task).deadline
      }, common_vendor.unref(task).deadline ? {
        v: common_vendor.t(new Date(common_vendor.unref(task).deadline).toLocaleDateString())
      } : {}, {
        w: common_vendor.unref(task).completedAt
      }, common_vendor.unref(task).completedAt ? {
        x: common_vendor.t(new Date(common_vendor.unref(task).completedAt).toLocaleDateString())
      } : {}, {
        y: common_vendor.unref(task).status === "pending" && common_vendor.unref(isAssignee)
      }, common_vendor.unref(task).status === "pending" && common_vendor.unref(isAssignee) ? {
        z: common_vendor.o(($event) => handleAction("accept")),
        A: common_vendor.p({
          type: "primary",
          size: "large",
          block: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_mt-2 _a_rounded-lg"
        })
      } : {}, {
        B: common_vendor.unref(task).status === "accepted" && common_vendor.unref(isAssignee)
      }, common_vendor.unref(task).status === "accepted" && common_vendor.unref(isAssignee) ? {
        C: common_vendor.o(($event) => handleAction("start")),
        D: common_vendor.p({
          type: "primary",
          size: "large",
          block: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_mt-2 _a_rounded-lg"
        })
      } : {}, {
        E: common_vendor.unref(task).status === "in_progress" && common_vendor.unref(isAssignee)
      }, common_vendor.unref(task).status === "in_progress" && common_vendor.unref(isAssignee) ? {
        F: common_vendor.o(($event) => handleAction("complete")),
        G: common_vendor.p({
          type: "primary",
          size: "large",
          block: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_mt-2 _a_rounded-lg"
        })
      } : {}, {
        H: common_vendor.unref(task).status === "completed" && common_vendor.unref(isCreator)
      }, common_vendor.unref(task).status === "completed" && common_vendor.unref(isCreator) ? {
        I: common_vendor.o(($event) => handleAction("confirm")),
        J: common_vendor.p({
          type: "primary",
          size: "large",
          block: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_mt-2 _a_rounded-lg"
        })
      } : {}, {
        K: common_vendor.unref(task).status === "completed" && common_vendor.unref(isCreator)
      }, common_vendor.unref(task).status === "completed" && common_vendor.unref(isCreator) ? {
        L: common_vendor.o(($event) => handleAction("reject")),
        M: common_vendor.p({
          size: "large",
          block: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_mt-2 _a_rounded-lg"
        })
      } : {}, {
        N: ["pending", "accepted", "in_progress"].includes(common_vendor.unref(task).status) && common_vendor.unref(isCreator)
      }, ["pending", "accepted", "in_progress"].includes(common_vendor.unref(task).status) && common_vendor.unref(isCreator) ? {
        O: common_vendor.o(($event) => handleAction("cancel")),
        P: common_vendor.p({
          size: "large",
          block: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_mt-2 _a_rounded-lg"
        })
      } : {}) : {}, {
        Q: common_vendor.gei(_ctx, "")
      });
    };
  }
});
wx.createPage(_sfc_main);

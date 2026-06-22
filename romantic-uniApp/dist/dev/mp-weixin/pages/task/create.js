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
if (!Array) {
  const _easycom_wd_input2 = common_vendor.resolveComponent("wd-input");
  const _easycom_wd_textarea2 = common_vendor.resolveComponent("wd-textarea");
  const _easycom_wd_slider2 = common_vendor.resolveComponent("wd-slider");
  const _easycom_wd_button2 = common_vendor.resolveComponent("wd-button");
  const _component_layout_default_uni = common_vendor.resolveComponent("layout-default-uni");
  const _component_global_ku_root = common_vendor.resolveComponent("global-ku-root");
  (_easycom_wd_input2 + _easycom_wd_textarea2 + _easycom_wd_slider2 + _easycom_wd_button2 + _component_layout_default_uni + _component_global_ku_root)();
}
const _easycom_wd_input = () => "../../node-modules/wot-design-uni/components/wd-input/wd-input.js";
const _easycom_wd_textarea = () => "../../node-modules/wot-design-uni/components/wd-textarea/wd-textarea.js";
const _easycom_wd_slider = () => "../../node-modules/wot-design-uni/components/wd-slider/wd-slider.js";
const _easycom_wd_button = () => "../../node-modules/wot-design-uni/components/wd-button/wd-button.js";
if (!Math) {
  (_easycom_wd_input + _easycom_wd_textarea + _easycom_wd_slider + _easycom_wd_button)();
}
const _sfc_main = /* @__PURE__ */ common_vendor.defineComponent({
  __name: "create",
  setup(__props) {
    const coupleStore = store_couple.useCoupleStore();
    const form = common_vendor.ref({
      title: "",
      description: "",
      category: "custom",
      points: 10,
      deadline: ""
    });
    const loading = common_vendor.ref(false);
    const categories = [
      { value: "housework", label: "家务", icon: "i-carbon-home" },
      { value: "romance", label: "浪漫", icon: "i-carbon-favorite-filled" },
      { value: "health", label: "健康", icon: "i-carbon-trophy" },
      { value: "learning", label: "学习", icon: "i-carbon-chart-line" },
      { value: "custom", label: "自定义", icon: "i-carbon-star" }
    ];
    const handleSubmit = () => __async(this, null, function* () {
      if (!form.value.title.trim()) {
        common_vendor.index.showToast({ title: "请输入任务标题", icon: "none" });
        return;
      }
      loading.value = true;
      try {
        yield api_task.createTask({
          title: form.value.title,
          description: form.value.description || void 0,
          category: form.value.category,
          points: form.value.points,
          assigneeId: coupleStore.partnerId,
          deadline: form.value.deadline || void 0
        });
        common_vendor.index.showToast({ title: "创建成功", icon: "success" });
        setTimeout(() => {
          common_vendor.index.navigateBack();
        }, 1500);
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    });
    return (_ctx, _cache) => {
      return {
        a: common_vendor.o(($event) => common_vendor.unref(form).title = $event),
        b: common_vendor.p({
          label: "任务标题",
          placeholder: "请输入任务标题",
          maxlength: 100,
          clearable: true,
          modelValue: common_vendor.unref(form).title
        }),
        c: common_vendor.o(($event) => common_vendor.unref(form).description = $event),
        d: common_vendor.p({
          label: "任务描述",
          placeholder: "请输入任务描述（选填）",
          maxlength: 500,
          modelValue: common_vendor.unref(form).description
        }),
        e: common_vendor.f(categories, (cat, k0, i0) => {
          return {
            a: common_vendor.n(cat.icon),
            b: common_vendor.t(cat.label),
            c: cat.value,
            d: common_vendor.n(common_vendor.unref(form).category === cat.value ? "bg-primary text-white shadow-sm" : "bg-romantic-peach_a_40 text-text-muted active_a_bg-romantic-peach_a_70"),
            e: common_vendor.o(($event) => common_vendor.unref(form).category = cat.value, cat.value)
          };
        }),
        f: common_vendor.t(common_vendor.unref(form).points),
        g: common_vendor.o(($event) => common_vendor.unref(form).points = $event),
        h: common_vendor.p({
          min: 1,
          max: 100,
          step: 1,
          modelValue: common_vendor.unref(form).points
        }),
        i: common_vendor.o(handleSubmit),
        j: common_vendor.p({
          type: "primary",
          size: "large",
          block: true,
          loading: common_vendor.unref(loading),
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_mt-2 _a_rounded-lg"
        }),
        k: common_vendor.gei(_ctx, "")
      };
    };
  }
});
wx.createPage(_sfc_main);

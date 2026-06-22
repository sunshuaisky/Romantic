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
const api_gift = require("../../api/gift.js");
if (!Array) {
  const _easycom_wd_input2 = common_vendor.resolveComponent("wd-input");
  const _easycom_wd_textarea2 = common_vendor.resolveComponent("wd-textarea");
  const _easycom_wd_button2 = common_vendor.resolveComponent("wd-button");
  const _component_layout_default_uni = common_vendor.resolveComponent("layout-default-uni");
  const _component_global_ku_root = common_vendor.resolveComponent("global-ku-root");
  (_easycom_wd_input2 + _easycom_wd_textarea2 + _easycom_wd_button2 + _component_layout_default_uni + _component_global_ku_root)();
}
const _easycom_wd_input = () => "../../node-modules/wot-design-uni/components/wd-input/wd-input.js";
const _easycom_wd_textarea = () => "../../node-modules/wot-design-uni/components/wd-textarea/wd-textarea.js";
const _easycom_wd_button = () => "../../node-modules/wot-design-uni/components/wd-button/wd-button.js";
if (!Math) {
  (_easycom_wd_input + _easycom_wd_textarea + _easycom_wd_button)();
}
const _sfc_main = /* @__PURE__ */ common_vendor.defineComponent({
  __name: "create",
  setup(__props) {
    const form = common_vendor.ref({
      name: "",
      description: ""
    });
    const loading = common_vendor.ref(false);
    const handleSubmit = () => __async(this, null, function* () {
      if (!form.value.name.trim()) {
        common_vendor.index.showToast({ title: "请输入礼物名称", icon: "none" });
        return;
      }
      loading.value = true;
      try {
        yield api_gift.createGift({
          name: form.value.name,
          description: form.value.description || void 0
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
        a: common_vendor.o(($event) => common_vendor.unref(form).name = $event),
        b: common_vendor.p({
          label: "礼物名称",
          placeholder: "请输入礼物名称",
          maxlength: 100,
          clearable: true,
          modelValue: common_vendor.unref(form).name
        }),
        c: common_vendor.o(($event) => common_vendor.unref(form).description = $event),
        d: common_vendor.p({
          label: "详细描述",
          placeholder: "描述礼物的详细信息（选填）",
          maxlength: 500,
          modelValue: common_vendor.unref(form).description
        }),
        e: common_vendor.o(handleSubmit),
        f: common_vendor.p({
          type: "primary",
          size: "large",
          block: true,
          loading: common_vendor.unref(loading),
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_mt-2 _a_rounded-lg"
        }),
        g: common_vendor.gei(_ctx, "")
      };
    };
  }
});
wx.createPage(_sfc_main);

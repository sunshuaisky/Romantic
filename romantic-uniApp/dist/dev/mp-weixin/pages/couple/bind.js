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
const _sfc_defineComponent = common_vendor.defineComponent({
  __name: "bind",
  setup(__props) {
    const coupleStore = store_couple.useCoupleStore();
    const userStore = store_user.useUserStore();
    const activeTab = common_vendor.ref("invite");
    const inviteCode = common_vendor.ref("");
    const inviteExpiresAt = common_vendor.ref("");
    const qrCodeUrl = common_vendor.ref("");
    const loading = common_vendor.ref(false);
    const codeDigits = common_vendor.ref(["", "", "", "", "", ""]);
    const inputCode = common_vendor.computed(() => codeDigits.value.join(""));
    common_vendor.onLoad((query) => {
      if (query == null ? void 0 : query.code) {
        activeTab.value = "bind";
        const code = String(query.code).toUpperCase().slice(0, 6);
        code.split("").forEach((char, i) => {
          if (i < 6)
            codeDigits.value[i] = char;
        });
      }
    });
    const handleDigitInput = (index, value) => {
      const char = value.replace(/[^a-zA-Z0-9]/g, "").toUpperCase().slice(-1);
      codeDigits.value[index] = char;
      if (char && index < 5) {
        common_vendor.nextTick$1(() => {
          const nextInput = document.querySelector(`#code-input-${index + 1}`);
          nextInput == null ? void 0 : nextInput.focus();
        });
      }
    };
    const handleKeydown = (index, e) => {
      if (e.key === "Backspace" && !codeDigits.value[index] && index > 0) {
        common_vendor.nextTick$1(() => {
          const prevInput = document.querySelector(`#code-input-${index - 1}`);
          prevInput == null ? void 0 : prevInput.focus();
        });
      }
    };
    const handlePaste = (e) => {
      var _a, _b;
      e.preventDefault();
      const pasteData = (_b = (_a = e.clipboardData) == null ? void 0 : _a.getData("text")) == null ? void 0 : _b.replace(/[^a-zA-Z0-9]/g, "").toUpperCase().slice(0, 6);
      if (pasteData) {
        pasteData.split("").forEach((char, i) => {
          if (i < 6)
            codeDigits.value[i] = char;
        });
      }
    };
    const handleGenerateInvite = () => __async(this, null, function* () {
      loading.value = true;
      try {
        const res = yield coupleStore.generateInvite();
        inviteCode.value = res.inviteCode;
        inviteExpiresAt.value = res.expiresAt;
        generateQRCode(res.inviteCode);
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    });
    const generateQRCode = (code) => {
      qrCodeUrl.value = "mp-share";
    };
    const handleCopy = () => {
      if (!inviteCode.value)
        return;
      common_vendor.index.setClipboardData({
        data: inviteCode.value,
        success: () => {
          common_vendor.index.showToast({ title: "已复制", icon: "success" });
        }
      });
    };
    const handleBind = () => __async(this, null, function* () {
      if (!inputCode.value || inputCode.value.length !== 6) {
        common_vendor.index.showToast({ title: "请输入6位邀请码", icon: "none" });
        return;
      }
      loading.value = true;
      try {
        yield coupleStore.bind(inputCode.value);
        common_vendor.index.showToast({ title: "绑定成功", icon: "success" });
        setTimeout(() => {
          common_vendor.index.switchTab({ url: "/pages/index/index" });
        }, 1500);
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    });
    const formattedExpires = common_vendor.computed(() => {
      if (!inviteExpiresAt.value)
        return "";
      const date = new Date(inviteExpiresAt.value);
      return `${date.getMonth() + 1}月${date.getDate()}日 ${date.getHours()}:${String(date.getMinutes()).padStart(2, "0")}`;
    });
    common_vendor.onShareAppMessage(() => {
      var _a;
      return {
        title: `${((_a = userStore.userInfo) == null ? void 0 : _a.nickname) || "我"}邀请你成为情侣`,
        path: `/pages/couple/bind?code=${inviteCode.value}`
      };
    });
    return (_ctx, _cache) => {
      return common_vendor.e({
        a: common_vendor.n(common_vendor.unref(activeTab) === "invite" ? "bg-primary text-white font-bold shadow-md" : "text-text-muted"),
        b: common_vendor.o(($event) => activeTab.value = "invite"),
        c: common_vendor.n(common_vendor.unref(activeTab) === "bind" ? "bg-primary text-white font-bold shadow-md" : "text-text-muted"),
        d: common_vendor.o(($event) => activeTab.value = "bind"),
        e: common_vendor.unref(activeTab) === "invite"
      }, common_vendor.unref(activeTab) === "invite" ? common_vendor.e({
        f: common_vendor.unref(inviteCode)
      }, common_vendor.unref(inviteCode) ? {
        g: common_vendor.t(common_vendor.unref(inviteCode)),
        h: common_vendor.o(handleCopy),
        i: common_vendor.t(common_vendor.unref(formattedExpires)),
        j: common_vendor.o(handleCopy)
      } : {
        k: common_vendor.o(handleGenerateInvite),
        l: common_vendor.p({
          type: "primary",
          size: "large",
          round: true,
          loading: common_vendor.unref(loading),
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_shadow-primary_a_30"
        })
      }, {
        m: common_vendor.unref(inviteCode)
      }, common_vendor.unref(inviteCode) ? {
        n: common_vendor.o(handleGenerateInvite),
        o: common_vendor.p({
          type: "primary",
          size: "large",
          round: true,
          loading: common_vendor.unref(loading),
          ["custom-class"]: "_a_bg-white _a_text-primary _a_shadow-md"
        })
      } : {}) : {
        p: common_vendor.f(common_vendor.unref(codeDigits), (digit, index, i0) => {
          return {
            a: `code-input-${index}`,
            b: digit,
            c: common_vendor.o((e) => handleDigitInput(index, e.detail.value), index),
            d: common_vendor.o((e) => handleKeydown(index, e), index),
            e: common_vendor.o((e) => handlePaste(e), index),
            f: index,
            g: digit ? 1 : ""
          };
        }),
        q: common_vendor.o(handleBind),
        r: common_vendor.p({
          type: "primary",
          size: "large",
          round: true,
          block: true,
          loading: common_vendor.unref(loading),
          disabled: common_vendor.unref(inputCode).length !== 6,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_shadow-primary_a_30"
        })
      }, {
        s: common_vendor.gei(_ctx, "")
      });
    };
  }
});
_sfc_defineComponent.__runtimeHooks = 2;
const MiniProgramPage = /* @__PURE__ */ common_vendor._export_sfc(_sfc_defineComponent, [["__scopeId", "data-v-2d9291ee"]]);
wx.createPage(MiniProgramPage);

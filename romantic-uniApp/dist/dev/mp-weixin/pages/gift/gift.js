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
const store_couple = require("../../store/couple.js");
const store_points = require("../../store/points.js");
const store_token = require("../../store/token.js");
const store_user = require("../../store/user.js");
if (!Array) {
  const _easycom_wd_button2 = common_vendor.resolveComponent("wd-button");
  const _easycom_wd_slider2 = common_vendor.resolveComponent("wd-slider");
  const _easycom_wd_popup2 = common_vendor.resolveComponent("wd-popup");
  const _component_layout_default_uni = common_vendor.resolveComponent("layout-default-uni");
  const _component_global_ku_root = common_vendor.resolveComponent("global-ku-root");
  (_easycom_wd_button2 + _easycom_wd_slider2 + _easycom_wd_popup2 + _component_layout_default_uni + _component_global_ku_root)();
}
const _easycom_wd_button = () => "../../node-modules/wot-design-uni/components/wd-button/wd-button.js";
const _easycom_wd_slider = () => "../../node-modules/wot-design-uni/components/wd-slider/wd-slider.js";
const _easycom_wd_popup = () => "../../node-modules/wot-design-uni/components/wd-popup/wd-popup.js";
if (!Math) {
  (_easycom_wd_button + _easycom_wd_slider + _easycom_wd_popup)();
}
const _sfc_main = /* @__PURE__ */ common_vendor.defineComponent({
  __name: "gift",
  setup(__props) {
    const coupleStore = store_couple.useCoupleStore();
    const pointsStore = store_points.usePointsStore();
    const tokenStore = store_token.useTokenStore();
    const userStore = store_user.useUserStore();
    const giftList = common_vendor.ref([]);
    const loading = common_vendor.ref(false);
    const showPriceModal = common_vendor.ref(false);
    const pricingGift = common_vendor.ref(null);
    const priceInput = common_vendor.ref(50);
    const priceLoading = common_vendor.ref(false);
    const myGifts = common_vendor.computed(
      () => giftList.value.filter((g) => {
        var _a;
        return String(g.creatorId) === String((_a = userStore.userInfo) == null ? void 0 : _a.userId);
      })
    );
    const pendingPriceGifts = common_vendor.computed(
      () => giftList.value.filter(
        (g) => {
          var _a;
          return String(g.creatorId) !== String((_a = userStore.userInfo) == null ? void 0 : _a.userId) && (!g.pointsCost || g.pointsCost === 0);
        }
      )
    );
    const exchangeableGifts = common_vendor.computed(
      () => giftList.value.filter(
        (g) => {
          var _a;
          return String(g.creatorId) !== String((_a = userStore.userInfo) == null ? void 0 : _a.userId) && g.pointsCost > 0;
        }
      )
    );
    const fetchGifts = () => __async(this, null, function* () {
      if (!coupleStore.isBound)
        return;
      loading.value = true;
      try {
        const res = yield api_gift.getGiftList({ page: 1, pageSize: 50 });
        giftList.value = res.list;
        yield pointsStore.fetchBalance();
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    });
    const openPriceModal = (gift) => {
      pricingGift.value = gift;
      priceInput.value = 50;
      showPriceModal.value = true;
    };
    const handleSetPrice = () => __async(this, null, function* () {
      if (!pricingGift.value || priceInput.value <= 0)
        return;
      priceLoading.value = true;
      try {
        yield api_gift.setGiftPrice(pricingGift.value.id, { pointsCost: priceInput.value });
        common_vendor.index.showToast({ title: "定价成功", icon: "success" });
        showPriceModal.value = false;
        fetchGifts();
      } catch (e) {
        console.error(e);
      } finally {
        priceLoading.value = false;
      }
    });
    const handleExchange = (gift) => __async(this, null, function* () {
      if (pointsStore.balance.balance < gift.pointsCost) {
        common_vendor.index.showToast({ title: "积分不足", icon: "none" });
        return;
      }
      common_vendor.index.showModal({
        title: "确认兑换",
        content: `确定要花费 ${gift.pointsCost} 积分兑换「${gift.name}」吗？`,
        success: (res) => __async(this, null, function* () {
          if (res.confirm) {
            try {
              yield api_gift.exchangeGift(gift.id);
              common_vendor.index.showToast({ title: "兑换成功，等待对方确认", icon: "success" });
              fetchGifts();
            } catch (e) {
              console.error(e);
            }
          }
        })
      });
    });
    const goCreate = () => {
      common_vendor.index.navigateTo({ url: "/pages/gift/create" });
    };
    const goExchanges = () => {
      common_vendor.index.navigateTo({ url: "/pages/gift/exchanges" });
    };
    const goToBind = () => {
      common_vendor.index.navigateTo({ url: "/pages/couple/bind" });
    };
    common_vendor.onShow(() => {
      tokenStore.updateNowTime();
      fetchGifts();
    });
    return (_ctx, _cache) => {
      var _a;
      return common_vendor.e({
        a: !common_vendor.unref(tokenStore).hasLogin
      }, !common_vendor.unref(tokenStore).hasLogin ? {} : !common_vendor.unref(coupleStore).isBound ? {
        c: common_vendor.o(goToBind),
        d: common_vendor.p({
          type: "primary",
          size: "large",
          round: true,
          ["custom-class"]: "_a_bg-primary _a_shadow-lg"
        })
      } : common_vendor.e({
        e: common_vendor.t(common_vendor.unref(pointsStore).balance.balance),
        f: common_vendor.o(goExchanges),
        g: common_vendor.unref(pendingPriceGifts).length > 0
      }, common_vendor.unref(pendingPriceGifts).length > 0 ? {
        h: common_vendor.f(common_vendor.unref(pendingPriceGifts), (gift, k0, i0) => {
          return common_vendor.e({
            a: common_vendor.t(gift.name),
            b: gift.description
          }, gift.description ? {
            c: common_vendor.t(gift.description)
          } : {}, {
            d: common_vendor.o(($event) => openPriceModal(gift), gift.id),
            e: "104ea694-3-" + i0 + ",104ea694-1",
            f: gift.id
          });
        }),
        i: common_vendor.p({
          size: "small",
          type: "primary"
        })
      } : {}, {
        j: common_vendor.unref(exchangeableGifts).length > 0
      }, common_vendor.unref(exchangeableGifts).length > 0 ? {
        k: common_vendor.f(common_vendor.unref(exchangeableGifts), (gift, k0, i0) => {
          return common_vendor.e({
            a: common_vendor.t(gift.name),
            b: gift.description
          }, gift.description ? {
            c: common_vendor.t(gift.description)
          } : {}, {
            d: common_vendor.t(gift.pointsCost),
            e: common_vendor.n(common_vendor.unref(pointsStore).balance.balance >= gift.pointsCost ? "bg-primary text-white shadow-sm" : "bg-gray-100 text-gray-400"),
            f: common_vendor.o(($event) => handleExchange(gift), gift.id),
            g: gift.id
          });
        })
      } : {}, {
        l: common_vendor.unref(myGifts).length > 0
      }, common_vendor.unref(myGifts).length > 0 ? {
        m: common_vendor.f(common_vendor.unref(myGifts), (gift, k0, i0) => {
          return common_vendor.e({
            a: common_vendor.t(gift.name),
            b: gift.pointsCost > 0
          }, gift.pointsCost > 0 ? {
            c: common_vendor.t(gift.pointsCost)
          } : {}, {
            d: gift.id
          });
        })
      } : {}, {
        n: !common_vendor.unref(loading) && common_vendor.unref(giftList).length === 0
      }, !common_vendor.unref(loading) && common_vendor.unref(giftList).length === 0 ? {} : {}, {
        o: common_vendor.o(goCreate)
      }), {
        b: !common_vendor.unref(coupleStore).isBound,
        p: common_vendor.t((_a = common_vendor.unref(pricingGift)) == null ? void 0 : _a.name),
        q: common_vendor.t(common_vendor.unref(priceInput)),
        r: common_vendor.o(($event) => common_vendor.isRef(priceInput) ? priceInput.value = $event : null),
        s: common_vendor.p({
          min: 10,
          max: 1e3,
          step: 10,
          modelValue: common_vendor.unref(priceInput)
        }),
        t: common_vendor.o(handleSetPrice),
        v: common_vendor.p({
          type: "primary",
          size: "large",
          round: true,
          block: true,
          loading: common_vendor.unref(priceLoading),
          ["custom-class"]: "_a_bg-primary _a_shadow-lg _a_shadow-primary_a_30"
        }),
        w: common_vendor.o(($event) => common_vendor.isRef(showPriceModal) ? showPriceModal.value = $event : null),
        x: common_vendor.p({
          position: "bottom",
          round: true,
          ["custom-style"]: "padding: 24px; padding-bottom: calc(24px + env(safe-area-inset-bottom));",
          ["z-index"]: 2e3,
          modelValue: common_vendor.unref(showPriceModal)
        }),
        y: common_vendor.gei(_ctx, "")
      });
    };
  }
});
wx.createPage(_sfc_main);

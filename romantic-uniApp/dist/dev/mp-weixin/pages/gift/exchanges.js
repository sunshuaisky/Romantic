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
  __name: "exchanges",
  setup(__props) {
    const activeTab = common_vendor.ref("my");
    const myExchanges = common_vendor.ref([]);
    const giftExchanges = common_vendor.ref([]);
    const loading = common_vendor.ref(false);
    const statusLabels = {
      pending: "待确认",
      confirmed: "已确认",
      completed: "已完成",
      cancelled: "已取消"
    };
    const statusColors = {
      pending: "text-orange-500",
      confirmed: "text-blue-500",
      completed: "text-green-500",
      cancelled: "text-gray-400"
    };
    const fetchExchanges = () => __async(this, null, function* () {
      loading.value = true;
      try {
        const [myRes, giftRes] = yield Promise.all([
          api_gift.getMyExchanges({ page: 1, pageSize: 50 }),
          api_gift.getGiftExchanges({ page: 1, pageSize: 50 })
        ]);
        myExchanges.value = myRes.list;
        giftExchanges.value = giftRes.list;
      } catch (e) {
        console.error(e);
      } finally {
        loading.value = false;
      }
    });
    const handleConfirm = (exchange) => __async(this, null, function* () {
      common_vendor.index.showModal({
        title: "确认兑换",
        content: `确认「${exchange.giftName}」的兑换请求吗？`,
        success: (res) => __async(this, null, function* () {
          if (res.confirm) {
            try {
              yield api_gift.confirmExchange(exchange.id);
              common_vendor.index.showToast({ title: "已确认", icon: "success" });
              fetchExchanges();
            } catch (e) {
              console.error(e);
            }
          }
        })
      });
    });
    const handleReceive = (exchange) => __async(this, null, function* () {
      common_vendor.index.showModal({
        title: "确认收到",
        content: `确认收到「${exchange.giftName}」吗？`,
        success: (res) => __async(this, null, function* () {
          if (res.confirm) {
            try {
              yield api_gift.receiveExchange(exchange.id);
              common_vendor.index.showToast({ title: "已确认收到", icon: "success" });
              fetchExchanges();
            } catch (e) {
              console.error(e);
            }
          }
        })
      });
    });
    const handleCancel = (exchange) => __async(this, null, function* () {
      common_vendor.index.showModal({
        title: "取消兑换",
        content: `确定取消兑换「${exchange.giftName}」吗？积分将会退还。`,
        success: (res) => __async(this, null, function* () {
          if (res.confirm) {
            try {
              yield api_gift.cancelExchange(exchange.id);
              common_vendor.index.showToast({ title: "已取消", icon: "success" });
              fetchExchanges();
            } catch (e) {
              console.error(e);
            }
          }
        })
      });
    });
    common_vendor.onLoad(() => {
      fetchExchanges();
    });
    return (_ctx, _cache) => {
      return common_vendor.e({
        a: common_vendor.n(common_vendor.unref(activeTab) === "my" ? "bg-primary text-white font-bold shadow-md" : "text-text-muted"),
        b: common_vendor.o(($event) => activeTab.value = "my"),
        c: common_vendor.n(common_vendor.unref(activeTab) === "gift" ? "bg-primary text-white font-bold shadow-md" : "text-text-muted"),
        d: common_vendor.o(($event) => activeTab.value = "gift"),
        e: common_vendor.unref(activeTab) === "my"
      }, common_vendor.unref(activeTab) === "my" ? common_vendor.e({
        f: common_vendor.unref(myExchanges).length === 0 && !common_vendor.unref(loading)
      }, common_vendor.unref(myExchanges).length === 0 && !common_vendor.unref(loading) ? {} : {}, {
        g: common_vendor.f(common_vendor.unref(myExchanges), (exchange, k0, i0) => {
          return common_vendor.e({
            a: common_vendor.t(exchange.giftName),
            b: common_vendor.t(statusLabels[exchange.status]),
            c: common_vendor.n(statusColors[exchange.status]),
            d: common_vendor.t(exchange.pointsCost),
            e: common_vendor.t(new Date(exchange.createdAt).toLocaleDateString()),
            f: exchange.status === "pending"
          }, exchange.status === "pending" ? {} : {}, {
            g: exchange.status === "confirmed"
          }, exchange.status === "confirmed" ? {
            h: common_vendor.o(($event) => handleReceive(exchange), exchange.id),
            i: "901665cc-2-" + i0 + ",901665cc-1",
            j: common_vendor.p({
              size: "small",
              type: "primary",
              block: true
            })
          } : {}, {
            k: exchange.status === "completed"
          }, exchange.status === "completed" ? {} : {}, {
            l: exchange.id
          });
        })
      }) : common_vendor.e({
        h: common_vendor.unref(giftExchanges).length === 0 && !common_vendor.unref(loading)
      }, common_vendor.unref(giftExchanges).length === 0 && !common_vendor.unref(loading) ? {} : {}, {
        i: common_vendor.f(common_vendor.unref(giftExchanges), (exchange, k0, i0) => {
          return common_vendor.e({
            a: common_vendor.t(exchange.giftName),
            b: common_vendor.t(statusLabels[exchange.status]),
            c: common_vendor.n(statusColors[exchange.status]),
            d: common_vendor.t(exchange.pointsCost),
            e: common_vendor.t(new Date(exchange.createdAt).toLocaleDateString()),
            f: exchange.status === "pending"
          }, exchange.status === "pending" ? {
            g: common_vendor.o(($event) => handleConfirm(exchange), exchange.id),
            h: "901665cc-3-" + i0 + ",901665cc-1",
            i: common_vendor.p({
              size: "small",
              type: "primary"
            }),
            j: common_vendor.o(($event) => handleCancel(exchange), exchange.id),
            k: "901665cc-4-" + i0 + ",901665cc-1",
            l: common_vendor.p({
              size: "small",
              type: "text"
            })
          } : {}, {
            m: exchange.status === "confirmed"
          }, exchange.status === "confirmed" ? {} : {}, {
            n: exchange.status === "completed"
          }, exchange.status === "completed" ? {} : {}, {
            o: exchange.id
          });
        })
      }), {
        j: common_vendor.gei(_ctx, "")
      });
    };
  }
});
wx.createPage(_sfc_main);

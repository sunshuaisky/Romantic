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
const common_vendor = require("../common/vendor.js");
const api_couple = require("../api/couple.js");
const useCoupleStore = common_vendor.defineStore(
  "couple",
  () => {
    const coupleInfo = common_vendor.ref(null);
    const isBound = common_vendor.computed(() => !!coupleInfo.value);
    const partnerId = common_vendor.computed(() => {
      var _a;
      return ((_a = coupleInfo.value) == null ? void 0 : _a.partnerId) || "";
    });
    const coupleId = common_vendor.computed(() => {
      var _a;
      return ((_a = coupleInfo.value) == null ? void 0 : _a.coupleId) || "";
    });
    const fetchCoupleInfo = () => __async(exports, null, function* () {
      const res = yield api_couple.getCoupleInfo();
      coupleInfo.value = res;
      return res;
    });
    const generateInvite = () => __async(exports, null, function* () {
      const res = yield api_couple.generateInvite();
      return res;
    });
    const bind = (inviteCode) => __async(exports, null, function* () {
      const res = yield api_couple.bindCouple(inviteCode);
      coupleInfo.value = res;
      return res;
    });
    const unbind = () => __async(exports, null, function* () {
      yield api_couple.unbindCouple();
      coupleInfo.value = null;
    });
    const updateAnniversary = (anniversary) => __async(exports, null, function* () {
      const res = yield api_couple.updateCoupleInfo({ anniversary });
      if (coupleInfo.value) {
        coupleInfo.value.anniversary = res.anniversary;
      }
      return res;
    });
    const clearCoupleInfo = () => {
      coupleInfo.value = null;
    };
    return {
      coupleInfo,
      isBound,
      partnerId,
      coupleId,
      fetchCoupleInfo,
      generateInvite,
      bind,
      unbind,
      updateAnniversary,
      clearCoupleInfo
    };
  },
  {
    persist: true
  }
);
exports.useCoupleStore = useCoupleStore;

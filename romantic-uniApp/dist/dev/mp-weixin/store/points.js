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
const api_points = require("../api/points.js");
const usePointsStore = common_vendor.defineStore(
  "points",
  () => {
    const balance = common_vendor.ref({
      balance: 0,
      totalEarned: 0,
      totalSpent: 0
    });
    const fetchBalance = () => __async(exports, null, function* () {
      const res = yield api_points.getPointsBalance();
      balance.value = res;
      return res;
    });
    const fetchRanking = () => __async(exports, null, function* () {
      return api_points.getPointsRanking();
    });
    const clearPoints = () => {
      balance.value = { balance: 0, totalEarned: 0, totalSpent: 0 };
    };
    return {
      balance,
      fetchBalance,
      fetchRanking,
      clearPoints
    };
  },
  {
    persist: true
  }
);
exports.usePointsStore = usePointsStore;

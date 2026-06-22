"use strict";
const http_http = require("../http/http.js");
function createGift(data) {
  return http_http.http.post("/gift", data);
}
function setGiftPrice(giftId, data) {
  return http_http.http.patch(`/gift/${giftId}/price`, data);
}
function getGiftList(query) {
  return http_http.http.get("/gift", query);
}
function exchangeGift(giftId) {
  return http_http.http.post(`/gift/${giftId}/exchange`);
}
function getMyExchanges(query) {
  return http_http.http.get("/gift/exchanges/my", query);
}
function getGiftExchanges(query) {
  return http_http.http.get("/gift/exchanges/gift", query);
}
function confirmExchange(exchangeId) {
  return http_http.http.patch(`/gift/exchange/${exchangeId}/confirm`);
}
function receiveExchange(exchangeId) {
  return http_http.http.patch(`/gift/exchange/${exchangeId}/receive`);
}
function cancelExchange(exchangeId) {
  return http_http.http.patch(`/gift/exchange/${exchangeId}/cancel`);
}
exports.cancelExchange = cancelExchange;
exports.confirmExchange = confirmExchange;
exports.createGift = createGift;
exports.exchangeGift = exchangeGift;
exports.getGiftExchanges = getGiftExchanges;
exports.getGiftList = getGiftList;
exports.getMyExchanges = getMyExchanges;
exports.receiveExchange = receiveExchange;
exports.setGiftPrice = setGiftPrice;

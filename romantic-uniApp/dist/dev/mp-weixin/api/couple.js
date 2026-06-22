"use strict";
const http_http = require("../http/http.js");
function generateInvite() {
  return http_http.http.post("/couple/invite");
}
function bindCouple(inviteCode) {
  return http_http.http.post("/couple/bind", { inviteCode });
}
function unbindCouple() {
  return http_http.http.delete("/couple/unbind");
}
function getCoupleInfo() {
  return http_http.http.get("/couple/info");
}
function updateCoupleInfo(data) {
  return http_http.http.put("/couple/info", data);
}
exports.bindCouple = bindCouple;
exports.generateInvite = generateInvite;
exports.getCoupleInfo = getCoupleInfo;
exports.unbindCouple = unbindCouple;
exports.updateCoupleInfo = updateCoupleInfo;

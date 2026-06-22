"use strict";
const http_http = require("../http/http.js");
function getPointsBalance() {
  return http_http.http.get("/points/balance");
}
function getPointsRecords(query) {
  return http_http.http.get("/points/records", query);
}
function getPointsRanking() {
  return http_http.http.get("/points/ranking");
}
exports.getPointsBalance = getPointsBalance;
exports.getPointsRanking = getPointsRanking;
exports.getPointsRecords = getPointsRecords;

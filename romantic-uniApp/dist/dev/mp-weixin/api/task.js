"use strict";
const http_http = require("../http/http.js");
function createTask(data) {
  return http_http.http.post("/task", data);
}
function getTaskList(query) {
  return http_http.http.get("/task", query);
}
function getTaskDetail(id) {
  return http_http.http.get(`/task/${id}`);
}
function getTaskStats() {
  return http_http.http.get("/task/stats");
}
function acceptTask(id) {
  return http_http.http.put(`/task/${id}/accept`);
}
function startTask(id) {
  return http_http.http.put(`/task/${id}/start`);
}
function completeTask(id) {
  return http_http.http.put(`/task/${id}/complete`);
}
function confirmTask(id) {
  return http_http.http.put(`/task/${id}/confirm`);
}
function rejectTask(id) {
  return http_http.http.put(`/task/${id}/reject`);
}
function cancelTask(id) {
  return http_http.http.put(`/task/${id}/cancel`);
}
exports.acceptTask = acceptTask;
exports.cancelTask = cancelTask;
exports.completeTask = completeTask;
exports.confirmTask = confirmTask;
exports.createTask = createTask;
exports.getTaskDetail = getTaskDetail;
exports.getTaskList = getTaskList;
exports.getTaskStats = getTaskStats;
exports.rejectTask = rejectTask;
exports.startTask = startTask;

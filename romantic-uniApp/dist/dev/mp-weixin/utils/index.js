"use strict";
var _a;
const pages_json = require("../pages.json.js");
function getLastPage() {
  const pages2 = getCurrentPages();
  return pages2[pages2.length - 1];
}
function currRoute() {
  const lastPage = getLastPage();
  if (!lastPage) {
    return {
      path: "",
      query: {}
    };
  }
  const currRoute2 = lastPage.$page;
  const { fullPath } = currRoute2;
  return parseUrlToObj(fullPath);
}
function ensureDecodeURIComponent(url) {
  if (url.startsWith("%")) {
    return ensureDecodeURIComponent(decodeURIComponent(url));
  }
  return url;
}
function parseUrlToObj(url) {
  const [path, queryStr] = url.split("?");
  if (!queryStr) {
    return {
      path,
      query: {}
    };
  }
  const query = {};
  queryStr.split("&").forEach((item) => {
    const [key, value] = item.split("=");
    query[key] = ensureDecodeURIComponent(value);
  });
  return { path, query };
}
function getEnvBaseUrl() {
  let baseUrl = "http://localhost:3000";
  return baseUrl;
}
const isDoubleTokenMode = false;
`/${((_a = pages_json.pages.find((page) => page.type === "home")) == null ? void 0 : _a.path) || pages_json.pages[0].path}`;
exports.currRoute = currRoute;
exports.getEnvBaseUrl = getEnvBaseUrl;
exports.getLastPage = getLastPage;
exports.isDoubleTokenMode = isDoubleTokenMode;
exports.parseUrlToObj = parseUrlToObj;

"use strict";
const http_http = require("../http/http.js");
function wxLoginRomantic(data) {
  return http_http.http.post("/auth/wx-login", data);
}
exports.wxLoginRomantic = wxLoginRomantic;

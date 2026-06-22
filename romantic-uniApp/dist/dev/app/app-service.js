var __defProp = Object.defineProperty;
var __defProps = Object.defineProperties;
var __getOwnPropDescs = Object.getOwnPropertyDescriptors;
var __getOwnPropSymbols = Object.getOwnPropertySymbols;
var __hasOwnProp = Object.prototype.hasOwnProperty;
var __propIsEnum = Object.prototype.propertyIsEnumerable;
var __defNormalProp = (obj, key, value) => key in obj ? __defProp(obj, key, { enumerable: true, configurable: true, writable: true, value }) : obj[key] = value;
var __spreadValues = (a, b) => {
  for (var prop in b || (b = {}))
    if (__hasOwnProp.call(b, prop))
      __defNormalProp(a, prop, b[prop]);
  if (__getOwnPropSymbols)
    for (var prop of __getOwnPropSymbols(b)) {
      if (__propIsEnum.call(b, prop))
        __defNormalProp(a, prop, b[prop]);
    }
  return a;
};
var __spreadProps = (a, b) => __defProps(a, __getOwnPropDescs(b));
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
if (typeof Promise !== "undefined" && !Promise.prototype.finally) {
  Promise.prototype.finally = function(callback) {
    const promise = this.constructor;
    return this.then(
      (value) => promise.resolve(callback()).then(() => value),
      (reason) => promise.resolve(callback()).then(() => {
        throw reason;
      })
    );
  };
}
;
if (typeof uni !== "undefined" && uni && uni.requireGlobal) {
  const global2 = uni.requireGlobal();
  ArrayBuffer = global2.ArrayBuffer;
  Int8Array = global2.Int8Array;
  Uint8Array = global2.Uint8Array;
  Uint8ClampedArray = global2.Uint8ClampedArray;
  Int16Array = global2.Int16Array;
  Uint16Array = global2.Uint16Array;
  Int32Array = global2.Int32Array;
  Uint32Array = global2.Uint32Array;
  Float32Array = global2.Float32Array;
  Float64Array = global2.Float64Array;
  BigInt64Array = global2.BigInt64Array;
  BigUint64Array = global2.BigUint64Array;
}
;
if (uni.restoreGlobal) {
  uni.restoreGlobal(Vue, weex, plus, setTimeout, clearTimeout, setInterval, clearInterval);
}
(function(vue) {
  "use strict";
  var _a;
  const ON_SHOW = "onShow";
  const ON_HIDE = "onHide";
  const ON_LAUNCH = "onLaunch";
  const ON_LOAD = "onLoad";
  const ON_SHARE_APP_MESSAGE = "onShareAppMessage";
  function formatAppLog(type, filename, ...args) {
    if (uni.__log__) {
      uni.__log__(type, filename, ...args);
    } else {
      console[type].apply(console, [...args, filename]);
    }
  }
  function resolveEasycom(component, easycom) {
    return typeof component === "string" ? easycom : component;
  }
  const createLifeCycleHook = (lifecycle, flag = 0) => (hook, target = vue.getCurrentInstance()) => {
    !vue.isInSSRComponentSetup && vue.injectHook(lifecycle, hook, target);
  };
  const onShow = /* @__PURE__ */ createLifeCycleHook(
    ON_SHOW,
    1 | 2
    /* HookFlags.PAGE */
  );
  const onHide = /* @__PURE__ */ createLifeCycleHook(
    ON_HIDE,
    1 | 2
    /* HookFlags.PAGE */
  );
  const onLaunch = /* @__PURE__ */ createLifeCycleHook(
    ON_LAUNCH,
    1
    /* HookFlags.APP */
  );
  const onLoad = /* @__PURE__ */ createLifeCycleHook(
    ON_LOAD,
    2
    /* HookFlags.PAGE */
  );
  const onShareAppMessage = /* @__PURE__ */ createLifeCycleHook(
    ON_SHARE_APP_MESSAGE,
    2
    /* HookFlags.PAGE */
  );
  class AbortablePromise {
    constructor(executor) {
      this._reject = null;
      this.promise = new Promise((resolve, reject) => {
        executor(resolve, reject);
        this._reject = reject;
      });
    }
    // 提供abort方法来中止Promise
    abort(error) {
      if (this._reject) {
        this._reject(error);
      }
    }
    then(onfulfilled, onrejected) {
      return this.promise.then(onfulfilled, onrejected);
    }
    catch(onrejected) {
      return this.promise.catch(onrejected);
    }
  }
  function uuid() {
    return s4() + s4() + s4() + s4() + s4() + s4() + s4() + s4();
  }
  function s4() {
    return Math.floor((1 + Math.random()) * 65536).toString(16).substring(1);
  }
  function addUnit(num) {
    return Number.isNaN(Number(num)) ? `${num}` : `${num}px`;
  }
  function isObj(value) {
    return Object.prototype.toString.call(value) === "[object Object]" || typeof value === "object";
  }
  function getType(target) {
    const typeStr = Object.prototype.toString.call(target);
    const match = typeStr.match(/\[object (\w+)\]/);
    const type = match && match.length ? match[1].toLowerCase() : "";
    return type;
  }
  const isDef = (value) => value !== void 0 && value !== null;
  const isEqual = (value1, value2) => {
    if (value1 === value2) {
      return true;
    }
    if (!Array.isArray(value1) || !Array.isArray(value2)) {
      return false;
    }
    if (value1.length !== value2.length) {
      return false;
    }
    for (let i = 0; i < value1.length; ++i) {
      if (value1[i] !== value2[i]) {
        return false;
      }
    }
    return true;
  };
  function getRect(selector, all, scope, useFields) {
    return new Promise((resolve, reject) => {
      let query = null;
      if (scope) {
        query = uni.createSelectorQuery().in(scope);
      } else {
        query = uni.createSelectorQuery();
      }
      const method = "select";
      const callback = (rect) => {
        if (rect) {
          resolve(rect);
        } else {
          reject(new Error("No nodes found"));
        }
      };
      {
        query[method](selector).boundingClientRect(callback).exec();
      }
    });
  }
  function kebabCase(word) {
    const newWord = word.replace(/[A-Z]/g, function(match) {
      return "-" + match;
    }).toLowerCase();
    return newWord;
  }
  function camelCase(word) {
    return word.replace(/-(\w)/g, (_, c) => c.toUpperCase());
  }
  function isArray(value) {
    if (typeof Array.isArray === "function") {
      return Array.isArray(value);
    }
    return Object.prototype.toString.call(value) === "[object Array]";
  }
  function isFunction(value) {
    return getType(value) === "function" || getType(value) === "asyncfunction";
  }
  function isString(value) {
    return getType(value) === "string";
  }
  function isPromise(value) {
    if (isObj(value) && isDef(value)) {
      return isFunction(value.then) && isFunction(value.catch);
    }
    return false;
  }
  function objToStyle(styles) {
    if (isArray(styles)) {
      const result = styles.filter(function(item) {
        return item != null && item !== "";
      }).map(function(item) {
        return objToStyle(item);
      }).join(";");
      return result ? result.endsWith(";") ? result : result + ";" : "";
    }
    if (isString(styles)) {
      return styles ? styles.endsWith(";") ? styles : styles + ";" : "";
    }
    if (isObj(styles)) {
      const result = Object.keys(styles).filter(function(key) {
        return styles[key] != null && styles[key] !== "";
      }).map(function(key) {
        return [kebabCase(key), styles[key]].join(":");
      }).join(";");
      return result ? result.endsWith(";") ? result : result + ";" : "";
    }
    return "";
  }
  const pause = (ms = 1e3 / 30) => {
    return new AbortablePromise((resolve) => {
      const timer = setTimeout(() => {
        clearTimeout(timer);
        resolve(true);
      }, ms);
    });
  };
  function deepClone(obj, cache = /* @__PURE__ */ new Map()) {
    if (obj === null || typeof obj !== "object") {
      return obj;
    }
    if (isDate(obj)) {
      return new Date(obj.getTime());
    }
    if (obj instanceof RegExp) {
      return new RegExp(obj.source, obj.flags);
    }
    if (obj instanceof Error) {
      const errorCopy = new Error(obj.message);
      errorCopy.stack = obj.stack;
      return errorCopy;
    }
    if (cache.has(obj)) {
      return cache.get(obj);
    }
    const copy = Array.isArray(obj) ? [] : {};
    cache.set(obj, copy);
    for (const key in obj) {
      if (Object.prototype.hasOwnProperty.call(obj, key)) {
        copy[key] = deepClone(obj[key], cache);
      }
    }
    return copy;
  }
  function deepAssign(target, source) {
    Object.keys(source).forEach((key) => {
      const targetValue = target[key];
      const newObjValue = source[key];
      if (isObj(targetValue) && isObj(newObjValue)) {
        deepAssign(targetValue, newObjValue);
      } else {
        target[key] = newObjValue;
      }
    });
    return target;
  }
  const getPropByPath = (obj, path) => {
    const keys = path.split(".");
    try {
      return keys.reduce((acc, key) => acc !== void 0 && acc !== null ? acc[key] : void 0, obj);
    } catch (error) {
      return void 0;
    }
  };
  const isDate = (val) => Object.prototype.toString.call(val) === "[object Date]" && !Number.isNaN(val.getTime());
  function getSystemInfo() {
    let systemInfo;
    systemInfo = uni.getSystemInfoSync();
    return systemInfo;
  }
  const numericProp = [Number, String];
  const makeRequiredProp = (type) => ({
    type,
    required: true
  });
  const makeArrayProp = () => ({
    type: Array,
    default: () => []
  });
  const makeBooleanProp = (defaultVal) => ({
    type: Boolean,
    default: defaultVal
  });
  const makeNumberProp = (defaultVal) => ({
    type: Number,
    default: defaultVal
  });
  const makeNumericProp = (defaultVal) => ({
    type: numericProp,
    default: defaultVal
  });
  const makeStringProp = (defaultVal) => ({
    type: String,
    default: defaultVal
  });
  const baseProps = {
    /**
     * 自定义根节点样式
     */
    customStyle: makeStringProp(""),
    /**
     * 自定义根节点样式类
     */
    customClass: makeStringProp("")
  };
  const iconProps = __spreadProps(__spreadValues({}, baseProps), {
    /**
     * 使用的图标名字，可以使用链接图片
     */
    name: makeRequiredProp(String),
    /**
     * 图标的颜色
     */
    color: String,
    /**
     * 图标的字体大小
     */
    size: numericProp,
    /**
     * 类名前缀，用于使用自定义图标
     */
    classPrefix: makeStringProp("wd-icon")
  });
  const __default__$8 = {
    name: "wd-icon",
    options: {
      virtualHost: true,
      addGlobalClass: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$m = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__$8), {
    props: iconProps,
    emits: ["click", "touch"],
    setup(__props, { emit: __emit }) {
      const props = __props;
      const emit = __emit;
      const isImage = vue.computed(() => {
        return isDef(props.name) && props.name.includes("/");
      });
      const rootClass = vue.computed(() => {
        const prefix = props.classPrefix;
        return `${prefix} ${props.customClass} ${isImage.value ? "wd-icon--image" : prefix + "-" + props.name}`;
      });
      const rootStyle = vue.computed(() => {
        const style = {};
        if (props.color) {
          style["color"] = props.color;
        }
        if (props.size) {
          style["font-size"] = addUnit(props.size);
        }
        return `${objToStyle(style)} ${props.customStyle}`;
      });
      function handleClick(event) {
        emit("click", event);
      }
      return (_ctx, _cache) => {
        return vue.openBlock(), vue.createElementBlock(
          "view",
          {
            onClick: handleClick,
            class: vue.normalizeClass(rootClass.value),
            style: vue.normalizeStyle(rootStyle.value)
          },
          [
            isImage.value ? (vue.openBlock(), vue.createElementBlock("image", {
              key: 0,
              class: "wd-icon__image",
              src: _ctx.name
            }, null, 8, ["src"])) : vue.createCommentVNode("v-if", true)
          ],
          6
          /* CLASS, STYLE */
        );
      };
    }
  }));
  const _export_sfc = (sfc, props) => {
    const target = sfc.__vccOpts || sfc;
    for (const [key, val] of props) {
      target[key] = val;
    }
    return target;
  };
  const wdIcon = /* @__PURE__ */ _export_sfc(_sfc_main$m, [["__scopeId", "data-v-d4a8410a"]]);
  const _b64chars = [..."ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"];
  const _mkUriSafe = (src) => src.replace(/[+/]/g, (m0) => m0 === "+" ? "-" : "_").replace(/=+\$/m, "");
  const fromUint8Array = (src, rfc4648 = false) => {
    let b64 = "";
    for (let i = 0, l = src.length; i < l; i += 3) {
      const [a0, a1, a2] = [src[i], src[i + 1], src[i + 2]];
      const ord = a0 << 16 | a1 << 8 | a2;
      b64 += _b64chars[ord >>> 18];
      b64 += _b64chars[ord >>> 12 & 63];
      b64 += typeof a1 !== "undefined" ? _b64chars[ord >>> 6 & 63] : "=";
      b64 += typeof a2 !== "undefined" ? _b64chars[ord & 63] : "=";
    }
    return rfc4648 ? _mkUriSafe(b64) : b64;
  };
  const _btoa = typeof btoa === "function" ? (s) => btoa(s) : (s) => {
    if (s.charCodeAt(0) > 255) {
      throw new RangeError("The string contains invalid characters.");
    }
    return fromUint8Array(Uint8Array.from(s, (c) => c.charCodeAt(0)));
  };
  const utob = (src) => unescape(encodeURIComponent(src));
  function encode(src, rfc4648 = false) {
    const b64 = _btoa(utob(src));
    return rfc4648 ? _mkUriSafe(b64) : b64;
  }
  const buttonProps = __spreadProps(__spreadValues({}, baseProps), {
    /**
     * 幽灵按钮
     */
    plain: makeBooleanProp(false),
    /**
     * 圆角按钮
     */
    round: makeBooleanProp(true),
    /**
     * 禁用按钮
     */
    disabled: makeBooleanProp(false),
    /**
     * 是否细边框
     */
    hairline: makeBooleanProp(false),
    /**
     * 块状按钮
     */
    block: makeBooleanProp(false),
    /**
     * 按钮类型，可选值：primary / success / info / warning / error / text / icon
     */
    type: makeStringProp("primary"),
    /**
     * 按钮尺寸，可选值：small / medium / large
     */
    size: makeStringProp("medium"),
    /**
     * 图标类名
     */
    icon: String,
    /**
     * 类名前缀，用于使用自定义图标，用法参考Icon组件
     */
    classPrefix: makeStringProp("wd-icon"),
    /**
     * 加载中按钮
     */
    loading: makeBooleanProp(false),
    /**
     * 加载图标颜色
     */
    loadingColor: String,
    /**
     * 开放能力
     */
    openType: String,
    /**
     * 指定是否阻止本节点的祖先节点出现点击态
     */
    hoverStopPropagation: Boolean,
    /**
     * 指定返回用户信息的语言，zh_CN 简体中文，zh_TW 繁体中文，en 英文
     */
    lang: String,
    /**
     * 会话来源，open-type="contact"时有效
     */
    sessionFrom: String,
    /**
     * 会话内消息卡片标题，open-type="contact"时有效
     */
    sendMessageTitle: String,
    /**
     * 会话内消息卡片点击跳转小程序路径，open-type="contact"时有效
     */
    sendMessagePath: String,
    /**
     * 会话内消息卡片图片，open-type="contact"时有效
     */
    sendMessageImg: String,
    /**
     * 打开 APP 时，向 APP 传递的参数，open-type=launchApp时有效
     */
    appParameter: String,
    /**
     * 是否显示会话内消息卡片，设置此参数为 true，用户进入客服会话会在右下角显示"可能要发送的小程序"提示，用户点击后可以快速发送小程序消息，open-type="contact"时有效
     */
    showMessageCard: Boolean,
    /**
     * 按钮的唯一标识，可用于设置隐私同意授权按钮的id
     */
    buttonId: String,
    /**
     * 支付宝小程序，当 open-type 为 getAuthorize 时有效。
     * 可选值：'phoneNumber' | 'userInfo'
     */
    scope: String
  });
  const __default__$7 = {
    name: "wd-button",
    options: {
      addGlobalClass: true,
      virtualHost: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$l = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__$7), {
    props: buttonProps,
    emits: [
      "click",
      "getuserinfo",
      "contact",
      "getphonenumber",
      "getrealtimephonenumber",
      "error",
      "launchapp",
      "opensetting",
      "chooseavatar",
      "agreeprivacyauthorization"
    ],
    setup(__props, { emit: __emit }) {
      const loadingIcon = (color = "#4D80F0", reverse = true) => {
        return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 42 42"><defs><linearGradient x1="100%" y1="0%" x2="0%" y2="0%" id="a"><stop stop-color="${reverse ? color : "#fff"}" offset="0%" stop-opacity="0"/><stop stop-color="${reverse ? color : "#fff"}" offset="100%"/></linearGradient></defs><g fill="none" fill-rule="evenodd"><path d="M21 1c11.046 0 20 8.954 20 20s-8.954 20-20 20S1 32.046 1 21 9.954 1 21 1zm0 7C13.82 8 8 13.82 8 21s5.82 13 13 13 13-5.82 13-13S28.18 8 21 8z" fill="${reverse ? "#fff" : color}"/><path d="M4.599 21c0 9.044 7.332 16.376 16.376 16.376 9.045 0 16.376-7.332 16.376-16.376" stroke="url(#a)" stroke-width="3.5" stroke-linecap="round"/></g></svg>`;
      };
      const props = __props;
      const emit = __emit;
      const hoverStartTime = vue.ref(20);
      const hoverStayTime = vue.ref(70);
      const loadingIconSvg = vue.ref("");
      const loadingStyle = vue.computed(() => {
        return `background-image: url(${loadingIconSvg.value});`;
      });
      const openTypeValue = vue.computed(() => {
        return props.disabled || props.loading ? void 0 : props.openType;
      });
      vue.watch(
        () => props.loading,
        () => {
          buildLoadingSvg();
        },
        { deep: true, immediate: true }
      );
      function handleClick(event) {
        if (!props.disabled && !props.loading) {
          emit("click", event);
        }
      }
      function handleGetAuthorize(event) {
        if (props.scope === "phoneNumber") {
          handleGetphonenumber(event);
        } else if (props.scope === "userInfo") {
          handleGetuserinfo(event);
        }
      }
      function handleGetuserinfo(event) {
        emit("getuserinfo", event.detail);
      }
      function handleConcat(event) {
        emit("contact", event.detail);
      }
      function handleGetphonenumber(event) {
        emit("getphonenumber", event.detail);
      }
      function handleGetrealtimephonenumber(event) {
        emit("getrealtimephonenumber", event.detail);
      }
      function handleError(event) {
        emit("error", event.detail);
      }
      function handleLaunchapp(event) {
        emit("launchapp", event.detail);
      }
      function handleOpensetting(event) {
        emit("opensetting", event.detail);
      }
      function handleChooseavatar(event) {
        emit("chooseavatar", event.detail);
      }
      function handleAgreePrivacyAuthorization(event) {
        emit("agreeprivacyauthorization", event.detail);
      }
      function buildLoadingSvg() {
        const { loadingColor, type, plain } = props;
        let color = loadingColor;
        if (!color) {
          switch (type) {
            case "primary":
              color = "#4D80F0";
              break;
            case "success":
              color = "#34d19d";
              break;
            case "info":
              color = "#333";
              break;
            case "warning":
              color = "#f0883a";
              break;
            case "error":
              color = "#fa4350";
              break;
            case "default":
              color = "#333";
              break;
          }
        }
        const svg = loadingIcon(color, !plain);
        loadingIconSvg.value = `"data:image/svg+xml;base64,${encode(svg)}"`;
      }
      return (_ctx, _cache) => {
        return vue.openBlock(), vue.createElementBlock("button", {
          id: _ctx.buttonId,
          "hover-class": `${_ctx.disabled || _ctx.loading ? "" : "wd-button--active"}`,
          style: vue.normalizeStyle(_ctx.customStyle),
          class: vue.normalizeClass([
            "wd-button",
            "is-" + _ctx.type,
            "is-" + _ctx.size,
            _ctx.round ? "is-round" : "",
            _ctx.hairline ? "is-hairline" : "",
            _ctx.plain ? "is-plain" : "",
            _ctx.disabled ? "is-disabled" : "",
            _ctx.block ? "is-block" : "",
            _ctx.loading ? "is-loading" : "",
            _ctx.customClass
          ]),
          "hover-start-time": hoverStartTime.value,
          "hover-stay-time": hoverStayTime.value,
          "open-type": openTypeValue.value,
          "send-message-title": _ctx.sendMessageTitle,
          "send-message-path": _ctx.sendMessagePath,
          "send-message-img": _ctx.sendMessageImg,
          "app-parameter": _ctx.appParameter,
          "show-message-card": _ctx.showMessageCard,
          "session-from": _ctx.sessionFrom,
          lang: _ctx.lang,
          "hover-stop-propagation": _ctx.hoverStopPropagation,
          scope: _ctx.scope,
          onClick: handleClick,
          "on:getAuthorize": handleGetAuthorize,
          onGetuserinfo: handleGetuserinfo,
          onContact: handleConcat,
          onGetphonenumber: handleGetphonenumber,
          onGetrealtimephonenumber: handleGetrealtimephonenumber,
          onError: handleError,
          onLaunchapp: handleLaunchapp,
          onOpensetting: handleOpensetting,
          onChooseavatar: handleChooseavatar,
          onAgreeprivacyauthorization: handleAgreePrivacyAuthorization
        }, [
          vue.createElementVNode("view", { class: "wd-button__content" }, [
            _ctx.loading ? (vue.openBlock(), vue.createElementBlock("view", {
              key: 0,
              class: "wd-button__loading"
            }, [
              vue.createElementVNode(
                "view",
                {
                  class: "wd-button__loading-svg",
                  style: vue.normalizeStyle(loadingStyle.value)
                },
                null,
                4
                /* STYLE */
              )
            ])) : _ctx.icon ? (vue.openBlock(), vue.createBlock(wdIcon, {
              key: 1,
              "custom-class": "wd-button__icon",
              name: _ctx.icon,
              classPrefix: _ctx.classPrefix
            }, null, 8, ["name", "classPrefix"])) : vue.createCommentVNode("v-if", true),
            vue.createElementVNode("view", { class: "wd-button__text" }, [
              vue.renderSlot(_ctx.$slots, "default", {}, void 0, true)
            ])
          ])
        ], 46, ["id", "hover-class", "hover-start-time", "hover-stay-time", "open-type", "send-message-title", "send-message-path", "send-message-img", "app-parameter", "show-message-card", "session-from", "lang", "hover-stop-propagation", "scope"]);
      };
    }
  }));
  const __easycom_0$1 = /* @__PURE__ */ _export_sfc(_sfc_main$l, [["__scopeId", "data-v-aa3a6253"]]);
  const transitionProps = __spreadProps(__spreadValues({}, baseProps), {
    /**
     * 是否展示组件
     * 类型：boolean
     * 默认值：false
     */
    show: makeBooleanProp(false),
    /**
     * 动画执行时间
     * 类型：number | boolean | Record<string, number>
     * 默认值：300 (毫秒)
     */
    duration: {
      type: [Object, Number, Boolean],
      default: 300
    },
    /**
     * 弹层内容懒渲染，触发展示时才渲染内容
     * 类型：boolean
     * 默认值：false
     */
    lazyRender: makeBooleanProp(false),
    /**
     * 动画类型
     * 类型：string
     * 可选值：fade / fade-up / fade-down / fade-left / fade-right / slide-up / slide-down / slide-left / slide-right / zoom-in
     * 默认值：'fade'
     */
    name: [String, Array],
    /**
     * 是否在动画结束时销毁子节点（display: none)
     * 类型：boolean
     * 默认值：false
     */
    destroy: makeBooleanProp(true),
    /**
     * 进入过渡的开始状态
     * 类型：string
     */
    enterClass: makeStringProp(""),
    /**
     * 进入过渡的激活状态
     * 类型：string
     */
    enterActiveClass: makeStringProp(""),
    /**
     * 进入过渡的结束状态
     * 类型：string
     */
    enterToClass: makeStringProp(""),
    /**
     * 离开过渡的开始状态
     * 类型：string
     */
    leaveClass: makeStringProp(""),
    /**
     * 离开过渡的激活状态
     * 类型：string
     */
    leaveActiveClass: makeStringProp(""),
    /**
     * 离开过渡的结束状态
     * 类型：string
     */
    leaveToClass: makeStringProp(""),
    /**
     * 是否阻止触摸滚动
     * 类型：boolean
     * 默认值：false
     */
    disableTouchMove: makeBooleanProp(false)
  });
  const __default__$6 = {
    name: "wd-transition",
    options: {
      addGlobalClass: true,
      virtualHost: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$k = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__$6), {
    props: transitionProps,
    emits: ["click", "before-enter", "enter", "before-leave", "leave", "after-leave", "after-enter"],
    setup(__props, { emit: __emit }) {
      const getClassNames = (name) => {
        let enter2 = `${props.enterClass} ${props.enterActiveClass}`;
        let enterTo = `${props.enterToClass} ${props.enterActiveClass}`;
        let leave2 = `${props.leaveClass} ${props.leaveActiveClass}`;
        let leaveTo = `${props.leaveToClass} ${props.leaveActiveClass}`;
        if (Array.isArray(name)) {
          for (let index = 0; index < name.length; index++) {
            enter2 = `wd-${name[index]}-enter wd-${name[index]}-enter-active ${enter2}`;
            enterTo = `wd-${name[index]}-enter-to wd-${name[index]}-enter-active ${enterTo}`;
            leave2 = `wd-${name[index]}-leave wd-${name[index]}-leave-active ${leave2}`;
            leaveTo = `wd-${name[index]}-leave-to wd-${name[index]}-leave-active ${leaveTo}`;
          }
        } else if (name) {
          enter2 = `wd-${name}-enter wd-${name}-enter-active ${enter2}`;
          enterTo = `wd-${name}-enter-to wd-${name}-enter-active ${enterTo}`;
          leave2 = `wd-${name}-leave wd-${name}-leave-active ${leave2}`;
          leaveTo = `wd-${name}-leave-to wd-${name}-leave-active ${leaveTo}`;
        }
        return {
          enter: enter2,
          "enter-to": enterTo,
          leave: leave2,
          "leave-to": leaveTo
        };
      };
      const props = __props;
      const emit = __emit;
      const inited = vue.ref(false);
      const display = vue.ref(false);
      const status = vue.ref("");
      const transitionEnded = vue.ref(false);
      const currentDuration = vue.ref(300);
      const classes = vue.ref("");
      const enterPromise = vue.ref(null);
      const enterLifeCyclePromises = vue.ref(null);
      const leaveLifeCyclePromises = vue.ref(null);
      const style = vue.computed(() => {
        return `-webkit-transition-duration:${currentDuration.value}ms;transition-duration:${currentDuration.value}ms;${display.value || !props.destroy ? "" : "display: none;"}${props.customStyle}`;
      });
      const rootClass = vue.computed(() => {
        return `wd-transition ${props.customClass}  ${classes.value}`;
      });
      const isShow = vue.computed(() => {
        return !props.lazyRender || inited.value;
      });
      vue.onBeforeMount(() => {
        if (props.show) {
          enter();
        }
      });
      vue.watch(
        () => props.show,
        (newVal) => {
          handleShow(newVal);
        },
        { deep: true }
      );
      function handleClick() {
        emit("click");
      }
      function handleShow(value) {
        if (value) {
          handleAbortPromise();
          enter();
        } else {
          leave();
        }
      }
      function handleAbortPromise() {
        isPromise(enterPromise.value) && enterPromise.value.abort();
        isPromise(enterLifeCyclePromises.value) && enterLifeCyclePromises.value.abort();
        isPromise(leaveLifeCyclePromises.value) && leaveLifeCyclePromises.value.abort();
        enterPromise.value = null;
        enterLifeCyclePromises.value = null;
        leaveLifeCyclePromises.value = null;
      }
      function enter() {
        enterPromise.value = new AbortablePromise((resolve) => __async(this, null, function* () {
          try {
            const classNames = getClassNames(props.name);
            const duration = isObj(props.duration) ? props.duration.enter : props.duration;
            status.value = "enter";
            emit("before-enter");
            enterLifeCyclePromises.value = pause();
            yield enterLifeCyclePromises.value;
            emit("enter");
            classes.value = classNames.enter;
            currentDuration.value = duration;
            enterLifeCyclePromises.value = pause();
            yield enterLifeCyclePromises.value;
            inited.value = true;
            display.value = true;
            enterLifeCyclePromises.value = pause();
            yield enterLifeCyclePromises.value;
            enterLifeCyclePromises.value = null;
            transitionEnded.value = false;
            classes.value = classNames["enter-to"];
            resolve();
          } catch (error) {
          }
        }));
      }
      function leave() {
        return __async(this, null, function* () {
          if (!enterPromise.value) {
            transitionEnded.value = false;
            return onTransitionEnd();
          }
          try {
            yield enterPromise.value;
            if (!display.value)
              return;
            const classNames = getClassNames(props.name);
            const duration = isObj(props.duration) ? props.duration.leave : props.duration;
            status.value = "leave";
            emit("before-leave");
            currentDuration.value = duration;
            leaveLifeCyclePromises.value = pause();
            yield leaveLifeCyclePromises.value;
            emit("leave");
            classes.value = classNames.leave;
            leaveLifeCyclePromises.value = pause();
            yield leaveLifeCyclePromises.value;
            transitionEnded.value = false;
            classes.value = classNames["leave-to"];
            leaveLifeCyclePromises.value = setPromise(currentDuration.value);
            yield leaveLifeCyclePromises.value;
            leaveLifeCyclePromises.value = null;
            onTransitionEnd();
            enterPromise.value = null;
          } catch (error) {
          }
        });
      }
      function setPromise(duration) {
        return new AbortablePromise((resolve) => {
          const timer = setTimeout(() => {
            clearTimeout(timer);
            resolve();
          }, duration);
        });
      }
      function onTransitionEnd() {
        if (transitionEnded.value)
          return;
        transitionEnded.value = true;
        if (status.value === "leave") {
          emit("after-leave");
        } else if (status.value === "enter") {
          emit("after-enter");
        }
        if (!props.show && display.value) {
          display.value = false;
        }
      }
      function noop2() {
      }
      return (_ctx, _cache) => {
        return isShow.value && _ctx.disableTouchMove ? (vue.openBlock(), vue.createElementBlock(
          "view",
          {
            key: 0,
            class: vue.normalizeClass(rootClass.value),
            style: vue.normalizeStyle(style.value),
            onTransitionend: onTransitionEnd,
            onClick: handleClick,
            onTouchmove: vue.withModifiers(noop2, ["stop", "prevent"])
          },
          [
            vue.renderSlot(_ctx.$slots, "default", {}, void 0, true)
          ],
          38
          /* CLASS, STYLE, NEED_HYDRATION */
        )) : isShow.value && !_ctx.disableTouchMove ? (vue.openBlock(), vue.createElementBlock(
          "view",
          {
            key: 1,
            class: vue.normalizeClass(rootClass.value),
            style: vue.normalizeStyle(style.value),
            onTransitionend: onTransitionEnd,
            onClick: handleClick
          },
          [
            vue.renderSlot(_ctx.$slots, "default", {}, void 0, true)
          ],
          38
          /* CLASS, STYLE, NEED_HYDRATION */
        )) : vue.createCommentVNode("v-if", true);
      };
    }
  }));
  const wdTransition = /* @__PURE__ */ _export_sfc(_sfc_main$k, [["__scopeId", "data-v-2c25887e"]]);
  const overlayProps = __spreadProps(__spreadValues({}, baseProps), {
    /**
     * 是否展示遮罩层
     */
    show: makeBooleanProp(false),
    /**
     * 动画时长，单位毫秒
     */
    duration: {
      type: [Object, Number, Boolean],
      default: 300
    },
    /**
     * 是否锁定滚动
     */
    lockScroll: makeBooleanProp(true),
    /**
     * 层级
     */
    zIndex: makeNumberProp(10)
  });
  const __default__$5 = {
    name: "wd-overlay",
    options: {
      virtualHost: true,
      addGlobalClass: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$j = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__$5), {
    props: overlayProps,
    emits: ["click"],
    setup(__props, { emit: __emit }) {
      const emit = __emit;
      function handleClick() {
        emit("click");
      }
      return (_ctx, _cache) => {
        return vue.openBlock(), vue.createBlock(wdTransition, {
          show: _ctx.show,
          name: "fade",
          "custom-class": "wd-overlay",
          duration: _ctx.duration,
          "custom-style": `z-index: ${_ctx.zIndex}; ${_ctx.customStyle}`,
          "disable-touch-move": _ctx.lockScroll,
          onClick: handleClick
        }, {
          default: vue.withCtx(() => [
            vue.renderSlot(_ctx.$slots, "default", {}, void 0, true)
          ]),
          _: 3
          /* FORWARDED */
        }, 8, ["show", "duration", "custom-style", "disable-touch-move"]);
      };
    }
  }));
  const wdOverlay = /* @__PURE__ */ _export_sfc(_sfc_main$j, [["__scopeId", "data-v-40ec9272"]]);
  function useParent(key) {
    const parent = vue.inject(key, null);
    if (parent) {
      const instance = vue.getCurrentInstance();
      const { link, unlink, internalChildren } = parent;
      link(instance);
      vue.onUnmounted(() => unlink(instance));
      const index = vue.computed(() => internalChildren.indexOf(instance));
      return {
        parent,
        index
      };
    }
    return {
      parent: null,
      index: vue.ref(-1)
    };
  }
  const USE_CONFIG_PROVIDER_KEY = "__CONFIG_PROVIDER__";
  const CONFIG_PROVIDER_KEY = Symbol("wd-config-provider");
  const __default__$4 = {
    name: "wd-root-portal",
    options: {
      virtualHost: true,
      addGlobalClass: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$i = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__$4), {
    setup(__props) {
      const None = Symbol("None");
      const hooksProvider = vue.inject(USE_CONFIG_PROVIDER_KEY, None);
      const { parent: configProvider } = useParent(CONFIG_PROVIDER_KEY);
      const configProviderStyle = vue.computed(() => {
        return hooksProvider !== None ? hooksProvider.themeStyle.value || "" : (configProvider == null ? void 0 : configProvider.themeStyle.value) || "";
      });
      return (_ctx, _cache) => {
        return vue.openBlock(), vue.createElementBlock(
          "view",
          {
            style: vue.normalizeStyle(configProviderStyle.value)
          },
          [
            vue.renderSlot(_ctx.$slots, "default")
          ],
          4
          /* STYLE */
        );
      };
    }
  }));
  const block0 = (Comp) => {
    (Comp.$renderjs || (Comp.$renderjs = [])).push("render");
    (Comp.$renderjsModules || (Comp.$renderjsModules = {}))["render"] = "2b0f2d3c";
  };
  if (typeof block0 === "function")
    block0(_sfc_main$i);
  const popupProps = __spreadProps(__spreadValues({}, baseProps), {
    /**
     * 动画类型，参见 wd-transition 组件的name
     * 类型：string
     * 可选值：fade / fade-up / fade-down / fade-left / fade-right / slide-up / slide-down / slide-left / slide-right / zoom-in
     */
    transition: String,
    /**
     * 关闭按钮
     * 类型：boolean
     * 默认值：false
     */
    closable: makeBooleanProp(false),
    /**
     * 弹出框的位置
     * 类型：string
     * 默认值：center
     * 可选值：center / top / right / bottom / left
     */
    position: makeStringProp("center"),
    /**
     * 点击遮罩是否关闭
     * 类型：boolean
     * 默认值：true
     */
    closeOnClickModal: makeBooleanProp(true),
    /**
     * 动画持续时间
     * 类型：number | boolean
     * 默认值：300
     */
    duration: {
      type: [Number, Boolean],
      default: 300
    },
    /**
     * 是否显示遮罩
     * 类型：boolean
     * 默认值：true
     */
    modal: makeBooleanProp(true),
    /**
     * 设置层级
     * 类型：number
     * 默认值：10
     */
    zIndex: makeNumberProp(10),
    /**
     * 是否当关闭时将弹出层隐藏（display: none)
     * 类型：boolean
     * 默认值：true
     */
    hideWhenClose: makeBooleanProp(true),
    /**
     * 遮罩样式
     * 类型：string
     * 默认值：''
     */
    modalStyle: makeStringProp(""),
    /**
     * 弹出面板是否设置底部安全距离（iphone X 类型的机型）
     * 类型：boolean
     * 默认值：false
     */
    safeAreaInsetBottom: makeBooleanProp(false),
    /**
     * 弹出层是否显示
     */
    modelValue: makeBooleanProp(false),
    /**
     * 弹层内容懒渲染，触发展示时才渲染内容
     * 类型：boolean
     * 默认值：true
     */
    lazyRender: makeBooleanProp(true),
    /**
     * 是否锁定滚动
     * 类型：boolean
     * 默认值：true
     */
    lockScroll: makeBooleanProp(true),
    /**
     * 是否从页面中脱离出来，用于解决各种 fixed 失效问题 (H5: teleport, APP: renderjs, 小程序: root-portal)
     * 类型：boolean
     * 默认值：false
     */
    rootPortal: makeBooleanProp(false)
  });
  const __default__$3 = {
    name: "wd-popup",
    options: {
      virtualHost: true,
      addGlobalClass: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$h = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__$3), {
    props: popupProps,
    emits: [
      "update:modelValue",
      "before-enter",
      "enter",
      "before-leave",
      "leave",
      "after-leave",
      "after-enter",
      "click-modal",
      "close"
    ],
    setup(__props, { emit: __emit }) {
      const props = __props;
      const emit = __emit;
      const transitionName = vue.computed(() => {
        if (props.transition) {
          return props.transition;
        }
        if (props.position === "center") {
          return ["zoom-in", "fade"];
        }
        if (props.position === "left") {
          return "slide-left";
        }
        if (props.position === "right") {
          return "slide-right";
        }
        if (props.position === "bottom") {
          return "slide-up";
        }
        if (props.position === "top") {
          return "slide-down";
        }
        return "slide-up";
      });
      const safeBottom = vue.ref(0);
      const style = vue.computed(() => {
        return `z-index:${props.zIndex}; padding-bottom: ${safeBottom.value}px;${props.customStyle}`;
      });
      const rootClass = vue.computed(() => {
        return `wd-popup wd-popup--${props.position} ${!props.transition && props.position === "center" ? "is-deep" : ""} ${props.customClass || ""}`;
      });
      vue.onBeforeMount(() => {
        if (props.safeAreaInsetBottom) {
          const { safeArea, screenHeight, safeAreaInsets } = getSystemInfo();
          if (safeArea) {
            safeBottom.value = safeAreaInsets ? safeAreaInsets.bottom : 0;
          } else {
            safeBottom.value = 0;
          }
        }
      });
      function handleClickModal() {
        emit("click-modal");
        if (props.closeOnClickModal) {
          close();
        }
      }
      function close() {
        emit("close");
        emit("update:modelValue", false);
      }
      function noop2() {
      }
      return (_ctx, _cache) => {
        return _ctx.rootPortal ? (vue.openBlock(), vue.createBlock(_sfc_main$i, { key: 0 }, {
          default: vue.withCtx(() => [
            vue.createElementVNode("view", { class: "wd-popup-wrapper" }, [
              _ctx.modal ? (vue.openBlock(), vue.createBlock(wdOverlay, {
                key: 0,
                show: _ctx.modelValue,
                "z-index": _ctx.zIndex,
                "lock-scroll": _ctx.lockScroll,
                duration: _ctx.duration,
                "custom-style": _ctx.modalStyle,
                onClick: handleClickModal,
                onTouchmove: noop2
              }, null, 8, ["show", "z-index", "lock-scroll", "duration", "custom-style"])) : vue.createCommentVNode("v-if", true),
              vue.createVNode(wdTransition, {
                "lazy-render": _ctx.lazyRender,
                "custom-class": rootClass.value,
                "custom-style": style.value,
                duration: _ctx.duration,
                show: _ctx.modelValue,
                name: transitionName.value,
                destroy: _ctx.hideWhenClose,
                onBeforeEnter: _cache[0] || (_cache[0] = ($event) => emit("before-enter")),
                onEnter: _cache[1] || (_cache[1] = ($event) => emit("enter")),
                onAfterEnter: _cache[2] || (_cache[2] = ($event) => emit("after-enter")),
                onBeforeLeave: _cache[3] || (_cache[3] = ($event) => emit("before-leave")),
                onLeave: _cache[4] || (_cache[4] = ($event) => emit("leave")),
                onAfterLeave: _cache[5] || (_cache[5] = ($event) => emit("after-leave"))
              }, {
                default: vue.withCtx(() => [
                  vue.renderSlot(_ctx.$slots, "default", {}, void 0, true),
                  _ctx.closable ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 0,
                    "custom-class": "wd-popup__close",
                    name: "add",
                    onClick: close
                  })) : vue.createCommentVNode("v-if", true)
                ]),
                _: 3
                /* FORWARDED */
              }, 8, ["lazy-render", "custom-class", "custom-style", "duration", "show", "name", "destroy"])
            ])
          ]),
          _: 3
          /* FORWARDED */
        })) : (vue.openBlock(), vue.createElementBlock(
          vue.Fragment,
          { key: 1 },
          [
            vue.createCommentVNode(" 非传送模式 "),
            vue.createElementVNode("view", { class: "wd-popup-wrapper" }, [
              _ctx.modal ? (vue.openBlock(), vue.createBlock(wdOverlay, {
                key: 0,
                show: _ctx.modelValue,
                "z-index": _ctx.zIndex,
                "lock-scroll": _ctx.lockScroll,
                duration: _ctx.duration,
                "custom-style": _ctx.modalStyle,
                onClick: handleClickModal,
                onTouchmove: noop2
              }, null, 8, ["show", "z-index", "lock-scroll", "duration", "custom-style"])) : vue.createCommentVNode("v-if", true),
              vue.createVNode(wdTransition, {
                "lazy-render": _ctx.lazyRender,
                "custom-class": rootClass.value,
                "custom-style": style.value,
                duration: _ctx.duration,
                show: _ctx.modelValue,
                name: transitionName.value,
                destroy: _ctx.hideWhenClose,
                onBeforeEnter: _cache[6] || (_cache[6] = ($event) => emit("before-enter")),
                onEnter: _cache[7] || (_cache[7] = ($event) => emit("enter")),
                onAfterEnter: _cache[8] || (_cache[8] = ($event) => emit("after-enter")),
                onBeforeLeave: _cache[9] || (_cache[9] = ($event) => emit("before-leave")),
                onLeave: _cache[10] || (_cache[10] = ($event) => emit("leave")),
                onAfterLeave: _cache[11] || (_cache[11] = ($event) => emit("after-leave"))
              }, {
                default: vue.withCtx(() => [
                  vue.renderSlot(_ctx.$slots, "default", {}, void 0, true),
                  _ctx.closable ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 0,
                    "custom-class": "wd-popup__close",
                    name: "add",
                    onClick: close
                  })) : vue.createCommentVNode("v-if", true)
                ]),
                _: 3
                /* FORWARDED */
              }, 8, ["lazy-render", "custom-class", "custom-style", "duration", "show", "name", "destroy"])
            ])
          ],
          2112
          /* STABLE_FRAGMENT, DEV_ROOT_FRAGMENT */
        ));
      };
    }
  }));
  const __easycom_2$1 = /* @__PURE__ */ _export_sfc(_sfc_main$h, [["__scopeId", "data-v-82a7a455"]]);
  function set$1(target, key, val) {
    if (Array.isArray(target)) {
      target.length = Math.max(target.length, key);
      target.splice(key, 1, val);
      return val;
    }
    target[key] = val;
    return val;
  }
  function del(target, key) {
    if (Array.isArray(target)) {
      target.splice(key, 1);
      return;
    }
    delete target[key];
  }
  function getDevtoolsGlobalHook() {
    return getTarget().__VUE_DEVTOOLS_GLOBAL_HOOK__;
  }
  function getTarget() {
    return typeof navigator !== "undefined" && typeof window !== "undefined" ? window : typeof globalThis !== "undefined" ? globalThis : {};
  }
  const isProxyAvailable = typeof Proxy === "function";
  const HOOK_SETUP = "devtools-plugin:setup";
  const HOOK_PLUGIN_SETTINGS_SET = "plugin:settings:set";
  let supported;
  let perf;
  function isPerformanceSupported() {
    var _a2;
    if (supported !== void 0) {
      return supported;
    }
    if (typeof window !== "undefined" && window.performance) {
      supported = true;
      perf = window.performance;
    } else if (typeof globalThis !== "undefined" && ((_a2 = globalThis.perf_hooks) === null || _a2 === void 0 ? void 0 : _a2.performance)) {
      supported = true;
      perf = globalThis.perf_hooks.performance;
    } else {
      supported = false;
    }
    return supported;
  }
  function now() {
    return isPerformanceSupported() ? perf.now() : Date.now();
  }
  class ApiProxy {
    constructor(plugin, hook) {
      this.target = null;
      this.targetQueue = [];
      this.onQueue = [];
      this.plugin = plugin;
      this.hook = hook;
      const defaultSettings = {};
      if (plugin.settings) {
        for (const id in plugin.settings) {
          const item = plugin.settings[id];
          defaultSettings[id] = item.defaultValue;
        }
      }
      const localSettingsSaveId = `__vue-devtools-plugin-settings__${plugin.id}`;
      let currentSettings = Object.assign({}, defaultSettings);
      try {
        const raw = localStorage.getItem(localSettingsSaveId);
        const data = JSON.parse(raw);
        Object.assign(currentSettings, data);
      } catch (e) {
      }
      this.fallbacks = {
        getSettings() {
          return currentSettings;
        },
        setSettings(value) {
          try {
            localStorage.setItem(localSettingsSaveId, JSON.stringify(value));
          } catch (e) {
          }
          currentSettings = value;
        },
        now() {
          return now();
        }
      };
      if (hook) {
        hook.on(HOOK_PLUGIN_SETTINGS_SET, (pluginId, value) => {
          if (pluginId === this.plugin.id) {
            this.fallbacks.setSettings(value);
          }
        });
      }
      this.proxiedOn = new Proxy({}, {
        get: (_target, prop) => {
          if (this.target) {
            return this.target.on[prop];
          } else {
            return (...args) => {
              this.onQueue.push({
                method: prop,
                args
              });
            };
          }
        }
      });
      this.proxiedTarget = new Proxy({}, {
        get: (_target, prop) => {
          if (this.target) {
            return this.target[prop];
          } else if (prop === "on") {
            return this.proxiedOn;
          } else if (Object.keys(this.fallbacks).includes(prop)) {
            return (...args) => {
              this.targetQueue.push({
                method: prop,
                args,
                resolve: () => {
                }
              });
              return this.fallbacks[prop](...args);
            };
          } else {
            return (...args) => {
              return new Promise((resolve) => {
                this.targetQueue.push({
                  method: prop,
                  args,
                  resolve
                });
              });
            };
          }
        }
      });
    }
    setRealTarget(target) {
      return __async(this, null, function* () {
        this.target = target;
        for (const item of this.onQueue) {
          this.target.on[item.method](...item.args);
        }
        for (const item of this.targetQueue) {
          item.resolve(yield this.target[item.method](...item.args));
        }
      });
    }
  }
  function setupDevtoolsPlugin(pluginDescriptor, setupFn) {
    const descriptor = pluginDescriptor;
    const target = getTarget();
    const hook = getDevtoolsGlobalHook();
    const enableProxy = isProxyAvailable && descriptor.enableEarlyProxy;
    if (hook && (target.__VUE_DEVTOOLS_PLUGIN_API_AVAILABLE__ || !enableProxy)) {
      hook.emit(HOOK_SETUP, pluginDescriptor, setupFn);
    } else {
      const proxy = enableProxy ? new ApiProxy(descriptor, hook) : null;
      const list = target.__VUE_DEVTOOLS_PLUGINS__ = target.__VUE_DEVTOOLS_PLUGINS__ || [];
      list.push({
        pluginDescriptor: descriptor,
        setupFn,
        proxy
      });
      if (proxy) {
        setupFn(proxy.proxiedTarget);
      }
    }
  }
  /*!
  * pinia v2.0.36
  * (c) 2023 Eduardo San Martin Morote
  * @license MIT
  */
  let activePinia;
  const setActivePinia = (pinia) => activePinia = pinia;
  const piniaSymbol = Symbol("pinia");
  function isPlainObject(o) {
    return o && typeof o === "object" && Object.prototype.toString.call(o) === "[object Object]" && typeof o.toJSON !== "function";
  }
  var MutationType;
  (function(MutationType2) {
    MutationType2["direct"] = "direct";
    MutationType2["patchObject"] = "patch object";
    MutationType2["patchFunction"] = "patch function";
  })(MutationType || (MutationType = {}));
  const IS_CLIENT = typeof window !== "undefined";
  const USE_DEVTOOLS = IS_CLIENT;
  const _global = /* @__PURE__ */ (() => typeof window === "object" && window.window === window ? window : typeof self === "object" && self.self === self ? self : typeof global === "object" && global.global === global ? global : typeof globalThis === "object" ? globalThis : { HTMLElement: null })();
  function bom(blob, { autoBom = false } = {}) {
    if (autoBom && /^\s*(?:text\/\S*|application\/xml|\S*\/\S*\+xml)\s*;.*charset\s*=\s*utf-8/i.test(blob.type)) {
      return new Blob([String.fromCharCode(65279), blob], { type: blob.type });
    }
    return blob;
  }
  function download(url, name, opts) {
    const xhr = new XMLHttpRequest();
    xhr.open("GET", url);
    xhr.responseType = "blob";
    xhr.onload = function() {
      saveAs(xhr.response, name, opts);
    };
    xhr.onerror = function() {
      console.error("could not download file");
    };
    xhr.send();
  }
  function corsEnabled(url) {
    const xhr = new XMLHttpRequest();
    xhr.open("HEAD", url, false);
    try {
      xhr.send();
    } catch (e) {
    }
    return xhr.status >= 200 && xhr.status <= 299;
  }
  function click(node) {
    try {
      node.dispatchEvent(new MouseEvent("click"));
    } catch (e) {
      const evt = document.createEvent("MouseEvents");
      evt.initMouseEvent("click", true, true, window, 0, 0, 0, 80, 20, false, false, false, false, 0, null);
      node.dispatchEvent(evt);
    }
  }
  const _navigator = typeof navigator === "object" ? navigator : { userAgent: "" };
  const isMacOSWebView = /* @__PURE__ */ (() => /Macintosh/.test(_navigator.userAgent) && /AppleWebKit/.test(_navigator.userAgent) && !/Safari/.test(_navigator.userAgent))();
  const saveAs = !IS_CLIENT ? () => {
  } : (
    // Use download attribute first if possible (#193 Lumia mobile) unless this is a macOS WebView or mini program
    typeof HTMLAnchorElement !== "undefined" && "download" in HTMLAnchorElement.prototype && !isMacOSWebView ? downloadSaveAs : (
      // Use msSaveOrOpenBlob as a second approach
      "msSaveOrOpenBlob" in _navigator ? msSaveAs : (
        // Fallback to using FileReader and a popup
        fileSaverSaveAs
      )
    )
  );
  function downloadSaveAs(blob, name = "download", opts) {
    const a = document.createElement("a");
    a.download = name;
    a.rel = "noopener";
    if (typeof blob === "string") {
      a.href = blob;
      if (a.origin !== location.origin) {
        if (corsEnabled(a.href)) {
          download(blob, name, opts);
        } else {
          a.target = "_blank";
          click(a);
        }
      } else {
        click(a);
      }
    } else {
      a.href = URL.createObjectURL(blob);
      setTimeout(function() {
        URL.revokeObjectURL(a.href);
      }, 4e4);
      setTimeout(function() {
        click(a);
      }, 0);
    }
  }
  function msSaveAs(blob, name = "download", opts) {
    if (typeof blob === "string") {
      if (corsEnabled(blob)) {
        download(blob, name, opts);
      } else {
        const a = document.createElement("a");
        a.href = blob;
        a.target = "_blank";
        setTimeout(function() {
          click(a);
        });
      }
    } else {
      navigator.msSaveOrOpenBlob(bom(blob, opts), name);
    }
  }
  function fileSaverSaveAs(blob, name, opts, popup) {
    popup = popup || open("", "_blank");
    if (popup) {
      popup.document.title = popup.document.body.innerText = "downloading...";
    }
    if (typeof blob === "string")
      return download(blob, name, opts);
    const force = blob.type === "application/octet-stream";
    const isSafari = /constructor/i.test(String(_global.HTMLElement)) || "safari" in _global;
    const isChromeIOS = /CriOS\/[\d]+/.test(navigator.userAgent);
    if ((isChromeIOS || force && isSafari || isMacOSWebView) && typeof FileReader !== "undefined") {
      const reader = new FileReader();
      reader.onloadend = function() {
        let url = reader.result;
        if (typeof url !== "string") {
          popup = null;
          throw new Error("Wrong reader.result type");
        }
        url = isChromeIOS ? url : url.replace(/^data:[^;]*;/, "data:attachment/file;");
        if (popup) {
          popup.location.href = url;
        } else {
          location.assign(url);
        }
        popup = null;
      };
      reader.readAsDataURL(blob);
    } else {
      const url = URL.createObjectURL(blob);
      if (popup)
        popup.location.assign(url);
      else
        location.href = url;
      popup = null;
      setTimeout(function() {
        URL.revokeObjectURL(url);
      }, 4e4);
    }
  }
  function toastMessage(message, type) {
    const piniaMessage = "🍍 " + message;
    if (typeof __VUE_DEVTOOLS_TOAST__ === "function") {
      __VUE_DEVTOOLS_TOAST__(piniaMessage, type);
    } else if (type === "error") {
      console.error(piniaMessage);
    } else if (type === "warn") {
      console.warn(piniaMessage);
    } else {
      console.log(piniaMessage);
    }
  }
  function isPinia(o) {
    return "_a" in o && "install" in o;
  }
  function checkClipboardAccess() {
    if (!("clipboard" in navigator)) {
      toastMessage(`Your browser doesn't support the Clipboard API`, "error");
      return true;
    }
  }
  function checkNotFocusedError(error) {
    if (error instanceof Error && error.message.toLowerCase().includes("document is not focused")) {
      toastMessage('You need to activate the "Emulate a focused page" setting in the "Rendering" panel of devtools.', "warn");
      return true;
    }
    return false;
  }
  function actionGlobalCopyState(pinia) {
    return __async(this, null, function* () {
      if (checkClipboardAccess())
        return;
      try {
        yield navigator.clipboard.writeText(JSON.stringify(pinia.state.value));
        toastMessage("Global state copied to clipboard.");
      } catch (error) {
        if (checkNotFocusedError(error))
          return;
        toastMessage(`Failed to serialize the state. Check the console for more details.`, "error");
        console.error(error);
      }
    });
  }
  function actionGlobalPasteState(pinia) {
    return __async(this, null, function* () {
      if (checkClipboardAccess())
        return;
      try {
        pinia.state.value = JSON.parse(yield navigator.clipboard.readText());
        toastMessage("Global state pasted from clipboard.");
      } catch (error) {
        if (checkNotFocusedError(error))
          return;
        toastMessage(`Failed to deserialize the state from clipboard. Check the console for more details.`, "error");
        console.error(error);
      }
    });
  }
  function actionGlobalSaveState(pinia) {
    return __async(this, null, function* () {
      try {
        saveAs(new Blob([JSON.stringify(pinia.state.value)], {
          type: "text/plain;charset=utf-8"
        }), "pinia-state.json");
      } catch (error) {
        toastMessage(`Failed to export the state as JSON. Check the console for more details.`, "error");
        console.error(error);
      }
    });
  }
  let fileInput;
  function getFileOpener() {
    if (!fileInput) {
      fileInput = document.createElement("input");
      fileInput.type = "file";
      fileInput.accept = ".json";
    }
    function openFile() {
      return new Promise((resolve, reject) => {
        fileInput.onchange = () => __async(this, null, function* () {
          const files = fileInput.files;
          if (!files)
            return resolve(null);
          const file = files.item(0);
          if (!file)
            return resolve(null);
          return resolve({ text: yield file.text(), file });
        });
        fileInput.oncancel = () => resolve(null);
        fileInput.onerror = reject;
        fileInput.click();
      });
    }
    return openFile;
  }
  function actionGlobalOpenStateFile(pinia) {
    return __async(this, null, function* () {
      try {
        const open2 = yield getFileOpener();
        const result = yield open2();
        if (!result)
          return;
        const { text, file } = result;
        pinia.state.value = JSON.parse(text);
        toastMessage(`Global state imported from "${file.name}".`);
      } catch (error) {
        toastMessage(`Failed to export the state as JSON. Check the console for more details.`, "error");
        console.error(error);
      }
    });
  }
  function formatDisplay(display) {
    return {
      _custom: {
        display
      }
    };
  }
  const PINIA_ROOT_LABEL = "🍍 Pinia (root)";
  const PINIA_ROOT_ID = "_root";
  function formatStoreForInspectorTree(store2) {
    return isPinia(store2) ? {
      id: PINIA_ROOT_ID,
      label: PINIA_ROOT_LABEL
    } : {
      id: store2.$id,
      label: store2.$id
    };
  }
  function formatStoreForInspectorState(store2) {
    if (isPinia(store2)) {
      const storeNames = Array.from(store2._s.keys());
      const storeMap = store2._s;
      const state2 = {
        state: storeNames.map((storeId) => ({
          editable: true,
          key: storeId,
          value: store2.state.value[storeId]
        })),
        getters: storeNames.filter((id) => storeMap.get(id)._getters).map((id) => {
          const store22 = storeMap.get(id);
          return {
            editable: false,
            key: id,
            value: store22._getters.reduce((getters, key) => {
              getters[key] = store22[key];
              return getters;
            }, {})
          };
        })
      };
      return state2;
    }
    const state = {
      state: Object.keys(store2.$state).map((key) => ({
        editable: true,
        key,
        value: store2.$state[key]
      }))
    };
    if (store2._getters && store2._getters.length) {
      state.getters = store2._getters.map((getterName) => ({
        editable: false,
        key: getterName,
        value: store2[getterName]
      }));
    }
    if (store2._customProperties.size) {
      state.customProperties = Array.from(store2._customProperties).map((key) => ({
        editable: true,
        key,
        value: store2[key]
      }));
    }
    return state;
  }
  function formatEventData(events) {
    if (!events)
      return {};
    if (Array.isArray(events)) {
      return events.reduce((data, event) => {
        data.keys.push(event.key);
        data.operations.push(event.type);
        data.oldValue[event.key] = event.oldValue;
        data.newValue[event.key] = event.newValue;
        return data;
      }, {
        oldValue: {},
        keys: [],
        operations: [],
        newValue: {}
      });
    } else {
      return {
        operation: formatDisplay(events.type),
        key: formatDisplay(events.key),
        oldValue: events.oldValue,
        newValue: events.newValue
      };
    }
  }
  function formatMutationType(type) {
    switch (type) {
      case MutationType.direct:
        return "mutation";
      case MutationType.patchFunction:
        return "$patch";
      case MutationType.patchObject:
        return "$patch";
      default:
        return "unknown";
    }
  }
  let isTimelineActive = true;
  const componentStateTypes = [];
  const MUTATIONS_LAYER_ID = "pinia:mutations";
  const INSPECTOR_ID = "pinia";
  const { assign: assign$1 } = Object;
  const getStoreType = (id) => "🍍 " + id;
  function registerPiniaDevtools(app, pinia) {
    setupDevtoolsPlugin({
      id: "dev.esm.pinia",
      label: "Pinia 🍍",
      logo: "https://pinia.vuejs.org/logo.svg",
      packageName: "pinia",
      homepage: "https://pinia.vuejs.org",
      componentStateTypes,
      app
    }, (api) => {
      if (typeof api.now !== "function") {
        toastMessage("You seem to be using an outdated version of Vue Devtools. Are you still using the Beta release instead of the stable one? You can find the links at https://devtools.vuejs.org/guide/installation.html.");
      }
      api.addTimelineLayer({
        id: MUTATIONS_LAYER_ID,
        label: `Pinia 🍍`,
        color: 15064968
      });
      api.addInspector({
        id: INSPECTOR_ID,
        label: "Pinia 🍍",
        icon: "storage",
        treeFilterPlaceholder: "Search stores",
        actions: [
          {
            icon: "content_copy",
            action: () => {
              actionGlobalCopyState(pinia);
            },
            tooltip: "Serialize and copy the state"
          },
          {
            icon: "content_paste",
            action: () => __async(this, null, function* () {
              yield actionGlobalPasteState(pinia);
              api.sendInspectorTree(INSPECTOR_ID);
              api.sendInspectorState(INSPECTOR_ID);
            }),
            tooltip: "Replace the state with the content of your clipboard"
          },
          {
            icon: "save",
            action: () => {
              actionGlobalSaveState(pinia);
            },
            tooltip: "Save the state as a JSON file"
          },
          {
            icon: "folder_open",
            action: () => __async(this, null, function* () {
              yield actionGlobalOpenStateFile(pinia);
              api.sendInspectorTree(INSPECTOR_ID);
              api.sendInspectorState(INSPECTOR_ID);
            }),
            tooltip: "Import the state from a JSON file"
          }
        ],
        nodeActions: [
          {
            icon: "restore",
            tooltip: "Reset the state (option store only)",
            action: (nodeId) => {
              const store2 = pinia._s.get(nodeId);
              if (!store2) {
                toastMessage(`Cannot reset "${nodeId}" store because it wasn't found.`, "warn");
              } else if (!store2._isOptionsAPI) {
                toastMessage(`Cannot reset "${nodeId}" store because it's a setup store.`, "warn");
              } else {
                store2.$reset();
                toastMessage(`Store "${nodeId}" reset.`);
              }
            }
          }
        ]
      });
      api.on.inspectComponent((payload, ctx) => {
        const proxy = payload.componentInstance && payload.componentInstance.proxy;
        if (proxy && proxy._pStores) {
          const piniaStores = payload.componentInstance.proxy._pStores;
          Object.values(piniaStores).forEach((store2) => {
            payload.instanceData.state.push({
              type: getStoreType(store2.$id),
              key: "state",
              editable: true,
              value: store2._isOptionsAPI ? {
                _custom: {
                  value: vue.toRaw(store2.$state),
                  actions: [
                    {
                      icon: "restore",
                      tooltip: "Reset the state of this store",
                      action: () => store2.$reset()
                    }
                  ]
                }
              } : (
                // NOTE: workaround to unwrap transferred refs
                Object.keys(store2.$state).reduce((state, key) => {
                  state[key] = store2.$state[key];
                  return state;
                }, {})
              )
            });
            if (store2._getters && store2._getters.length) {
              payload.instanceData.state.push({
                type: getStoreType(store2.$id),
                key: "getters",
                editable: false,
                value: store2._getters.reduce((getters, key) => {
                  try {
                    getters[key] = store2[key];
                  } catch (error) {
                    getters[key] = error;
                  }
                  return getters;
                }, {})
              });
            }
          });
        }
      });
      api.on.getInspectorTree((payload) => {
        if (payload.app === app && payload.inspectorId === INSPECTOR_ID) {
          let stores = [pinia];
          stores = stores.concat(Array.from(pinia._s.values()));
          payload.rootNodes = (payload.filter ? stores.filter((store2) => "$id" in store2 ? store2.$id.toLowerCase().includes(payload.filter.toLowerCase()) : PINIA_ROOT_LABEL.toLowerCase().includes(payload.filter.toLowerCase())) : stores).map(formatStoreForInspectorTree);
        }
      });
      api.on.getInspectorState((payload) => {
        if (payload.app === app && payload.inspectorId === INSPECTOR_ID) {
          const inspectedStore = payload.nodeId === PINIA_ROOT_ID ? pinia : pinia._s.get(payload.nodeId);
          if (!inspectedStore) {
            return;
          }
          if (inspectedStore) {
            payload.state = formatStoreForInspectorState(inspectedStore);
          }
        }
      });
      api.on.editInspectorState((payload, ctx) => {
        if (payload.app === app && payload.inspectorId === INSPECTOR_ID) {
          const inspectedStore = payload.nodeId === PINIA_ROOT_ID ? pinia : pinia._s.get(payload.nodeId);
          if (!inspectedStore) {
            return toastMessage(`store "${payload.nodeId}" not found`, "error");
          }
          const { path } = payload;
          if (!isPinia(inspectedStore)) {
            if (path.length !== 1 || !inspectedStore._customProperties.has(path[0]) || path[0] in inspectedStore.$state) {
              path.unshift("$state");
            }
          } else {
            path.unshift("state");
          }
          isTimelineActive = false;
          payload.set(inspectedStore, path, payload.state.value);
          isTimelineActive = true;
        }
      });
      api.on.editComponentState((payload) => {
        if (payload.type.startsWith("🍍")) {
          const storeId = payload.type.replace(/^🍍\s*/, "");
          const store2 = pinia._s.get(storeId);
          if (!store2) {
            return toastMessage(`store "${storeId}" not found`, "error");
          }
          const { path } = payload;
          if (path[0] !== "state") {
            return toastMessage(`Invalid path for store "${storeId}":
${path}
Only state can be modified.`);
          }
          path[0] = "$state";
          isTimelineActive = false;
          payload.set(store2, path, payload.state.value);
          isTimelineActive = true;
        }
      });
    });
  }
  function addStoreToDevtools(app, store2) {
    if (!componentStateTypes.includes(getStoreType(store2.$id))) {
      componentStateTypes.push(getStoreType(store2.$id));
    }
    setupDevtoolsPlugin({
      id: "dev.esm.pinia",
      label: "Pinia 🍍",
      logo: "https://pinia.vuejs.org/logo.svg",
      packageName: "pinia",
      homepage: "https://pinia.vuejs.org",
      componentStateTypes,
      app,
      settings: {
        logStoreChanges: {
          label: "Notify about new/deleted stores",
          type: "boolean",
          defaultValue: true
        }
        // useEmojis: {
        //   label: 'Use emojis in messages ⚡️',
        //   type: 'boolean',
        //   defaultValue: true,
        // },
      }
    }, (api) => {
      const now2 = typeof api.now === "function" ? api.now.bind(api) : Date.now;
      store2.$onAction(({ after, onError, name, args }) => {
        const groupId = runningActionId++;
        api.addTimelineEvent({
          layerId: MUTATIONS_LAYER_ID,
          event: {
            time: now2(),
            title: "🛫 " + name,
            subtitle: "start",
            data: {
              store: formatDisplay(store2.$id),
              action: formatDisplay(name),
              args
            },
            groupId
          }
        });
        after((result) => {
          activeAction = void 0;
          api.addTimelineEvent({
            layerId: MUTATIONS_LAYER_ID,
            event: {
              time: now2(),
              title: "🛬 " + name,
              subtitle: "end",
              data: {
                store: formatDisplay(store2.$id),
                action: formatDisplay(name),
                args,
                result
              },
              groupId
            }
          });
        });
        onError((error) => {
          activeAction = void 0;
          api.addTimelineEvent({
            layerId: MUTATIONS_LAYER_ID,
            event: {
              time: now2(),
              logType: "error",
              title: "💥 " + name,
              subtitle: "end",
              data: {
                store: formatDisplay(store2.$id),
                action: formatDisplay(name),
                args,
                error
              },
              groupId
            }
          });
        });
      }, true);
      store2._customProperties.forEach((name) => {
        vue.watch(() => vue.unref(store2[name]), (newValue, oldValue) => {
          api.notifyComponentUpdate();
          api.sendInspectorState(INSPECTOR_ID);
          if (isTimelineActive) {
            api.addTimelineEvent({
              layerId: MUTATIONS_LAYER_ID,
              event: {
                time: now2(),
                title: "Change",
                subtitle: name,
                data: {
                  newValue,
                  oldValue
                },
                groupId: activeAction
              }
            });
          }
        }, { deep: true });
      });
      store2.$subscribe(({ events, type }, state) => {
        api.notifyComponentUpdate();
        api.sendInspectorState(INSPECTOR_ID);
        if (!isTimelineActive)
          return;
        const eventData = {
          time: now2(),
          title: formatMutationType(type),
          data: assign$1({ store: formatDisplay(store2.$id) }, formatEventData(events)),
          groupId: activeAction
        };
        activeAction = void 0;
        if (type === MutationType.patchFunction) {
          eventData.subtitle = "⤵️";
        } else if (type === MutationType.patchObject) {
          eventData.subtitle = "🧩";
        } else if (events && !Array.isArray(events)) {
          eventData.subtitle = events.type;
        }
        if (events) {
          eventData.data["rawEvent(s)"] = {
            _custom: {
              display: "DebuggerEvent",
              type: "object",
              tooltip: "raw DebuggerEvent[]",
              value: events
            }
          };
        }
        api.addTimelineEvent({
          layerId: MUTATIONS_LAYER_ID,
          event: eventData
        });
      }, { detached: true, flush: "sync" });
      const hotUpdate = store2._hotUpdate;
      store2._hotUpdate = vue.markRaw((newStore) => {
        hotUpdate(newStore);
        api.addTimelineEvent({
          layerId: MUTATIONS_LAYER_ID,
          event: {
            time: now2(),
            title: "🔥 " + store2.$id,
            subtitle: "HMR update",
            data: {
              store: formatDisplay(store2.$id),
              info: formatDisplay(`HMR update`)
            }
          }
        });
        api.notifyComponentUpdate();
        api.sendInspectorTree(INSPECTOR_ID);
        api.sendInspectorState(INSPECTOR_ID);
      });
      const { $dispose } = store2;
      store2.$dispose = () => {
        $dispose();
        api.notifyComponentUpdate();
        api.sendInspectorTree(INSPECTOR_ID);
        api.sendInspectorState(INSPECTOR_ID);
        api.getSettings().logStoreChanges && toastMessage(`Disposed "${store2.$id}" store 🗑`);
      };
      api.notifyComponentUpdate();
      api.sendInspectorTree(INSPECTOR_ID);
      api.sendInspectorState(INSPECTOR_ID);
      api.getSettings().logStoreChanges && toastMessage(`"${store2.$id}" store installed 🆕`);
    });
  }
  let runningActionId = 0;
  let activeAction;
  function patchActionForGrouping(store2, actionNames) {
    const actions = actionNames.reduce((storeActions, actionName) => {
      storeActions[actionName] = vue.toRaw(store2)[actionName];
      return storeActions;
    }, {});
    for (const actionName in actions) {
      store2[actionName] = function() {
        const _actionId = runningActionId;
        const trackedStore = new Proxy(store2, {
          get(...args) {
            activeAction = _actionId;
            return Reflect.get(...args);
          },
          set(...args) {
            activeAction = _actionId;
            return Reflect.set(...args);
          }
        });
        return actions[actionName].apply(trackedStore, arguments);
      };
    }
  }
  function devtoolsPlugin({ app, store: store2, options }) {
    if (store2.$id.startsWith("__hot:")) {
      return;
    }
    if (options.state) {
      store2._isOptionsAPI = true;
    }
    if (typeof options.state === "function") {
      patchActionForGrouping(
        // @ts-expect-error: can cast the store...
        store2,
        Object.keys(options.actions)
      );
      const originalHotUpdate = store2._hotUpdate;
      vue.toRaw(store2)._hotUpdate = function(newStore) {
        originalHotUpdate.apply(this, arguments);
        patchActionForGrouping(store2, Object.keys(newStore._hmrPayload.actions));
      };
    }
    addStoreToDevtools(
      app,
      // FIXME: is there a way to allow the assignment from Store<Id, S, G, A> to StoreGeneric?
      store2
    );
  }
  function createPinia() {
    const scope = vue.effectScope(true);
    const state = scope.run(() => vue.ref({}));
    let _p = [];
    let toBeInstalled = [];
    const pinia = vue.markRaw({
      install(app) {
        setActivePinia(pinia);
        {
          pinia._a = app;
          app.provide(piniaSymbol, pinia);
          app.config.globalProperties.$pinia = pinia;
          if (USE_DEVTOOLS) {
            registerPiniaDevtools(app, pinia);
          }
          toBeInstalled.forEach((plugin) => _p.push(plugin));
          toBeInstalled = [];
        }
      },
      use(plugin) {
        if (!this._a && true) {
          toBeInstalled.push(plugin);
        } else {
          _p.push(plugin);
        }
        return this;
      },
      _p,
      // it's actually undefined here
      // @ts-expect-error
      _a: null,
      _e: scope,
      _s: /* @__PURE__ */ new Map(),
      state
    });
    if (USE_DEVTOOLS && typeof Proxy !== "undefined") {
      pinia.use(devtoolsPlugin);
    }
    return pinia;
  }
  function patchObject(newState, oldState) {
    for (const key in oldState) {
      const subPatch = oldState[key];
      if (!(key in newState)) {
        continue;
      }
      const targetValue = newState[key];
      if (isPlainObject(targetValue) && isPlainObject(subPatch) && !vue.isRef(subPatch) && !vue.isReactive(subPatch)) {
        newState[key] = patchObject(targetValue, subPatch);
      } else {
        {
          newState[key] = subPatch;
        }
      }
    }
    return newState;
  }
  const noop = () => {
  };
  function addSubscription(subscriptions, callback, detached, onCleanup = noop) {
    subscriptions.push(callback);
    const removeSubscription = () => {
      const idx = subscriptions.indexOf(callback);
      if (idx > -1) {
        subscriptions.splice(idx, 1);
        onCleanup();
      }
    };
    if (!detached && vue.getCurrentScope()) {
      vue.onScopeDispose(removeSubscription);
    }
    return removeSubscription;
  }
  function triggerSubscriptions(subscriptions, ...args) {
    subscriptions.slice().forEach((callback) => {
      callback(...args);
    });
  }
  function mergeReactiveObjects(target, patchToApply) {
    if (target instanceof Map && patchToApply instanceof Map) {
      patchToApply.forEach((value, key) => target.set(key, value));
    }
    if (target instanceof Set && patchToApply instanceof Set) {
      patchToApply.forEach(target.add, target);
    }
    for (const key in patchToApply) {
      if (!patchToApply.hasOwnProperty(key))
        continue;
      const subPatch = patchToApply[key];
      const targetValue = target[key];
      if (isPlainObject(targetValue) && isPlainObject(subPatch) && target.hasOwnProperty(key) && !vue.isRef(subPatch) && !vue.isReactive(subPatch)) {
        target[key] = mergeReactiveObjects(targetValue, subPatch);
      } else {
        target[key] = subPatch;
      }
    }
    return target;
  }
  const skipHydrateSymbol = Symbol("pinia:skipHydration");
  function shouldHydrate(obj) {
    return !isPlainObject(obj) || !obj.hasOwnProperty(skipHydrateSymbol);
  }
  const { assign } = Object;
  function isComputed(o) {
    return !!(vue.isRef(o) && o.effect);
  }
  function createOptionsStore(id, options, pinia, hot) {
    const { state, actions, getters } = options;
    const initialState = pinia.state.value[id];
    let store2;
    function setup() {
      if (!initialState && !hot) {
        {
          pinia.state.value[id] = state ? state() : {};
        }
      }
      const localState = hot ? (
        // use ref() to unwrap refs inside state TODO: check if this is still necessary
        vue.toRefs(vue.ref(state ? state() : {}).value)
      ) : vue.toRefs(pinia.state.value[id]);
      return assign(localState, actions, Object.keys(getters || {}).reduce((computedGetters, name) => {
        if (name in localState) {
          console.warn(`[🍍]: A getter cannot have the same name as another state property. Rename one of them. Found with "${name}" in store "${id}".`);
        }
        computedGetters[name] = vue.markRaw(vue.computed(() => {
          setActivePinia(pinia);
          const store22 = pinia._s.get(id);
          return getters[name].call(store22, store22);
        }));
        return computedGetters;
      }, {}));
    }
    store2 = createSetupStore(id, setup, options, pinia, hot, true);
    return store2;
  }
  function createSetupStore($id, setup, options = {}, pinia, hot, isOptionsStore) {
    let scope;
    const optionsForPlugin = assign({ actions: {} }, options);
    if (!pinia._e.active) {
      throw new Error("Pinia destroyed");
    }
    const $subscribeOptions = {
      deep: true
      // flush: 'post',
    };
    {
      $subscribeOptions.onTrigger = (event) => {
        if (isListening) {
          debuggerEvents = event;
        } else if (isListening == false && !store2._hotUpdating) {
          if (Array.isArray(debuggerEvents)) {
            debuggerEvents.push(event);
          } else {
            console.error("🍍 debuggerEvents should be an array. This is most likely an internal Pinia bug.");
          }
        }
      };
    }
    let isListening;
    let isSyncListening;
    let subscriptions = vue.markRaw([]);
    let actionSubscriptions = vue.markRaw([]);
    let debuggerEvents;
    const initialState = pinia.state.value[$id];
    if (!isOptionsStore && !initialState && !hot) {
      {
        pinia.state.value[$id] = {};
      }
    }
    const hotState = vue.ref({});
    let activeListener;
    function $patch(partialStateOrMutator) {
      let subscriptionMutation;
      isListening = isSyncListening = false;
      {
        debuggerEvents = [];
      }
      if (typeof partialStateOrMutator === "function") {
        partialStateOrMutator(pinia.state.value[$id]);
        subscriptionMutation = {
          type: MutationType.patchFunction,
          storeId: $id,
          events: debuggerEvents
        };
      } else {
        mergeReactiveObjects(pinia.state.value[$id], partialStateOrMutator);
        subscriptionMutation = {
          type: MutationType.patchObject,
          payload: partialStateOrMutator,
          storeId: $id,
          events: debuggerEvents
        };
      }
      const myListenerId = activeListener = Symbol();
      vue.nextTick().then(() => {
        if (activeListener === myListenerId) {
          isListening = true;
        }
      });
      isSyncListening = true;
      triggerSubscriptions(subscriptions, subscriptionMutation, pinia.state.value[$id]);
    }
    const $reset = isOptionsStore ? function $reset2() {
      const { state } = options;
      const newState = state ? state() : {};
      this.$patch(($state) => {
        assign($state, newState);
      });
    } : (
      /* istanbul ignore next */
      () => {
        throw new Error(`🍍: Store "${$id}" is built using the setup syntax and does not implement $reset().`);
      }
    );
    function $dispose() {
      scope.stop();
      subscriptions = [];
      actionSubscriptions = [];
      pinia._s.delete($id);
    }
    function wrapAction(name, action) {
      return function() {
        setActivePinia(pinia);
        const args = Array.from(arguments);
        const afterCallbackList = [];
        const onErrorCallbackList = [];
        function after(callback) {
          afterCallbackList.push(callback);
        }
        function onError(callback) {
          onErrorCallbackList.push(callback);
        }
        triggerSubscriptions(actionSubscriptions, {
          args,
          name,
          store: store2,
          after,
          onError
        });
        let ret;
        try {
          ret = action.apply(this && this.$id === $id ? this : store2, args);
        } catch (error) {
          triggerSubscriptions(onErrorCallbackList, error);
          throw error;
        }
        if (ret instanceof Promise) {
          return ret.then((value) => {
            triggerSubscriptions(afterCallbackList, value);
            return value;
          }).catch((error) => {
            triggerSubscriptions(onErrorCallbackList, error);
            return Promise.reject(error);
          });
        }
        triggerSubscriptions(afterCallbackList, ret);
        return ret;
      };
    }
    const _hmrPayload = /* @__PURE__ */ vue.markRaw({
      actions: {},
      getters: {},
      state: [],
      hotState
    });
    const partialStore = {
      _p: pinia,
      // _s: scope,
      $id,
      $onAction: addSubscription.bind(null, actionSubscriptions),
      $patch,
      $reset,
      $subscribe(callback, options2 = {}) {
        const removeSubscription = addSubscription(subscriptions, callback, options2.detached, () => stopWatcher());
        const stopWatcher = scope.run(() => vue.watch(() => pinia.state.value[$id], (state) => {
          if (options2.flush === "sync" ? isSyncListening : isListening) {
            callback({
              storeId: $id,
              type: MutationType.direct,
              events: debuggerEvents
            }, state);
          }
        }, assign({}, $subscribeOptions, options2)));
        return removeSubscription;
      },
      $dispose
    };
    const store2 = vue.reactive(assign(
      {
        _hmrPayload,
        _customProperties: vue.markRaw(/* @__PURE__ */ new Set())
        // devtools custom properties
      },
      partialStore
      // must be added later
      // setupStore
    ));
    pinia._s.set($id, store2);
    const setupStore = pinia._e.run(() => {
      scope = vue.effectScope();
      return scope.run(() => setup());
    });
    for (const key in setupStore) {
      const prop = setupStore[key];
      if (vue.isRef(prop) && !isComputed(prop) || vue.isReactive(prop)) {
        if (hot) {
          set$1(hotState.value, key, vue.toRef(setupStore, key));
        } else if (!isOptionsStore) {
          if (initialState && shouldHydrate(prop)) {
            if (vue.isRef(prop)) {
              prop.value = initialState[key];
            } else {
              mergeReactiveObjects(prop, initialState[key]);
            }
          }
          {
            pinia.state.value[$id][key] = prop;
          }
        }
        {
          _hmrPayload.state.push(key);
        }
      } else if (typeof prop === "function") {
        const actionValue = hot ? prop : wrapAction(key, prop);
        {
          setupStore[key] = actionValue;
        }
        {
          _hmrPayload.actions[key] = prop;
        }
        optionsForPlugin.actions[key] = prop;
      } else {
        if (isComputed(prop)) {
          _hmrPayload.getters[key] = isOptionsStore ? (
            // @ts-expect-error
            options.getters[key]
          ) : prop;
          if (IS_CLIENT) {
            const getters = setupStore._getters || // @ts-expect-error: same
            (setupStore._getters = vue.markRaw([]));
            getters.push(key);
          }
        }
      }
    }
    {
      assign(store2, setupStore);
      assign(vue.toRaw(store2), setupStore);
    }
    Object.defineProperty(store2, "$state", {
      get: () => hot ? hotState.value : pinia.state.value[$id],
      set: (state) => {
        if (hot) {
          throw new Error("cannot set hotState");
        }
        $patch(($state) => {
          assign($state, state);
        });
      }
    });
    {
      store2._hotUpdate = vue.markRaw((newStore) => {
        store2._hotUpdating = true;
        newStore._hmrPayload.state.forEach((stateKey) => {
          if (stateKey in store2.$state) {
            const newStateTarget = newStore.$state[stateKey];
            const oldStateSource = store2.$state[stateKey];
            if (typeof newStateTarget === "object" && isPlainObject(newStateTarget) && isPlainObject(oldStateSource)) {
              patchObject(newStateTarget, oldStateSource);
            } else {
              newStore.$state[stateKey] = oldStateSource;
            }
          }
          set$1(store2, stateKey, vue.toRef(newStore.$state, stateKey));
        });
        Object.keys(store2.$state).forEach((stateKey) => {
          if (!(stateKey in newStore.$state)) {
            del(store2, stateKey);
          }
        });
        isListening = false;
        isSyncListening = false;
        pinia.state.value[$id] = vue.toRef(newStore._hmrPayload, "hotState");
        isSyncListening = true;
        vue.nextTick().then(() => {
          isListening = true;
        });
        for (const actionName in newStore._hmrPayload.actions) {
          const action = newStore[actionName];
          set$1(store2, actionName, wrapAction(actionName, action));
        }
        for (const getterName in newStore._hmrPayload.getters) {
          const getter = newStore._hmrPayload.getters[getterName];
          const getterValue = isOptionsStore ? (
            // special handling of options api
            vue.computed(() => {
              setActivePinia(pinia);
              return getter.call(store2, store2);
            })
          ) : getter;
          set$1(store2, getterName, getterValue);
        }
        Object.keys(store2._hmrPayload.getters).forEach((key) => {
          if (!(key in newStore._hmrPayload.getters)) {
            del(store2, key);
          }
        });
        Object.keys(store2._hmrPayload.actions).forEach((key) => {
          if (!(key in newStore._hmrPayload.actions)) {
            del(store2, key);
          }
        });
        store2._hmrPayload = newStore._hmrPayload;
        store2._getters = newStore._getters;
        store2._hotUpdating = false;
      });
    }
    if (USE_DEVTOOLS) {
      const nonEnumerable = {
        writable: true,
        configurable: true,
        // avoid warning on devtools trying to display this property
        enumerable: false
      };
      ["_p", "_hmrPayload", "_getters", "_customProperties"].forEach((p) => {
        Object.defineProperty(store2, p, assign({ value: store2[p] }, nonEnumerable));
      });
    }
    pinia._p.forEach((extender) => {
      if (USE_DEVTOOLS) {
        const extensions = scope.run(() => extender({
          store: store2,
          app: pinia._a,
          pinia,
          options: optionsForPlugin
        }));
        Object.keys(extensions || {}).forEach((key) => store2._customProperties.add(key));
        assign(store2, extensions);
      } else {
        assign(store2, scope.run(() => extender({
          store: store2,
          app: pinia._a,
          pinia,
          options: optionsForPlugin
        })));
      }
    });
    if (store2.$state && typeof store2.$state === "object" && typeof store2.$state.constructor === "function" && !store2.$state.constructor.toString().includes("[native code]")) {
      console.warn(`[🍍]: The "state" must be a plain object. It cannot be
	state: () => new MyClass()
Found in store "${store2.$id}".`);
    }
    if (initialState && isOptionsStore && options.hydrate) {
      options.hydrate(store2.$state, initialState);
    }
    isListening = true;
    isSyncListening = true;
    return store2;
  }
  function defineStore(idOrOptions, setup, setupOptions) {
    let id;
    let options;
    const isSetupStore = typeof setup === "function";
    if (typeof idOrOptions === "string") {
      id = idOrOptions;
      options = isSetupStore ? setupOptions : setup;
    } else {
      options = idOrOptions;
      id = idOrOptions.id;
      if (typeof id !== "string") {
        throw new Error(`[🍍]: "defineStore()" must be passed a store id as its first argument.`);
      }
    }
    function useStore(pinia, hot) {
      const currentInstance = vue.getCurrentInstance();
      pinia = // in test mode, ignore the argument provided as we can always retrieve a
      // pinia instance with getActivePinia()
      pinia || currentInstance && vue.inject(piniaSymbol, null);
      if (pinia)
        setActivePinia(pinia);
      if (!activePinia) {
        throw new Error(`[🍍]: "getActivePinia()" was called but there was no active Pinia. Did you forget to install pinia?
	const pinia = createPinia()
	app.use(pinia)
This will fail in production.`);
      }
      pinia = activePinia;
      if (!pinia._s.has(id)) {
        if (isSetupStore) {
          createSetupStore(id, setup, options, pinia);
        } else {
          createOptionsStore(id, options, pinia);
        }
        {
          useStore._pinia = pinia;
        }
      }
      const store2 = pinia._s.get(id);
      if (hot) {
        const hotId = "__hot:" + id;
        const newStore = isSetupStore ? createSetupStore(hotId, setup, options, pinia, true) : createOptionsStore(hotId, assign({}, options), pinia, true);
        hot._hotUpdate(newStore);
        delete pinia.state.value[hotId];
        pinia._s.delete(hotId);
      }
      if (IS_CLIENT && currentInstance && currentInstance.proxy && // avoid adding stores that are just built for hot module replacement
      !hot) {
        const vm = currentInstance.proxy;
        const cache = "_pStores" in vm ? vm._pStores : vm._pStores = {};
        cache[id] = store2;
      }
      return store2;
    }
    useStore.$id = id;
    return useStore;
  }
  function login(loginForm) {
    return http.post("/auth/login", loginForm);
  }
  function getUserInfo() {
    return http.get("/user/info");
  }
  function logout() {
    return http.get("/auth/logout");
  }
  function getWxCode() {
    return new Promise((resolve, reject) => {
      uni.login({
        provider: "weixin",
        success: (res) => resolve(res),
        fail: (err) => reject(new Error(err))
      });
    });
  }
  function wxLogin(data) {
    return http.post("/auth/wxLogin", data);
  }
  function isSingleTokenRes(tokenRes) {
    return "token" in tokenRes && !("refreshToken" in tokenRes);
  }
  function isDoubleTokenRes(tokenRes) {
    return "accessToken" in tokenRes && "refreshToken" in tokenRes;
  }
  const pages = [
    {
      path: "pages/index/index",
      type: "home",
      style: {
        navigationBarTitleText: "首页"
      }
    },
    {
      path: "pages/about/about",
      type: "page",
      style: {
        navigationBarTitleText: "关于"
      }
    },
    {
      path: "pages/couple/bind",
      type: "page",
      style: {
        navigationBarTitleText: "情侣绑定"
      }
    },
    {
      path: "pages/gift/create",
      type: "page",
      style: {
        navigationBarTitleText: "添加礼物"
      }
    },
    {
      path: "pages/gift/exchanges",
      type: "page",
      style: {
        navigationBarTitleText: "兑换记录"
      }
    },
    {
      path: "pages/gift/gift",
      type: "page",
      style: {
        navigationBarTitleText: "礼物商城"
      }
    },
    {
      path: "pages/me/me",
      type: "page",
      style: {
        navigationBarTitleText: "我的"
      }
    },
    {
      path: "pages/task/create",
      type: "page",
      style: {
        navigationBarTitleText: "创建任务"
      }
    },
    {
      path: "pages/task/detail",
      type: "page",
      style: {
        navigationBarTitleText: "任务详情"
      }
    },
    {
      path: "pages/task/task",
      type: "page",
      style: {
        navigationBarTitleText: "任务中心"
      }
    }
  ];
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
    let baseUrl2 = "http://192.168.5.143:3000";
    return baseUrl2;
  }
  const isDoubleTokenMode = false;
  `/${((_a = pages.find((page) => page.type === "home")) == null ? void 0 : _a.path) || pages[0].path}`;
  const userInfoState = {
    userId: -1,
    username: "",
    nickname: "",
    avatar: "/static/images/default-avatar.png"
  };
  const useUserStore = defineStore(
    "user",
    () => {
      const userInfo = vue.ref(__spreadValues({}, userInfoState));
      const setUserInfo = (val) => {
        formatAppLog("log", "at store/user.ts:23", "设置用户信息", val);
        if (!val.avatar) {
          val.avatar = userInfoState.avatar;
        }
        userInfo.value = val;
      };
      const setUserAvatar = (avatar) => {
        userInfo.value.avatar = avatar;
        formatAppLog("log", "at store/user.ts:32", "设置用户头像", avatar);
        formatAppLog("log", "at store/user.ts:33", "userInfo", userInfo.value);
      };
      const clearUserInfo = () => {
        userInfo.value = __spreadValues({}, userInfoState);
        uni.removeStorageSync("user");
      };
      const fetchUserInfo = () => __async(this, null, function* () {
        const res = yield getUserInfo();
        setUserInfo(res);
        return res;
      });
      return {
        userInfo,
        clearUserInfo,
        fetchUserInfo,
        setUserInfo,
        setUserAvatar
      };
    },
    {
      persist: true
    }
  );
  const tokenInfoState = {
    token: "",
    expiresIn: 0
  };
  const useTokenStore = defineStore(
    "token",
    () => {
      const tokenInfo = vue.ref(__spreadValues({}, tokenInfoState));
      const nowTime = vue.ref(Date.now());
      const updateNowTime = () => {
        nowTime.value = Date.now();
        return useTokenStore();
      };
      const setTokenInfo = (val) => {
        updateNowTime();
        tokenInfo.value = val;
        const now2 = Date.now();
        if (isSingleTokenRes(val)) {
          const expireTime = now2 + val.expiresIn * 1e3;
          uni.setStorageSync("accessTokenExpireTime", expireTime);
        } else if (isDoubleTokenRes(val)) {
          const accessExpireTime = now2 + val.accessExpiresIn * 1e3;
          const refreshExpireTime = now2 + val.refreshExpiresIn * 1e3;
          uni.setStorageSync("accessTokenExpireTime", accessExpireTime);
          uni.setStorageSync("refreshTokenExpireTime", refreshExpireTime);
        }
      };
      const isTokenExpired = vue.computed(() => {
        if (!tokenInfo.value) {
          return true;
        }
        const now2 = nowTime.value;
        const expireTime = uni.getStorageSync("accessTokenExpireTime");
        if (!expireTime)
          return true;
        return now2 >= expireTime;
      });
      vue.computed(() => {
        return true;
      });
      function _postLogin(tokenInfo2) {
        return __async(this, null, function* () {
          setTokenInfo(tokenInfo2);
          const userStore = useUserStore();
          yield userStore.fetchUserInfo();
        });
      }
      const login$1 = (loginForm) => __async(this, null, function* () {
        try {
          const res = yield login(loginForm);
          formatAppLog("log", "at store/token.ts:122", "普通登录-res: ", res);
          yield _postLogin(res);
          uni.showToast({
            title: "登录成功",
            icon: "success"
          });
          return res;
        } catch (error) {
          formatAppLog("error", "at store/token.ts:131", "登录失败:", error);
          uni.showToast({
            title: "登录失败，请重试",
            icon: "error"
          });
          throw error;
        } finally {
          updateNowTime();
        }
      });
      const wxLogin$1 = () => __async(this, null, function* () {
        try {
          const code = yield getWxCode();
          formatAppLog("log", "at store/token.ts:153", "微信登录-code: ", code);
          const res = yield wxLogin(code);
          formatAppLog("log", "at store/token.ts:155", "微信登录-res: ", res);
          yield _postLogin(res);
          uni.showToast({
            title: "登录成功",
            icon: "success"
          });
          return res;
        } catch (error) {
          formatAppLog("error", "at store/token.ts:164", "微信登录失败:", error);
          uni.showToast({
            title: "微信登录失败，请重试",
            icon: "error"
          });
          throw error;
        } finally {
          updateNowTime();
        }
      });
      const logout$1 = () => __async(this, null, function* () {
        try {
          yield logout();
        } catch (error) {
          formatAppLog("error", "at store/token.ts:185", "退出登录失败:", error);
        } finally {
          updateNowTime();
          uni.removeStorageSync("accessTokenExpireTime");
          uni.removeStorageSync("refreshTokenExpireTime");
          formatAppLog("log", "at store/token.ts:194", "退出登录-清除用户信息");
          tokenInfo.value = __spreadValues({}, tokenInfoState);
          uni.removeStorageSync("token");
          const userStore = useUserStore();
          userStore.clearUserInfo();
        }
      });
      const refreshToken = () => __async(this, null, function* () {
        {
          formatAppLog("error", "at store/token.ts:208", "单token模式不支持刷新token");
          throw new Error("单token模式不支持刷新token");
        }
      });
      const getValidToken = vue.computed(() => {
        if (isTokenExpired.value) {
          return "";
        }
        {
          return isSingleTokenRes(tokenInfo.value) ? tokenInfo.value.token : "";
        }
      });
      const hasLoginInfo = vue.computed(() => {
        if (!tokenInfo.value) {
          return false;
        }
        {
          return isSingleTokenRes(tokenInfo.value) && !!tokenInfo.value.token;
        }
      });
      const hasValidLogin = vue.computed(() => {
        formatAppLog("log", "at store/token.ts:273", "hasValidLogin", hasLoginInfo.value, !isTokenExpired.value);
        return hasLoginInfo.value && !isTokenExpired.value;
      });
      const tryGetValidToken = () => __async(this, null, function* () {
        updateNowTime();
        if (!getValidToken.value && isDoubleTokenMode)
          ;
        return getValidToken.value;
      });
      return {
        // 核心API方法
        login: login$1,
        wxLogin: wxLogin$1,
        logout: logout$1,
        // 认证状态判断（最常用的）
        hasLogin: hasValidLogin,
        // 内部系统使用的方法
        refreshToken,
        tryGetValidToken,
        validToken: getValidToken,
        // 调试或特殊场景可能需要直接访问的信息
        tokenInfo,
        setTokenInfo,
        updateNowTime
      };
    },
    {
      // 添加持久化配置，确保刷新页面后token信息不丢失
      persist: true
    }
  );
  function debounce(func, debounceMs, { signal, edges } = {}) {
    let pendingThis;
    let pendingArgs = null;
    const leading = edges != null && edges.includes("leading");
    const trailing = edges == null || edges.includes("trailing");
    const invoke = () => {
      if (pendingArgs !== null) {
        func.apply(pendingThis, pendingArgs);
        pendingThis = void 0;
        pendingArgs = null;
      }
    };
    const onTimerEnd = () => {
      if (trailing) {
        invoke();
      }
      cancel();
    };
    let timeoutId = null;
    const schedule = () => {
      if (timeoutId != null) {
        clearTimeout(timeoutId);
      }
      timeoutId = setTimeout(() => {
        timeoutId = null;
        onTimerEnd();
      }, debounceMs);
    };
    const cancelTimer = () => {
      if (timeoutId !== null) {
        clearTimeout(timeoutId);
        timeoutId = null;
      }
    };
    const cancel = () => {
      cancelTimer();
      pendingThis = void 0;
      pendingArgs = null;
    };
    const flush = () => {
      invoke();
    };
    const debounced = function(...args) {
      if (signal == null ? void 0 : signal.aborted) {
        return;
      }
      pendingThis = this;
      pendingArgs = args;
      const isFirstCall = timeoutId == null;
      schedule();
      if (leading && isFirstCall) {
        invoke();
      }
    };
    debounced.schedule = schedule;
    debounced.cancel = cancel;
    debounced.flush = flush;
    signal == null ? void 0 : signal.addEventListener("abort", cancel, { once: true });
    return debounced;
  }
  const LOGIN_PAGE = "/pages/login/index";
  const toLoginPage = debounce((options = {}) => {
    const { mode = "navigateTo", queryString = "" } = options;
    const url = `${LOGIN_PAGE}${queryString}`;
    const currentPage = getLastPage();
    const currentPath = `/${currentPage.route}`;
    if (currentPath === LOGIN_PAGE) {
      return;
    }
    if (mode === "navigateTo") {
      uni.navigateTo({ url });
    } else {
      uni.reLaunch({ url });
    }
  }, 500);
  var ResultEnum = /* @__PURE__ */ ((ResultEnum2) => {
    ResultEnum2[ResultEnum2["Success0"] = 0] = "Success0";
    ResultEnum2[ResultEnum2["Success200"] = 200] = "Success200";
    ResultEnum2[ResultEnum2["Error"] = 400] = "Error";
    ResultEnum2[ResultEnum2["Unauthorized"] = 401] = "Unauthorized";
    ResultEnum2[ResultEnum2["Forbidden"] = 403] = "Forbidden";
    ResultEnum2[ResultEnum2["NotFound"] = 404] = "NotFound";
    ResultEnum2[ResultEnum2["MethodNotAllowed"] = 405] = "MethodNotAllowed";
    ResultEnum2[ResultEnum2["RequestTimeout"] = 408] = "RequestTimeout";
    ResultEnum2[ResultEnum2["InternalServerError"] = 500] = "InternalServerError";
    ResultEnum2[ResultEnum2["NotImplemented"] = 501] = "NotImplemented";
    ResultEnum2[ResultEnum2["BadGateway"] = 502] = "BadGateway";
    ResultEnum2[ResultEnum2["ServiceUnavailable"] = 503] = "ServiceUnavailable";
    ResultEnum2[ResultEnum2["GatewayTimeout"] = 504] = "GatewayTimeout";
    ResultEnum2[ResultEnum2["HttpVersionNotSupported"] = 505] = "HttpVersionNotSupported";
    return ResultEnum2;
  })(ResultEnum || {});
  function http(options) {
    return new Promise((resolve, reject) => {
      uni.request(__spreadProps(__spreadValues({}, options), {
        dataType: "json",
        responseType: "json",
        // 响应成功
        success: (res) => __async(this, null, function* () {
          const responseData = res.data;
          const { code } = responseData;
          const isTokenExpired = res.statusCode === 401 || code === 401;
          if (isTokenExpired) {
            const tokenStore = useTokenStore();
            {
              tokenStore.logout();
              toLoginPage();
              return reject(res);
            }
          }
          if (res.statusCode >= 200 && res.statusCode < 300) {
            if (code !== ResultEnum.Success0 && code !== ResultEnum.Success200) {
              uni.showToast({
                icon: "none",
                title: responseData.msg || responseData.message || "请求错误"
              });
              return reject(responseData.data);
            }
            return resolve(responseData.data);
          }
          !options.hideErrorToast && uni.showToast({
            icon: "none",
            title: res.data.msg || "请求错误"
          });
          reject(res);
        }),
        // 响应失败
        fail(err) {
          uni.showToast({
            icon: "none",
            title: "网络错误，换个网络试试"
          });
          reject(err);
        }
      }));
    });
  }
  function httpGet(url, query, header, options) {
    return http(__spreadValues({
      url,
      query,
      method: "GET",
      header
    }, options));
  }
  function httpPost(url, data, query, header, options) {
    return http(__spreadValues({
      url,
      query,
      data,
      method: "POST",
      header
    }, options));
  }
  function httpPut(url, data, query, header, options) {
    return http(__spreadValues({
      url,
      data,
      query,
      method: "PUT",
      header
    }, options));
  }
  function httpPatch(url, data, query, header, options) {
    return http(__spreadValues({
      url,
      data,
      query,
      method: "PATCH",
      header
    }, options));
  }
  function httpDelete(url, query, header, options) {
    return http(__spreadValues({
      url,
      query,
      method: "DELETE",
      header
    }, options));
  }
  http.get = httpGet;
  http.post = httpPost;
  http.put = httpPut;
  http.patch = httpPatch;
  http.delete = httpDelete;
  http.Get = httpGet;
  http.Post = httpPost;
  http.Put = httpPut;
  http.Patch = httpPatch;
  http.Delete = httpDelete;
  function generateInvite() {
    return http.post("/couple/invite");
  }
  function bindCouple(inviteCode) {
    return http.post("/couple/bind", { inviteCode });
  }
  function unbindCouple() {
    return http.delete("/couple/unbind");
  }
  function getCoupleInfo() {
    return http.get("/couple/info");
  }
  function updateCoupleInfo(data) {
    return http.put("/couple/info", data);
  }
  const useCoupleStore = defineStore(
    "couple",
    () => {
      const coupleInfo = vue.ref(null);
      const isBound = vue.computed(() => !!coupleInfo.value);
      const partnerId = vue.computed(() => {
        var _a2;
        return ((_a2 = coupleInfo.value) == null ? void 0 : _a2.partnerId) || "";
      });
      const coupleId = vue.computed(() => {
        var _a2;
        return ((_a2 = coupleInfo.value) == null ? void 0 : _a2.coupleId) || "";
      });
      const fetchCoupleInfo = () => __async(this, null, function* () {
        const res = yield getCoupleInfo();
        coupleInfo.value = res;
        return res;
      });
      const generateInvite$1 = () => __async(this, null, function* () {
        const res = yield generateInvite();
        return res;
      });
      const bind = (inviteCode) => __async(this, null, function* () {
        const res = yield bindCouple(inviteCode);
        coupleInfo.value = res;
        return res;
      });
      const unbind = () => __async(this, null, function* () {
        yield unbindCouple();
        coupleInfo.value = null;
      });
      const updateAnniversary = (anniversary) => __async(this, null, function* () {
        const res = yield updateCoupleInfo({ anniversary });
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
        generateInvite: generateInvite$1,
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
  function getPointsBalance() {
    return http.get("/points/balance");
  }
  function getPointsRecords(query) {
    return http.get("/points/records", query);
  }
  function getPointsRanking() {
    return http.get("/points/ranking");
  }
  const usePointsStore = defineStore(
    "points",
    () => {
      const balance = vue.ref({
        balance: 0,
        totalEarned: 0,
        totalSpent: 0
      });
      const fetchBalance = () => __async(this, null, function* () {
        const res = yield getPointsBalance();
        balance.value = res;
        return res;
      });
      const fetchRanking = () => __async(this, null, function* () {
        return getPointsRanking();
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
  function wxLoginRomantic(data) {
    return http.post("/auth/wx-login", data);
  }
  const _sfc_main$g = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, {
    name: "Home"
  }), {
    __name: "index",
    setup(__props) {
      const coupleStore = useCoupleStore();
      const pointsStore = usePointsStore();
      const tokenStore = useTokenStore();
      const userStore = useUserStore();
      const loading = vue.ref(false);
      const showNicknameModal = vue.ref(false);
      const tempAvatar = vue.ref("");
      const nicknameInput = vue.ref("");
      const isSubmitting = vue.ref(false);
      const togetherDays = vue.computed(() => {
        var _a2;
        if (!((_a2 = coupleStore.coupleInfo) == null ? void 0 : _a2.boundAt))
          return 0;
        const boundDate = new Date(coupleStore.coupleInfo.boundAt);
        const now2 = /* @__PURE__ */ new Date();
        const diff = now2.getTime() - boundDate.getTime();
        return Math.floor(diff / (1e3 * 60 * 60 * 24));
      });
      const anniversaryCountdown = vue.computed(() => {
        var _a2;
        if (!((_a2 = coupleStore.coupleInfo) == null ? void 0 : _a2.anniversary))
          return null;
        const anniversary = new Date(coupleStore.coupleInfo.anniversary);
        const now2 = /* @__PURE__ */ new Date();
        const thisYear = new Date(now2.getFullYear(), anniversary.getMonth(), anniversary.getDate());
        if (thisYear.getTime() < now2.getTime()) {
          thisYear.setFullYear(thisYear.getFullYear() + 1);
        }
        const diff = thisYear.getTime() - now2.getTime();
        return Math.ceil(diff / (1e3 * 60 * 60 * 24));
      });
      const fetchData = () => __async(this, null, function* () {
        if (!tokenStore.hasLogin)
          return;
        loading.value = true;
        try {
          yield coupleStore.fetchCoupleInfo();
          if (coupleStore.isBound) {
            yield pointsStore.fetchBalance();
          }
        } catch (e) {
          formatAppLog("error", "at pages/index/index.vue:56", "fetchData error", e);
        } finally {
          loading.value = false;
        }
      });
      const onChooseAvatar = (e) => {
        const { avatarUrl } = e.detail;
        tempAvatar.value = avatarUrl;
        nicknameInput.value = "";
        showNicknameModal.value = true;
      };
      const onNicknameInput = (e) => {
        nicknameInput.value = e.detail.value;
      };
      const confirmLogin = () => __async(this, null, function* () {
        const nickname = nicknameInput.value.trim();
        if (!nickname) {
          uni.showToast({ title: "请输入昵称", icon: "none" });
          return;
        }
        if (isSubmitting.value)
          return;
        isSubmitting.value = true;
        showNicknameModal.value = false;
        try {
          uni.showLoading({ title: "登录中..." });
          const code = yield new Promise((resolve, reject) => {
            uni.login({
              success: (res2) => {
                if (res2.code)
                  resolve(res2.code);
                else
                  reject(new Error("获取登录凭证失败"));
              },
              fail: reject
            });
          });
          const res = yield wxLoginRomantic({
            code,
            nickname,
            avatar: tempAvatar.value
          });
          tokenStore.setTokenInfo({ token: res.token, expiresIn: 7 * 24 * 60 * 60 });
          userStore.setUserInfo({
            userId: res.user.id,
            username: res.user.nickname,
            nickname: res.user.nickname,
            avatar: res.user.avatar
          });
          uni.showToast({ title: "登录成功", icon: "success" });
          yield fetchData();
        } catch (e) {
          formatAppLog("error", "at pages/index/index.vue:119", "登录失败", e);
          uni.showToast({ title: (e == null ? void 0 : e.message) || "登录失败", icon: "none" });
        } finally {
          uni.hideLoading();
          isSubmitting.value = false;
        }
      });
      const goToBind = () => {
        uni.navigateTo({ url: "/pages/couple/bind" });
      };
      const goToTask = () => {
        uni.switchTab({ url: "/pages/task/task" });
      };
      const goToGift = () => {
        uni.switchTab({ url: "/pages/gift/gift" });
      };
      onShow(() => {
        tokenStore.updateNowTime();
        fetchData();
      });
      return (_ctx, _cache) => {
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_wd_popup = resolveEasycom(vue.resolveDynamicComponent("wd-popup"), __easycom_2$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => [
                vue.createElementVNode("view", { class: "min-h-screen bg-gradient-to-b from-romantic-blush via-white to-romantic-peach/30 pb-safe" }, [
                  vue.createCommentVNode(" 未登录状态 "),
                  !vue.unref(tokenStore).hasLogin ? (vue.openBlock(), vue.createElementBlock("view", {
                    key: 0,
                    class: "flex min-h-[70vh] flex-col items-center justify-center px-8"
                  }, [
                    vue.createCommentVNode(" 爱心动画容器 "),
                    vue.createElementVNode("view", { class: "relative mb-8 h-32 w-32" }, [
                      vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-gradient-to-br from-romantic-rose/20 to-romantic-pink/20 animate-pulse" }),
                      vue.createElementVNode("view", { class: "absolute inset-2 rounded-full bg-gradient-to-br from-romantic-rose/30 to-romantic-pink/30" }),
                      vue.createElementVNode("view", { class: "absolute inset-0 center" }, [
                        vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-6xl text-primary" })
                      ])
                    ]),
                    vue.createElementVNode("text", { class: "mb-2 text-xl font-bold text-text" }, "情侣专属空间"),
                    vue.createElementVNode("text", { class: "mb-8 text-center text-sm text-text-muted" }, "登录后开启你们的甜蜜之旅"),
                    vue.createCommentVNode(" 点击直接选择头像并登录 "),
                    vue.createElementVNode(
                      "button",
                      {
                        "open-type": "chooseAvatar",
                        class: "w-60 rounded-full bg-primary py-3.5 text-center text-base font-medium text-white shadow-lg shadow-primary/30",
                        onChooseavatar: onChooseAvatar
                      },
                      " 微信登录 ",
                      32
                      /* NEED_HYDRATION */
                    )
                  ])) : !vue.unref(coupleStore).isBound ? (vue.openBlock(), vue.createElementBlock(
                    vue.Fragment,
                    { key: 1 },
                    [
                      vue.createCommentVNode(" 已登录但未绑定状态 "),
                      vue.createElementVNode("view", { class: "flex min-h-[70vh] flex-col items-center justify-center px-8" }, [
                        vue.createCommentVNode(" 爱心动画容器 "),
                        vue.createElementVNode("view", { class: "relative mb-8 h-32 w-32" }, [
                          vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-gradient-to-br from-romantic-rose/20 to-romantic-pink/20 animate-pulse" }),
                          vue.createElementVNode("view", { class: "absolute inset-2 rounded-full bg-gradient-to-br from-romantic-rose/30 to-romantic-pink/30" }),
                          vue.createElementVNode("view", { class: "absolute inset-0 center" }, [
                            vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-6xl text-primary" })
                          ])
                        ]),
                        vue.createElementVNode("text", { class: "mb-2 text-xl font-bold text-text" }, "还没有绑定另一半"),
                        vue.createElementVNode("text", { class: "mb-8 text-center text-sm text-text-muted" }, "邀请 TA 一起开始甜蜜之旅吧"),
                        vue.createVNode(_component_wd_button, {
                          type: "primary",
                          size: "large",
                          round: "",
                          "custom-class": "!bg-primary !shadow-lg",
                          onClick: goToBind
                        }, {
                          default: vue.withCtx(() => [
                            vue.createTextVNode(" 去绑定 ")
                          ]),
                          _: 1
                          /* STABLE */
                        })
                      ])
                    ],
                    2112
                    /* STABLE_FRAGMENT, DEV_ROOT_FRAGMENT */
                  )) : (vue.openBlock(), vue.createElementBlock(
                    vue.Fragment,
                    { key: 2 },
                    [
                      vue.createCommentVNode(" 已绑定状态 "),
                      vue.createElementVNode("view", { class: "px-4 pt-6" }, [
                        vue.createCommentVNode(" 情侣天数卡片 - 核心展示 "),
                        vue.createElementVNode("view", { class: "gradient-card mb-4 overflow-hidden p-6 text-white soft-shadow" }, [
                          vue.createElementVNode("view", { class: "relative" }, [
                            vue.createCommentVNode(" 装饰元素 "),
                            vue.createElementVNode("view", { class: "absolute -right-4 -top-4 h-24 w-24 rounded-full bg-white/10" }),
                            vue.createElementVNode("view", { class: "absolute -bottom-6 -left-6 h-20 w-20 rounded-full bg-white/10" }),
                            vue.createElementVNode("view", { class: "relative z-10" }, [
                              vue.createElementVNode("view", { class: "mb-1 flex items-baseline justify-center gap-1" }, [
                                vue.createElementVNode(
                                  "text",
                                  { class: "text-5xl font-bold" },
                                  vue.toDisplayString(vue.unref(togetherDays)),
                                  1
                                  /* TEXT */
                                ),
                                vue.createElementVNode("text", { class: "text-lg opacity-80" }, "天")
                              ]),
                              vue.createElementVNode("text", { class: "block text-center text-sm opacity-90" }, "在一起的每一天都是情人节"),
                              vue.unref(anniversaryCountdown) !== null ? (vue.openBlock(), vue.createElementBlock("view", {
                                key: 0,
                                class: "mt-4 rounded-xl bg-white/20 px-4 py-2.5 text-center backdrop-blur-sm"
                              }, [
                                vue.createElementVNode("text", { class: "i-carbon-calendar mr-1 align-middle" }),
                                vue.createElementVNode("text", { class: "text-sm" }, [
                                  vue.createTextVNode(" 距离纪念日还有 "),
                                  vue.createElementVNode(
                                    "text",
                                    { class: "font-bold" },
                                    vue.toDisplayString(vue.unref(anniversaryCountdown)),
                                    1
                                    /* TEXT */
                                  ),
                                  vue.createTextVNode(" 天 ")
                                ])
                              ])) : vue.createCommentVNode("v-if", true)
                            ])
                          ])
                        ]),
                        vue.createCommentVNode(" 积分概览卡片 "),
                        vue.createElementVNode("view", { class: "glass-card mb-4 p-5 soft-shadow" }, [
                          vue.createElementVNode("view", { class: "mb-4 flex items-center justify-between" }, [
                            vue.createElementVNode("view", { class: "flex items-center gap-2" }, [
                              vue.createElementVNode("view", { class: "h-8 w-8 rounded-full bg-accent/10 center" }, [
                                vue.createElementVNode("text", { class: "i-carbon-star-filled text-lg text-accent" })
                              ]),
                              vue.createElementVNode("text", { class: "text-base font-bold text-text" }, "我的积分")
                            ]),
                            vue.createElementVNode(
                              "text",
                              { class: "text-2xl font-bold text-accent" },
                              vue.toDisplayString(vue.unref(pointsStore).balance.balance),
                              1
                              /* TEXT */
                            )
                          ]),
                          vue.createElementVNode("view", { class: "flex rounded-xl bg-romantic-blush/50 p-3" }, [
                            vue.createElementVNode("view", { class: "flex-1 text-center" }, [
                              vue.createElementVNode(
                                "text",
                                { class: "block text-lg font-bold text-success" },
                                vue.toDisplayString(vue.unref(pointsStore).balance.totalEarned),
                                1
                                /* TEXT */
                              ),
                              vue.createElementVNode("text", { class: "text-xs text-text-muted" }, "累计获得")
                            ]),
                            vue.createElementVNode("view", { class: "w-px bg-romantic-peach" }),
                            vue.createElementVNode("view", { class: "flex-1 text-center" }, [
                              vue.createElementVNode(
                                "text",
                                { class: "block text-lg font-bold text-danger" },
                                vue.toDisplayString(vue.unref(pointsStore).balance.totalSpent),
                                1
                                /* TEXT */
                              ),
                              vue.createElementVNode("text", { class: "text-xs text-text-muted" }, "累计消费")
                            ])
                          ])
                        ]),
                        vue.createCommentVNode(" 快捷入口 "),
                        vue.createElementVNode("view", { class: "grid grid-cols-2 gap-3" }, [
                          vue.createElementVNode("view", {
                            class: "glass-card flex flex-col items-center py-6 soft-shadow active:scale-98 transition-transform cursor-pointer",
                            onClick: goToTask
                          }, [
                            vue.createElementVNode("view", { class: "mb-3 h-14 w-14 rounded-2xl bg-gradient-to-br from-blue-400 to-blue-500 center shadow-md" }, [
                              vue.createElementVNode("text", { class: "i-carbon-task text-2xl text-white" })
                            ]),
                            vue.createElementVNode("text", { class: "text-sm font-medium text-text" }, "任务中心"),
                            vue.createElementVNode("text", { class: "mt-1 text-xs text-text-muted" }, "完成任务赚积分")
                          ]),
                          vue.createElementVNode("view", {
                            class: "glass-card flex flex-col items-center py-6 soft-shadow active:scale-98 transition-transform cursor-pointer",
                            onClick: goToGift
                          }, [
                            vue.createElementVNode("view", { class: "mb-3 h-14 w-14 rounded-2xl bg-gradient-to-br from-romantic-rose to-romantic-pink center shadow-md" }, [
                              vue.createElementVNode("text", { class: "i-carbon-gift text-2xl text-white" })
                            ]),
                            vue.createElementVNode("text", { class: "text-sm font-medium text-text" }, "礼物商城"),
                            vue.createElementVNode("text", { class: "mt-1 text-xs text-text-muted" }, "用积分兑好礼")
                          ])
                        ])
                      ])
                    ],
                    2112
                    /* STABLE_FRAGMENT, DEV_ROOT_FRAGMENT */
                  )),
                  vue.createCommentVNode(" 昵称输入弹窗 "),
                  vue.createVNode(_component_wd_popup, {
                    modelValue: vue.unref(showNicknameModal),
                    "onUpdate:modelValue": _cache[0] || (_cache[0] = ($event) => vue.isRef(showNicknameModal) ? showNicknameModal.value = $event : null),
                    position: "bottom",
                    round: "",
                    "custom-style": "padding: 0; padding-bottom: env(safe-area-inset-bottom);",
                    "z-index": 2e3
                  }, {
                    default: vue.withCtx(() => [
                      vue.createElementVNode("view", { class: "nickname-modal" }, [
                        vue.createCommentVNode(" 顶部装饰渐变 "),
                        vue.createElementVNode("view", { class: "modal-header" }, [
                          vue.createElementVNode("view", { class: "header-decoration" }, [
                            vue.createElementVNode("view", { class: "deco-circle deco-1" }),
                            vue.createElementVNode("view", { class: "deco-circle deco-2" })
                          ]),
                          vue.createElementVNode("text", { class: "header-title" }, "完善个人信息"),
                          vue.createElementVNode("text", { class: "header-subtitle" }, "设置你的昵称，开启甜蜜之旅")
                        ]),
                        vue.createCommentVNode(" 头像预览 "),
                        vue.createElementVNode("view", { class: "avatar-preview" }, [
                          vue.createElementVNode("image", {
                            src: vue.unref(tempAvatar),
                            class: "avatar-img",
                            mode: "aspectFill"
                          }, null, 8, ["src"]),
                          vue.createElementVNode("view", { class: "avatar-badge" }, [
                            vue.createElementVNode("text", { class: "i-carbon-checkmark-filled text-xs text-white" })
                          ])
                        ]),
                        vue.createCommentVNode(" 昵称输入 "),
                        vue.createElementVNode("view", { class: "input-section" }, [
                          vue.createElementVNode("view", { class: "input-wrapper" }, [
                            vue.createElementVNode("text", { class: "i-carbon-user text-lg text-gray-400 mr-3" }),
                            vue.createElementVNode("input", {
                              type: "nickname",
                              value: vue.unref(nicknameInput),
                              placeholder: "点击获取微信昵称",
                              class: "nickname-input",
                              onInput: onNicknameInput,
                              onConfirm: confirmLogin
                            }, null, 40, ["value"])
                          ]),
                          vue.createElementVNode("text", { class: "input-hint" }, "点击输入框可快速使用微信昵称")
                        ]),
                        vue.createCommentVNode(" 确认按钮 "),
                        vue.createElementVNode("view", { class: "button-section" }, [
                          vue.createElementVNode("button", {
                            class: vue.normalizeClass(["confirm-btn", { "btn-disabled": !vue.unref(nicknameInput).trim() || vue.unref(isSubmitting) }]),
                            disabled: !vue.unref(nicknameInput).trim() || vue.unref(isSubmitting),
                            onClick: confirmLogin
                          }, [
                            vue.unref(isSubmitting) ? (vue.openBlock(), vue.createElementBlock("text", {
                              key: 0,
                              class: "i-carbon-renew animate-spin mr-2"
                            })) : vue.createCommentVNode("v-if", true),
                            vue.createElementVNode(
                              "text",
                              null,
                              vue.toDisplayString(vue.unref(isSubmitting) ? "登录中..." : "确认登录"),
                              1
                              /* TEXT */
                            )
                          ], 10, ["disabled"])
                        ])
                      ])
                    ]),
                    _: 1
                    /* STABLE */
                  }, 8, ["modelValue"])
                ])
              ]),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  }));
  const PagesIndexIndex = /* @__PURE__ */ _export_sfc(_sfc_main$g, [["__scopeId", "data-v-83a5a03c"]]);
  const _sfc_main$f = {};
  function _sfc_render$1(_ctx, _cache) {
    const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
    const _component_global_ku_root = vue.resolveComponent("global-ku-root");
    return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
      default: vue.withCtx(() => [
        vue.createVNode(_component_layout_default_uni, null, {
          default: vue.withCtx(() => [
            vue.createElementVNode("view", { class: "mt-10 text-center text-green-500" }, " 关于页面 ")
          ]),
          _: 1
          /* STABLE */
        })
      ]),
      _: 1
      /* STABLE */
    });
  }
  const PagesAboutAbout = /* @__PURE__ */ _export_sfc(_sfc_main$f, [["render", _sfc_render$1]]);
  const _sfc_main$e = /* @__PURE__ */ vue.defineComponent({
    __name: "bind",
    setup(__props) {
      const coupleStore = useCoupleStore();
      const userStore = useUserStore();
      const activeTab = vue.ref("invite");
      const inviteCode = vue.ref("");
      const inviteExpiresAt = vue.ref("");
      vue.ref("");
      const loading = vue.ref(false);
      const codeDigits = vue.ref(["", "", "", "", "", ""]);
      const inputCode = vue.computed(() => codeDigits.value.join(""));
      onLoad((query) => {
        if (query == null ? void 0 : query.code) {
          activeTab.value = "bind";
          const code = String(query.code).toUpperCase().slice(0, 6);
          code.split("").forEach((char, i) => {
            if (i < 6)
              codeDigits.value[i] = char;
          });
        }
      });
      const handleDigitInput = (index, value) => {
        const char = value.replace(/[^a-zA-Z0-9]/g, "").toUpperCase().slice(-1);
        codeDigits.value[index] = char;
        if (char && index < 5) {
          vue.nextTick(() => {
            const nextInput = document.querySelector(`#code-input-${index + 1}`);
            nextInput == null ? void 0 : nextInput.focus();
          });
        }
      };
      const handleKeydown = (index, e) => {
        if (e.key === "Backspace" && !codeDigits.value[index] && index > 0) {
          vue.nextTick(() => {
            const prevInput = document.querySelector(`#code-input-${index - 1}`);
            prevInput == null ? void 0 : prevInput.focus();
          });
        }
      };
      const handlePaste = (e) => {
        var _a2, _b;
        e.preventDefault();
        const pasteData = (_b = (_a2 = e.clipboardData) == null ? void 0 : _a2.getData("text")) == null ? void 0 : _b.replace(/[^a-zA-Z0-9]/g, "").toUpperCase().slice(0, 6);
        if (pasteData) {
          pasteData.split("").forEach((char, i) => {
            if (i < 6)
              codeDigits.value[i] = char;
          });
        }
      };
      const handleGenerateInvite = () => __async(this, null, function* () {
        loading.value = true;
        try {
          const res = yield coupleStore.generateInvite();
          inviteCode.value = res.inviteCode;
          inviteExpiresAt.value = res.expiresAt;
          generateQRCode(res.inviteCode);
        } catch (e) {
          formatAppLog("error", "at pages/couple/bind.vue:79", e);
        } finally {
          loading.value = false;
        }
      });
      const generateQRCode = (code) => {
      };
      const handleCopy = () => {
        if (!inviteCode.value)
          return;
        uni.setClipboardData({
          data: inviteCode.value,
          success: () => {
            uni.showToast({ title: "已复制", icon: "success" });
          }
        });
      };
      const handleBind = () => __async(this, null, function* () {
        if (!inputCode.value || inputCode.value.length !== 6) {
          uni.showToast({ title: "请输入6位邀请码", icon: "none" });
          return;
        }
        loading.value = true;
        try {
          yield coupleStore.bind(inputCode.value);
          uni.showToast({ title: "绑定成功", icon: "success" });
          setTimeout(() => {
            uni.switchTab({ url: "/pages/index/index" });
          }, 1500);
        } catch (e) {
          formatAppLog("error", "at pages/couple/bind.vue:146", e);
        } finally {
          loading.value = false;
        }
      });
      const formattedExpires = vue.computed(() => {
        if (!inviteExpiresAt.value)
          return "";
        const date = new Date(inviteExpiresAt.value);
        return `${date.getMonth() + 1}月${date.getDate()}日 ${date.getHours()}:${String(date.getMinutes()).padStart(2, "0")}`;
      });
      onShareAppMessage(() => {
        var _a2;
        return {
          title: `${((_a2 = userStore.userInfo) == null ? void 0 : _a2.nickname) || "我"}邀请你成为情侣`,
          path: `/pages/couple/bind?code=${inviteCode.value}`
        };
      });
      return (_ctx, _cache) => {
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => [
                vue.createElementVNode("view", { class: "min-h-screen bg-gradient-to-b from-romantic-blush via-white to-romantic-peach/30 px-5 pb-safe" }, [
                  vue.createCommentVNode(" 顶部状态栏占位 + 间距 "),
                  vue.createElementVNode("view", { class: "pt-safe" }, [
                    vue.createElementVNode("view", { class: "h-6" })
                  ]),
                  vue.createCommentVNode(" Tab 切换 "),
                  vue.createElementVNode("view", { class: "mx-auto mb-6 flex max-w-xs rounded-2xl bg-white/80 p-1.5 shadow-sm backdrop-blur-sm" }, [
                    vue.createElementVNode(
                      "view",
                      {
                        class: vue.normalizeClass(["flex-1 rounded-xl py-3 text-center text-sm transition-all cursor-pointer", vue.unref(activeTab) === "invite" ? "bg-primary text-white font-bold shadow-md" : "text-text-muted"]),
                        onClick: _cache[0] || (_cache[0] = ($event) => activeTab.value = "invite")
                      },
                      " 邀请对方 ",
                      2
                      /* CLASS */
                    ),
                    vue.createElementVNode(
                      "view",
                      {
                        class: vue.normalizeClass(["flex-1 rounded-xl py-3 text-center text-sm transition-all cursor-pointer", vue.unref(activeTab) === "bind" ? "bg-primary text-white font-bold shadow-md" : "text-text-muted"]),
                        onClick: _cache[1] || (_cache[1] = ($event) => activeTab.value = "bind")
                      },
                      " 接受邀请 ",
                      2
                      /* CLASS */
                    )
                  ]),
                  vue.createCommentVNode(" 邀请对方 "),
                  vue.unref(activeTab) === "invite" ? (vue.openBlock(), vue.createElementBlock("view", {
                    key: 0,
                    class: "flex flex-col items-center pt-4"
                  }, [
                    vue.createCommentVNode(" 图标容器 "),
                    vue.createElementVNode("view", { class: "relative mb-6" }, [
                      vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-primary/10 blur-xl scale-150" }),
                      vue.createElementVNode("view", { class: "relative h-20 w-20 rounded-full bg-gradient-to-br from-romantic-rose to-romantic-pink center shadow-lg" }, [
                        vue.createElementVNode("text", { class: "i-carbon-send-alt text-3xl text-white" })
                      ])
                    ]),
                    vue.createElementVNode("text", { class: "mb-2 text-lg font-bold text-text" }, "邀请 TA 一起"),
                    vue.createElementVNode("text", { class: "mb-6 text-sm text-text-muted" }, "生成邀请码，分享给你的另一半"),
                    vue.createCommentVNode(" 邀请码卡片 "),
                    vue.unref(inviteCode) ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 0,
                      class: "mb-6 w-full"
                    }, [
                      vue.createElementVNode("view", { class: "glass-card overflow-hidden p-6 soft-shadow" }, [
                        vue.createCommentVNode(" 二维码 - 仅H5显示 "),
                        vue.createCommentVNode(" 小程序分享提示 "),
                        vue.createCommentVNode(" 邀请码 "),
                        vue.createElementVNode("text", { class: "mb-2 block text-center text-xs text-text-muted" }, "邀请码"),
                        vue.createElementVNode("view", { class: "mb-3 flex items-center justify-center gap-3" }, [
                          vue.createElementVNode(
                            "text",
                            { class: "text-3xl font-bold tracking-[0.5em] text-primary" },
                            vue.toDisplayString(vue.unref(inviteCode)),
                            1
                            /* TEXT */
                          ),
                          vue.createElementVNode("view", {
                            class: "h-10 w-10 rounded-full bg-romantic-blush center cursor-pointer active:scale-95 transition-transform",
                            onClick: handleCopy
                          }, [
                            vue.createElementVNode("text", { class: "i-carbon-copy text-lg text-primary" })
                          ])
                        ]),
                        vue.createElementVNode("view", { class: "flex items-center justify-center gap-1 text-xs text-text-muted" }, [
                          vue.createElementVNode("text", { class: "i-carbon-time" }),
                          vue.createElementVNode(
                            "text",
                            null,
                            "有效期至 " + vue.toDisplayString(vue.unref(formattedExpires)),
                            1
                            /* TEXT */
                          )
                        ])
                      ]),
                      vue.createCommentVNode(" 分享按钮组 "),
                      vue.createElementVNode("view", { class: "mt-4 flex gap-3" }, [
                        vue.createElementVNode("button", {
                          class: "flex-1 flex items-center justify-center gap-2 rounded-xl bg-white py-3.5 text-sm font-medium text-text shadow-sm active:scale-98 transition-transform",
                          onClick: handleCopy
                        }, [
                          vue.createElementVNode("text", { class: "i-carbon-copy text-lg text-primary" }),
                          vue.createTextVNode(" 复制邀请码 ")
                        ])
                      ])
                    ])) : (vue.openBlock(), vue.createBlock(_component_wd_button, {
                      key: 1,
                      type: "primary",
                      size: "large",
                      round: "",
                      loading: vue.unref(loading),
                      "custom-class": "!bg-primary !shadow-lg !shadow-primary/30",
                      onClick: handleGenerateInvite
                    }, {
                      default: vue.withCtx(() => [
                        vue.createTextVNode(" 生成邀请码 ")
                      ]),
                      _: 1
                      /* STABLE */
                    }, 8, ["loading"])),
                    vue.unref(inviteCode) ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 2,
                      class: "mt-4"
                    }, [
                      vue.createVNode(_component_wd_button, {
                        type: "primary",
                        size: "large",
                        round: "",
                        loading: vue.unref(loading),
                        "custom-class": "!bg-white !text-primary !shadow-md",
                        onClick: handleGenerateInvite
                      }, {
                        default: vue.withCtx(() => [
                          vue.createTextVNode(" 重新生成 ")
                        ]),
                        _: 1
                        /* STABLE */
                      }, 8, ["loading"])
                    ])) : vue.createCommentVNode("v-if", true)
                  ])) : (vue.openBlock(), vue.createElementBlock(
                    vue.Fragment,
                    { key: 1 },
                    [
                      vue.createCommentVNode(" 接受邀请 "),
                      vue.createElementVNode("view", { class: "flex flex-col items-center pt-4" }, [
                        vue.createCommentVNode(" 图标容器 "),
                        vue.createElementVNode("view", { class: "relative mb-6" }, [
                          vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-primary/10 blur-xl scale-150" }),
                          vue.createElementVNode("view", { class: "relative h-20 w-20 rounded-full bg-gradient-to-br from-romantic-rose to-romantic-pink center shadow-lg" }, [
                            vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-3xl text-white" })
                          ])
                        ]),
                        vue.createElementVNode("text", { class: "mb-2 text-lg font-bold text-text" }, "接受邀请"),
                        vue.createElementVNode("text", { class: "mb-6 text-sm text-text-muted" }, "输入或扫描对方的邀请码完成绑定"),
                        vue.createCommentVNode(" 6位邀请码输入框 "),
                        vue.createElementVNode("view", { class: "mb-6 flex justify-center gap-2" }, [
                          (vue.openBlock(true), vue.createElementBlock(
                            vue.Fragment,
                            null,
                            vue.renderList(vue.unref(codeDigits), (digit, index) => {
                              return vue.openBlock(), vue.createElementBlock(
                                "view",
                                {
                                  key: index,
                                  class: vue.normalizeClass(["code-box", { "code-box-filled": digit }])
                                },
                                [
                                  vue.createElementVNode("input", {
                                    id: `code-input-${index}`,
                                    type: "text",
                                    value: digit,
                                    maxlength: 1,
                                    class: "code-input",
                                    onInput: (e) => handleDigitInput(index, e.detail.value),
                                    onKeydown: (e) => handleKeydown(index, e),
                                    onPaste: _cache[2] || (_cache[2] = (e) => handlePaste(e))
                                  }, null, 40, ["id", "value", "onInput", "onKeydown"])
                                ],
                                2
                                /* CLASS */
                              );
                            }),
                            128
                            /* KEYED_FRAGMENT */
                          ))
                        ]),
                        vue.createCommentVNode(" 确认绑定按钮 "),
                        vue.createVNode(_component_wd_button, {
                          type: "primary",
                          size: "large",
                          round: "",
                          block: "",
                          loading: vue.unref(loading),
                          disabled: vue.unref(inputCode).length !== 6,
                          "custom-class": "!bg-primary !shadow-lg !shadow-primary/30",
                          onClick: handleBind
                        }, {
                          default: vue.withCtx(() => [
                            vue.createTextVNode(" 确认绑定 ")
                          ]),
                          _: 1
                          /* STABLE */
                        }, 8, ["loading", "disabled"])
                      ])
                    ],
                    2112
                    /* STABLE_FRAGMENT, DEV_ROOT_FRAGMENT */
                  )),
                  vue.createCommentVNode(" 底部提示 "),
                  vue.createElementVNode("view", { class: "mt-8 text-center" }, [
                    vue.createElementVNode("text", { class: "text-xs text-text-muted/60" }, "绑定后可一起完成任务、兑换礼物")
                  ])
                ])
              ]),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  });
  const PagesCoupleBind = /* @__PURE__ */ _export_sfc(_sfc_main$e, [["__scopeId", "data-v-2d9291ee"]]);
  function createGift(data) {
    return http.post("/gift", data);
  }
  function setGiftPrice(giftId, data) {
    return http.patch(`/gift/${giftId}/price`, data);
  }
  function getGiftList(query) {
    return http.get("/gift", query);
  }
  function exchangeGift(giftId) {
    return http.post(`/gift/${giftId}/exchange`);
  }
  function getMyExchanges(query) {
    return http.get("/gift/exchanges/my", query);
  }
  function getGiftExchanges(query) {
    return http.get("/gift/exchanges/gift", query);
  }
  function confirmExchange(exchangeId) {
    return http.patch(`/gift/exchange/${exchangeId}/confirm`);
  }
  function receiveExchange(exchangeId) {
    return http.patch(`/gift/exchange/${exchangeId}/receive`);
  }
  function cancelExchange(exchangeId) {
    return http.patch(`/gift/exchange/${exchangeId}/cancel`);
  }
  const _sfc_main$d = /* @__PURE__ */ vue.defineComponent({
    __name: "create",
    setup(__props) {
      const form = vue.ref({
        name: "",
        description: ""
      });
      const loading = vue.ref(false);
      const handleSubmit = () => __async(this, null, function* () {
        if (!form.value.name.trim()) {
          uni.showToast({ title: "请输入礼物名称", icon: "none" });
          return;
        }
        loading.value = true;
        try {
          yield createGift({
            name: form.value.name,
            description: form.value.description || void 0
          });
          uni.showToast({ title: "创建成功", icon: "success" });
          setTimeout(() => {
            uni.navigateBack();
          }, 1500);
        } catch (e) {
          formatAppLog("error", "at pages/gift/create.vue:30", e);
        } finally {
          loading.value = false;
        }
      });
      return (_ctx, _cache) => {
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => [
                vue.createElementVNode("view", { class: "min-h-screen bg-gradient-to-b from-romantic-blush via-white to-romantic-peach/30 px-5 py-6" }, [
                  vue.createElementVNode("view", { class: "glass-card overflow-hidden p-6 soft-shadow" }, [
                    vue.createCommentVNode(" 标题 "),
                    vue.createElementVNode("view", { class: "mb-6 flex items-center gap-3" }, [
                      vue.createElementVNode("view", { class: "h-10 w-10 rounded-full bg-romantic-blush center" }, [
                        vue.createElementVNode("text", { class: "i-carbon-gift text-xl text-primary" })
                      ]),
                      vue.createElementVNode("view", null, [
                        vue.createElementVNode("text", { class: "block text-lg font-bold text-text" }, "添加礼物"),
                        vue.createElementVNode("text", { class: "text-xs text-text-muted" }, "发布后由TA设定积分价格")
                      ])
                    ]),
                    vue.createCommentVNode(" 表单 "),
                    vue.createElementVNode("view", { class: "space-y-4" }, [
                      vue.createElementVNode("view", null, [
                        vue.createElementVNode("text", { class: "mb-2 block text-sm font-medium text-text" }, "礼物名称"),
                        vue.withDirectives(vue.createElementVNode(
                          "input",
                          {
                            "onUpdate:modelValue": _cache[0] || (_cache[0] = ($event) => vue.unref(form).name = $event),
                            type: "text",
                            placeholder: "请输入礼物名称",
                            maxlength: 100,
                            class: "w-full rounded-xl border border-gray-200 bg-white px-4 py-3 text-base"
                          },
                          null,
                          512
                          /* NEED_PATCH */
                        ), [
                          [vue.vModelText, vue.unref(form).name]
                        ])
                      ]),
                      vue.createElementVNode("view", null, [
                        vue.createElementVNode("text", { class: "mb-2 block text-sm font-medium text-text" }, "详细描述"),
                        vue.withDirectives(vue.createElementVNode(
                          "textarea",
                          {
                            "onUpdate:modelValue": _cache[1] || (_cache[1] = ($event) => vue.unref(form).description = $event),
                            placeholder: "描述礼物的详细信息（如数量、规格等）",
                            maxlength: 500,
                            class: "h-24 w-full rounded-xl border border-gray-200 bg-white px-4 py-3 text-base"
                          },
                          null,
                          512
                          /* NEED_PATCH */
                        ), [
                          [vue.vModelText, vue.unref(form).description]
                        ])
                      ])
                    ]),
                    vue.createCommentVNode(" 提交按钮 "),
                    vue.createVNode(_component_wd_button, {
                      type: "primary",
                      size: "large",
                      round: "",
                      block: "",
                      loading: vue.unref(loading),
                      "custom-class": "!bg-primary !shadow-lg !shadow-primary/30 mt-6",
                      onClick: handleSubmit
                    }, {
                      default: vue.withCtx(() => [
                        vue.createTextVNode(" 发布礼物 ")
                      ]),
                      _: 1
                      /* STABLE */
                    }, 8, ["loading"]),
                    vue.createCommentVNode(" 提示 "),
                    vue.createElementVNode("view", { class: "mt-4 rounded-xl bg-romantic-blush/50 px-4 py-3" }, [
                      vue.createElementVNode("text", { class: "text-xs text-text-muted" }, "提示：礼物发布后，由你的另一半设定兑换所需积分")
                    ])
                  ])
                ])
              ]),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  });
  const _sfc_main$c = /* @__PURE__ */ vue.defineComponent({
    __name: "exchanges",
    setup(__props) {
      const activeTab = vue.ref("my");
      const myExchanges = vue.ref([]);
      const giftExchanges = vue.ref([]);
      const loading = vue.ref(false);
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
            getMyExchanges({ page: 1, pageSize: 50 }),
            getGiftExchanges({ page: 1, pageSize: 50 })
          ]);
          myExchanges.value = myRes.list;
          giftExchanges.value = giftRes.list;
        } catch (e) {
          formatAppLog("error", "at pages/gift/exchanges.vue:37", e);
        } finally {
          loading.value = false;
        }
      });
      const handleConfirm = (exchange) => __async(this, null, function* () {
        uni.showModal({
          title: "确认兑换",
          content: `确认「${exchange.giftName}」的兑换请求吗？`,
          success: (res) => __async(this, null, function* () {
            if (res.confirm) {
              try {
                yield confirmExchange(exchange.id);
                uni.showToast({ title: "已确认", icon: "success" });
                fetchExchanges();
              } catch (e) {
                formatAppLog("error", "at pages/gift/exchanges.vue:57", e);
              }
            }
          })
        });
      });
      const handleReceive = (exchange) => __async(this, null, function* () {
        uni.showModal({
          title: "确认收到",
          content: `确认收到「${exchange.giftName}」吗？`,
          success: (res) => __async(this, null, function* () {
            if (res.confirm) {
              try {
                yield receiveExchange(exchange.id);
                uni.showToast({ title: "已确认收到", icon: "success" });
                fetchExchanges();
              } catch (e) {
                formatAppLog("error", "at pages/gift/exchanges.vue:77", e);
              }
            }
          })
        });
      });
      const handleCancel = (exchange) => __async(this, null, function* () {
        uni.showModal({
          title: "取消兑换",
          content: `确定取消兑换「${exchange.giftName}」吗？积分将会退还。`,
          success: (res) => __async(this, null, function* () {
            if (res.confirm) {
              try {
                yield cancelExchange(exchange.id);
                uni.showToast({ title: "已取消", icon: "success" });
                fetchExchanges();
              } catch (e) {
                formatAppLog("error", "at pages/gift/exchanges.vue:97", e);
              }
            }
          })
        });
      });
      onLoad(() => {
        fetchExchanges();
      });
      return (_ctx, _cache) => {
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => [
                vue.createElementVNode("view", { class: "min-h-screen bg-gradient-to-b from-romantic-blush via-white to-romantic-peach/30 pb-safe" }, [
                  vue.createCommentVNode(" Tab 切换 "),
                  vue.createElementVNode("view", { class: "mx-auto mx-4 mb-4 mt-4 flex max-w-xs rounded-2xl bg-white/80 p-1.5 shadow-sm backdrop-blur-sm" }, [
                    vue.createElementVNode(
                      "view",
                      {
                        class: vue.normalizeClass(["flex-1 rounded-xl py-3 text-center text-sm transition-all cursor-pointer", vue.unref(activeTab) === "my" ? "bg-primary text-white font-bold shadow-md" : "text-text-muted"]),
                        onClick: _cache[0] || (_cache[0] = ($event) => activeTab.value = "my")
                      },
                      " 我兑换的 ",
                      2
                      /* CLASS */
                    ),
                    vue.createElementVNode(
                      "view",
                      {
                        class: vue.normalizeClass(["flex-1 rounded-xl py-3 text-center text-sm transition-all cursor-pointer", vue.unref(activeTab) === "gift" ? "bg-primary text-white font-bold shadow-md" : "text-text-muted"]),
                        onClick: _cache[1] || (_cache[1] = ($event) => activeTab.value = "gift")
                      },
                      " 我发布的 ",
                      2
                      /* CLASS */
                    )
                  ]),
                  vue.createCommentVNode(" 我兑换的 "),
                  vue.unref(activeTab) === "my" ? (vue.openBlock(), vue.createElementBlock("view", {
                    key: 0,
                    class: "px-4"
                  }, [
                    vue.unref(myExchanges).length === 0 && !vue.unref(loading) ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 0,
                      class: "flex flex-col items-center py-16"
                    }, [
                      vue.createElementVNode("view", { class: "mb-4 h-16 w-16 rounded-full bg-romantic-peach/50 center" }, [
                        vue.createElementVNode("text", { class: "i-carbon-gift text-3xl text-text-muted" })
                      ]),
                      vue.createElementVNode("text", { class: "text-sm text-text-muted" }, "暂无兑换记录")
                    ])) : vue.createCommentVNode("v-if", true),
                    (vue.openBlock(true), vue.createElementBlock(
                      vue.Fragment,
                      null,
                      vue.renderList(vue.unref(myExchanges), (exchange) => {
                        return vue.openBlock(), vue.createElementBlock("view", {
                          key: exchange.id,
                          class: "glass-card mb-3 overflow-hidden p-4 soft-shadow"
                        }, [
                          vue.createElementVNode("view", { class: "mb-2 flex items-center justify-between" }, [
                            vue.createElementVNode(
                              "text",
                              { class: "font-bold text-text" },
                              vue.toDisplayString(exchange.giftName),
                              1
                              /* TEXT */
                            ),
                            vue.createElementVNode(
                              "text",
                              {
                                class: vue.normalizeClass(["text-sm", statusColors[exchange.status]])
                              },
                              vue.toDisplayString(statusLabels[exchange.status]),
                              3
                              /* TEXT, CLASS */
                            )
                          ]),
                          vue.createElementVNode("view", { class: "mb-2 flex items-center justify-between" }, [
                            vue.createElementVNode("view", { class: "flex items-center gap-1" }, [
                              vue.createElementVNode("text", { class: "i-carbon-star-filled text-xs text-accent" }),
                              vue.createElementVNode(
                                "text",
                                { class: "text-sm text-accent" },
                                vue.toDisplayString(exchange.pointsCost) + " 积分",
                                1
                                /* TEXT */
                              )
                            ]),
                            vue.createElementVNode(
                              "text",
                              { class: "text-xs text-text-muted" },
                              vue.toDisplayString(new Date(exchange.createdAt).toLocaleDateString()),
                              1
                              /* TEXT */
                            )
                          ]),
                          vue.createCommentVNode(" 状态流转说明 "),
                          exchange.status === "pending" ? (vue.openBlock(), vue.createElementBlock("view", {
                            key: 0,
                            class: "mt-3 rounded-xl bg-orange-50 px-3 py-2"
                          }, [
                            vue.createElementVNode("text", { class: "text-xs text-orange-600" }, "等待对方确认兑换请求")
                          ])) : vue.createCommentVNode("v-if", true),
                          exchange.status === "confirmed" ? (vue.openBlock(), vue.createElementBlock("view", {
                            key: 1,
                            class: "mt-3 flex gap-2"
                          }, [
                            vue.createVNode(_component_wd_button, {
                              size: "small",
                              type: "primary",
                              block: "",
                              onClick: ($event) => handleReceive(exchange)
                            }, {
                              default: vue.withCtx(() => [
                                vue.createTextVNode(" 确认收到 ")
                              ]),
                              _: 2
                              /* DYNAMIC */
                            }, 1032, ["onClick"])
                          ])) : vue.createCommentVNode("v-if", true),
                          exchange.status === "completed" ? (vue.openBlock(), vue.createElementBlock("view", {
                            key: 2,
                            class: "mt-3 rounded-xl bg-green-50 px-3 py-2"
                          }, [
                            vue.createElementVNode("text", { class: "text-xs text-green-600" }, "已完成，感谢使用！")
                          ])) : vue.createCommentVNode("v-if", true)
                        ]);
                      }),
                      128
                      /* KEYED_FRAGMENT */
                    ))
                  ])) : (vue.openBlock(), vue.createElementBlock(
                    vue.Fragment,
                    { key: 1 },
                    [
                      vue.createCommentVNode(" 我发布的商品兑换记录 "),
                      vue.createElementVNode("view", { class: "px-4" }, [
                        vue.unref(giftExchanges).length === 0 && !vue.unref(loading) ? (vue.openBlock(), vue.createElementBlock("view", {
                          key: 0,
                          class: "flex flex-col items-center py-16"
                        }, [
                          vue.createElementVNode("view", { class: "mb-4 h-16 w-16 rounded-full bg-romantic-peach/50 center" }, [
                            vue.createElementVNode("text", { class: "i-carbon-gift text-3xl text-text-muted" })
                          ]),
                          vue.createElementVNode("text", { class: "text-sm text-text-muted" }, "暂无兑换请求")
                        ])) : vue.createCommentVNode("v-if", true),
                        (vue.openBlock(true), vue.createElementBlock(
                          vue.Fragment,
                          null,
                          vue.renderList(vue.unref(giftExchanges), (exchange) => {
                            return vue.openBlock(), vue.createElementBlock("view", {
                              key: exchange.id,
                              class: "glass-card mb-3 overflow-hidden p-4 soft-shadow"
                            }, [
                              vue.createElementVNode("view", { class: "mb-2 flex items-center justify-between" }, [
                                vue.createElementVNode(
                                  "text",
                                  { class: "font-bold text-text" },
                                  vue.toDisplayString(exchange.giftName),
                                  1
                                  /* TEXT */
                                ),
                                vue.createElementVNode(
                                  "text",
                                  {
                                    class: vue.normalizeClass(["text-sm", statusColors[exchange.status]])
                                  },
                                  vue.toDisplayString(statusLabels[exchange.status]),
                                  3
                                  /* TEXT, CLASS */
                                )
                              ]),
                              vue.createElementVNode("view", { class: "mb-2 flex items-center justify-between" }, [
                                vue.createElementVNode("view", { class: "flex items-center gap-1" }, [
                                  vue.createElementVNode("text", { class: "i-carbon-star-filled text-xs text-accent" }),
                                  vue.createElementVNode(
                                    "text",
                                    { class: "text-sm text-accent" },
                                    vue.toDisplayString(exchange.pointsCost) + " 积分",
                                    1
                                    /* TEXT */
                                  )
                                ]),
                                vue.createElementVNode(
                                  "text",
                                  { class: "text-xs text-text-muted" },
                                  vue.toDisplayString(new Date(exchange.createdAt).toLocaleDateString()),
                                  1
                                  /* TEXT */
                                )
                              ]),
                              vue.createCommentVNode(" 待确认状态 "),
                              exchange.status === "pending" ? (vue.openBlock(), vue.createElementBlock("view", {
                                key: 0,
                                class: "mt-3 flex gap-2"
                              }, [
                                vue.createVNode(_component_wd_button, {
                                  size: "small",
                                  type: "primary",
                                  class: "flex-1",
                                  onClick: ($event) => handleConfirm(exchange)
                                }, {
                                  default: vue.withCtx(() => [
                                    vue.createTextVNode(" 确认兑换 ")
                                  ]),
                                  _: 2
                                  /* DYNAMIC */
                                }, 1032, ["onClick"]),
                                vue.createVNode(_component_wd_button, {
                                  size: "small",
                                  type: "text",
                                  onClick: ($event) => handleCancel(exchange)
                                }, {
                                  default: vue.withCtx(() => [
                                    vue.createTextVNode(" 拒绝 ")
                                  ]),
                                  _: 2
                                  /* DYNAMIC */
                                }, 1032, ["onClick"])
                              ])) : vue.createCommentVNode("v-if", true),
                              vue.createCommentVNode(" 已确认状态 "),
                              exchange.status === "confirmed" ? (vue.openBlock(), vue.createElementBlock("view", {
                                key: 1,
                                class: "mt-3 rounded-xl bg-blue-50 px-3 py-2"
                              }, [
                                vue.createElementVNode("text", { class: "text-xs text-blue-600" }, "已确认，等待对方确认收到")
                              ])) : vue.createCommentVNode("v-if", true),
                              vue.createCommentVNode(" 已完成状态 "),
                              exchange.status === "completed" ? (vue.openBlock(), vue.createElementBlock("view", {
                                key: 2,
                                class: "mt-3 rounded-xl bg-green-50 px-3 py-2"
                              }, [
                                vue.createElementVNode("text", { class: "text-xs text-green-600" }, "已完成")
                              ])) : vue.createCommentVNode("v-if", true)
                            ]);
                          }),
                          128
                          /* KEYED_FRAGMENT */
                        ))
                      ])
                    ],
                    2112
                    /* STABLE_FRAGMENT, DEV_ROOT_FRAGMENT */
                  ))
                ])
              ]),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  });
  function useTouch() {
    const direction = vue.ref("");
    const deltaX = vue.ref(0);
    const deltaY = vue.ref(0);
    const offsetX = vue.ref(0);
    const offsetY = vue.ref(0);
    const startX = vue.ref(0);
    const startY = vue.ref(0);
    function touchStart(event) {
      const touch = event.touches[0];
      direction.value = "";
      deltaX.value = 0;
      deltaY.value = 0;
      offsetX.value = 0;
      offsetY.value = 0;
      startX.value = touch.clientX;
      startY.value = touch.clientY;
    }
    function touchMove(event) {
      const touch = event.touches[0];
      deltaX.value = touch.clientX - startX.value;
      deltaY.value = touch.clientY - startY.value;
      offsetX.value = Math.abs(deltaX.value);
      offsetY.value = Math.abs(deltaY.value);
      direction.value = offsetX.value > offsetY.value ? "horizontal" : offsetX.value < offsetY.value ? "vertical" : "";
    }
    return {
      touchStart,
      touchMove,
      direction,
      deltaX,
      deltaY,
      offsetX,
      offsetY,
      startX,
      startY
    };
  }
  const sliderProps = __spreadProps(__spreadValues({}, baseProps), {
    /**
     * 自定义最小值的样式类名
     * 类型: string
     * 默认值: ''
     */
    customMinClass: makeStringProp(""),
    /**
     * 自定义最大值的样式类名
     * 类型: string
     * 默认值: ''
     */
    customMaxClass: makeStringProp(""),
    /**
     * 是否隐藏左右的最大最小值
     * 类型: boolean
     * 默认值: false
     */
    hideMinMax: makeBooleanProp(false),
    /**
     * 是否隐藏当前滑块值
     * 类型: boolean
     * 默认值: false
     */
    hideLabel: makeBooleanProp(false),
    /**
     * 是否禁用滑块
     * 类型: boolean
     * 默认值: false
     */
    disabled: makeBooleanProp(false),
    /**
     * 进度条未激活的背景颜色
     * 类型: string
     * 默认值: '#e5e5e5'
     */
    inactiveColor: makeStringProp("#e5e5e5"),
    /**
     * 进度条激活的背景颜色
     * 类型: string
     * 默认值: ''
     */
    activeColor: makeStringProp(""),
    /**
     * 滑块的最大值
     * 类型: number
     * 默认值: 100
     */
    max: makeNumberProp(100),
    /**
     * 滑块的最小值
     * 类型: number
     * 默认值: 0
     */
    min: makeNumberProp(0),
    /**
     * 滑块的步进值
     * 类型: number
     * 默认值: 1
     */
    step: makeNumberProp(1),
    /**
     * 滑块的值，如果为数组，则为双向滑块
     * 类型: number | number[]
     * 默认值: 0
     */
    modelValue: {
      type: [Number, Array],
      default: 0
    }
  });
  const __default__$2 = {
    name: "wd-slider",
    options: {
      addGlobalClass: true,
      virtualHost: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$b = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__$2), {
    props: sliderProps,
    emits: ["dragstart", "dragmove", "dragend", "update:modelValue"],
    setup(__props, { expose: __expose, emit: __emit }) {
      const props = __props;
      const emit = __emit;
      const sliderBarWrapperId = vue.ref(`sliderBarWrapperId${uuid()}`);
      const touch = useTouch();
      const touchIndex = vue.ref(0);
      const { proxy } = vue.getCurrentInstance();
      const trackWidth = vue.ref(0);
      const trackLeft = vue.ref(0);
      const minProp = vue.computed(() => props.min);
      const maxProp = vue.computed(() => props.max);
      const stepProp = vue.computed(() => {
        if (props.step <= 0) {
          console.warn("[wot ui] warning(wd-slider): step must be greater than 0");
          return 1;
        }
        return props.step;
      });
      const startValue = vue.ref(0);
      const modelValue = vue.ref(getInitValue());
      const isRange = vue.computed(() => isArray(modelValue.value));
      const scope = vue.computed(() => maxProp.value - minProp.value);
      const firstValue = vue.computed(() => isRange.value ? modelValue.value[0] : modelValue.value);
      const secondValue = vue.computed(() => isRange.value ? modelValue.value[1] : 0);
      const rootClass = vue.computed(() => {
        return `wd-slider ${!props.hideLabel ? "wd-slider__has-label" : ""} ${props.disabled ? "wd-slider--disabled" : ""} ${props.customClass}`;
      });
      const sliderButtonStyle = vue.computed(() => {
        return objToStyle({
          visibility: !props.disabled ? "visible" : "hidden"
        });
      });
      const wrapperStyle = vue.computed(() => {
        const style = {};
        if (props.inactiveColor) {
          style.background = props.inactiveColor;
        }
        return objToStyle(style);
      });
      const barStyle = vue.computed(() => {
        const style = {};
        if (scope.value === 0)
          return objToStyle(style);
        if (isRange.value) {
          const [left, right] = normalizeRangeValues(modelValue.value);
          style.width = `${(right - left) * 100 / scope.value}%`;
          style.left = `${(left - minProp.value) * 100 / scope.value}%`;
        } else {
          style.width = `${(modelValue.value - minProp.value) * 100 / scope.value}%`;
          style.left = "0";
        }
        if (props.activeColor) {
          style.background = props.activeColor;
        }
        return objToStyle(style);
      });
      vue.watch(
        () => props.modelValue,
        (newValue) => {
          if (!isEqual(newValue, modelValue.value)) {
            modelValue.value = getInitValue();
          }
        },
        { deep: true }
      );
      vue.watch(modelValue, (newVal) => {
        emit("update:modelValue", newVal);
      });
      vue.onMounted(() => {
        initSlider();
      });
      function isDisabled() {
        return props.disabled;
      }
      function clamp(value, min, max) {
        return Math.min(Math.max(value, min), max);
      }
      function initSlider() {
        getRect(`#${sliderBarWrapperId.value}`, false, proxy).then((data) => {
          trackWidth.value = Number(data.width);
          trackLeft.value = Number(data.left);
        });
      }
      function getInitValue() {
        if (isArray(props.modelValue)) {
          return normalizeRangeValues(props.modelValue);
        } else {
          return clamp(props.modelValue, minProp.value, maxProp.value);
        }
      }
      function normalizeRangeValues(value) {
        if (!Array.isArray(value) || value.length < 2) {
          console.warn("[wot ui] warning(wd-slider): range value should be an array with at least 2 elements");
          return [minProp.value, maxProp.value];
        }
        const left = clamp(value[0], minProp.value, maxProp.value);
        const right = clamp(value[1], minProp.value, maxProp.value);
        return left > right ? [right, left] : [left, right];
      }
      function snapValueToStep(value) {
        value = clamp(value, minProp.value, maxProp.value);
        const steps = Math.round((value - minProp.value) / stepProp.value);
        return parseFloat((minProp.value + steps * stepProp.value).toFixed(10));
      }
      function updateValue(value) {
        let newValue = deepClone(value);
        if (isArray(value)) {
          newValue = normalizeRangeValues(value).map((v) => snapValueToStep(v));
        } else {
          newValue = snapValueToStep(value);
        }
        if (!isEqual(newValue, modelValue.value)) {
          modelValue.value = newValue;
        }
      }
      function onSliderTouchStart(event, index) {
        if (isDisabled())
          return;
        touchIndex.value = index;
        touch.touchStart(event);
        startValue.value = deepClone(modelValue.value);
        emit("dragstart", { value: modelValue.value });
      }
      function onSliderTouchMove(event) {
        if (isDisabled())
          return;
        touch.touchMove(event);
        const diff = touch.deltaX.value / trackWidth.value * scope.value;
        let newValue = deepClone(startValue.value);
        if (isArray(newValue)) {
          newValue[touchIndex.value] += diff;
        } else {
          newValue = newValue + diff;
        }
        updateValue(newValue);
        emit("dragmove", { value: modelValue.value });
      }
      function onSliderTouchEnd() {
        if (isDisabled())
          return;
        emit("dragend", { value: modelValue.value });
      }
      __expose({
        initSlider
      });
      return (_ctx, _cache) => {
        return vue.openBlock(), vue.createElementBlock(
          "view",
          {
            class: vue.normalizeClass(rootClass.value),
            style: vue.normalizeStyle(_ctx.customStyle)
          },
          [
            !_ctx.hideMinMax ? (vue.openBlock(), vue.createElementBlock(
              "view",
              {
                key: 0,
                class: vue.normalizeClass(`wd-slider__label-min ${_ctx.customMinClass}`)
              },
              vue.toDisplayString(minProp.value),
              3
              /* TEXT, CLASS */
            )) : vue.createCommentVNode("v-if", true),
            vue.createElementVNode("view", {
              class: "wd-slider__bar-wrapper",
              style: vue.normalizeStyle(wrapperStyle.value),
              id: sliderBarWrapperId.value
            }, [
              vue.createElementVNode(
                "view",
                {
                  class: "wd-slider__bar",
                  style: vue.normalizeStyle(barStyle.value)
                },
                [
                  isRange.value ? (vue.openBlock(), vue.createElementBlock(
                    vue.Fragment,
                    { key: 0 },
                    [
                      vue.createCommentVNode(" 左边滑块 "),
                      vue.createElementVNode(
                        "view",
                        {
                          class: "wd-slider__button-wrapper wd-slider__button-wrapper--left",
                          style: vue.normalizeStyle(sliderButtonStyle.value),
                          onTouchstart: _cache[0] || (_cache[0] = (event) => onSliderTouchStart(event, 0)),
                          onTouchmove: onSliderTouchMove,
                          onTouchend: onSliderTouchEnd,
                          onTouchcancel: onSliderTouchEnd
                        },
                        [
                          !_ctx.hideLabel ? (vue.openBlock(), vue.createElementBlock(
                            "view",
                            {
                              key: 0,
                              class: "wd-slider__label"
                            },
                            vue.toDisplayString(firstValue.value),
                            1
                            /* TEXT */
                          )) : vue.createCommentVNode("v-if", true),
                          vue.createElementVNode("view", { class: "wd-slider__button" })
                        ],
                        36
                        /* STYLE, NEED_HYDRATION */
                      ),
                      vue.createCommentVNode(" 右边滑块 "),
                      vue.createElementVNode(
                        "view",
                        {
                          class: "wd-slider__button-wrapper wd-slider__button-wrapper--right",
                          style: vue.normalizeStyle(sliderButtonStyle.value),
                          onTouchstart: _cache[1] || (_cache[1] = (event) => onSliderTouchStart(event, 1)),
                          onTouchmove: onSliderTouchMove,
                          onTouchend: onSliderTouchEnd,
                          onTouchcancel: onSliderTouchEnd
                        },
                        [
                          !_ctx.hideLabel ? (vue.openBlock(), vue.createElementBlock(
                            "view",
                            {
                              key: 0,
                              class: "wd-slider__label"
                            },
                            vue.toDisplayString(secondValue.value),
                            1
                            /* TEXT */
                          )) : vue.createCommentVNode("v-if", true),
                          vue.createElementVNode("view", { class: "wd-slider__button" })
                        ],
                        36
                        /* STYLE, NEED_HYDRATION */
                      )
                    ],
                    64
                    /* STABLE_FRAGMENT */
                  )) : (vue.openBlock(), vue.createElementBlock(
                    "view",
                    {
                      key: 1,
                      class: "wd-slider__button-wrapper",
                      style: vue.normalizeStyle(sliderButtonStyle.value),
                      onTouchstart: _cache[2] || (_cache[2] = (event) => onSliderTouchStart(event, 0)),
                      onTouchmove: onSliderTouchMove,
                      onTouchend: onSliderTouchEnd,
                      onTouchcancel: onSliderTouchEnd
                    },
                    [
                      !_ctx.hideLabel ? (vue.openBlock(), vue.createElementBlock(
                        "view",
                        {
                          key: 0,
                          class: "wd-slider__label"
                        },
                        vue.toDisplayString(firstValue.value),
                        1
                        /* TEXT */
                      )) : vue.createCommentVNode("v-if", true),
                      vue.createElementVNode("view", { class: "wd-slider__button" })
                    ],
                    36
                    /* STYLE, NEED_HYDRATION */
                  ))
                ],
                4
                /* STYLE */
              )
            ], 12, ["id"]),
            !_ctx.hideMinMax ? (vue.openBlock(), vue.createElementBlock(
              "view",
              {
                key: 1,
                class: vue.normalizeClass(`wd-slider__label-max ${_ctx.customMaxClass}`)
              },
              vue.toDisplayString(maxProp.value),
              3
              /* TEXT, CLASS */
            )) : vue.createCommentVNode("v-if", true)
          ],
          6
          /* CLASS, STYLE */
        );
      };
    }
  }));
  const __easycom_2 = /* @__PURE__ */ _export_sfc(_sfc_main$b, [["__scopeId", "data-v-cbd7be3a"]]);
  const _sfc_main$a = /* @__PURE__ */ vue.defineComponent({
    __name: "gift",
    setup(__props) {
      const coupleStore = useCoupleStore();
      const pointsStore = usePointsStore();
      const tokenStore = useTokenStore();
      const userStore = useUserStore();
      const giftList = vue.ref([]);
      const loading = vue.ref(false);
      const showPriceModal = vue.ref(false);
      const pricingGift = vue.ref(null);
      const priceInput = vue.ref(50);
      const priceLoading = vue.ref(false);
      const myGifts = vue.computed(
        () => giftList.value.filter((g) => {
          var _a2;
          return String(g.creatorId) === String((_a2 = userStore.userInfo) == null ? void 0 : _a2.userId);
        })
      );
      const pendingPriceGifts = vue.computed(
        () => giftList.value.filter(
          (g) => {
            var _a2;
            return String(g.creatorId) !== String((_a2 = userStore.userInfo) == null ? void 0 : _a2.userId) && (!g.pointsCost || g.pointsCost === 0);
          }
        )
      );
      const exchangeableGifts = vue.computed(
        () => giftList.value.filter(
          (g) => {
            var _a2;
            return String(g.creatorId) !== String((_a2 = userStore.userInfo) == null ? void 0 : _a2.userId) && g.pointsCost > 0;
          }
        )
      );
      const fetchGifts = () => __async(this, null, function* () {
        if (!coupleStore.isBound)
          return;
        loading.value = true;
        try {
          const res = yield getGiftList({ page: 1, pageSize: 50 });
          giftList.value = res.list;
          yield pointsStore.fetchBalance();
        } catch (e) {
          formatAppLog("error", "at pages/gift/gift.vue:53", e);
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
          yield setGiftPrice(pricingGift.value.id, { pointsCost: priceInput.value });
          uni.showToast({ title: "定价成功", icon: "success" });
          showPriceModal.value = false;
          fetchGifts();
        } catch (e) {
          formatAppLog("error", "at pages/gift/gift.vue:79", e);
        } finally {
          priceLoading.value = false;
        }
      });
      const handleExchange = (gift) => __async(this, null, function* () {
        if (pointsStore.balance.balance < gift.pointsCost) {
          uni.showToast({ title: "积分不足", icon: "none" });
          return;
        }
        uni.showModal({
          title: "确认兑换",
          content: `确定要花费 ${gift.pointsCost} 积分兑换「${gift.name}」吗？`,
          success: (res) => __async(this, null, function* () {
            if (res.confirm) {
              try {
                yield exchangeGift(gift.id);
                uni.showToast({ title: "兑换成功，等待对方确认", icon: "success" });
                fetchGifts();
              } catch (e) {
                formatAppLog("error", "at pages/gift/gift.vue:103", e);
              }
            }
          })
        });
      });
      const goCreate = () => {
        uni.navigateTo({ url: "/pages/gift/create" });
      };
      const goExchanges = () => {
        uni.navigateTo({ url: "/pages/gift/exchanges" });
      };
      const goToBind = () => {
        uni.navigateTo({ url: "/pages/couple/bind" });
      };
      onShow(() => {
        tokenStore.updateNowTime();
        fetchGifts();
      });
      return (_ctx, _cache) => {
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_wd_slider = resolveEasycom(vue.resolveDynamicComponent("wd-slider"), __easycom_2);
        const _component_wd_popup = resolveEasycom(vue.resolveDynamicComponent("wd-popup"), __easycom_2$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => [
                vue.createElementVNode("view", { class: "min-h-screen bg-gradient-to-b from-romantic-blush via-white to-romantic-peach/30 pb-safe" }, [
                  vue.createCommentVNode(" 未登录提示 "),
                  !vue.unref(tokenStore).hasLogin ? (vue.openBlock(), vue.createElementBlock("view", {
                    key: 0,
                    class: "flex min-h-[70vh] flex-col items-center justify-center px-8"
                  }, [
                    vue.createElementVNode("view", { class: "relative mb-8 h-32 w-32" }, [
                      vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-gradient-to-br from-romantic-rose/20 to-romantic-pink/20 animate-pulse" }),
                      vue.createElementVNode("view", { class: "absolute inset-2 rounded-full bg-gradient-to-br from-romantic-rose/30 to-romantic-pink/30" }),
                      vue.createElementVNode("view", { class: "absolute inset-0 center" }, [
                        vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-6xl text-primary" })
                      ])
                    ]),
                    vue.createElementVNode("text", { class: "mb-2 text-xl font-bold text-text" }, "请先登录"),
                    vue.createElementVNode("text", { class: "mb-8 text-center text-sm text-text-muted" }, "登录后可用积分兑换礼物")
                  ])) : !vue.unref(coupleStore).isBound ? (vue.openBlock(), vue.createElementBlock(
                    vue.Fragment,
                    { key: 1 },
                    [
                      vue.createCommentVNode(" 未绑定提示 "),
                      vue.createElementVNode("view", { class: "flex min-h-[70vh] flex-col items-center justify-center px-8" }, [
                        vue.createElementVNode("view", { class: "relative mb-8 h-32 w-32" }, [
                          vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-gradient-to-br from-romantic-rose/20 to-romantic-pink/20 animate-pulse" }),
                          vue.createElementVNode("view", { class: "absolute inset-2 rounded-full bg-gradient-to-br from-romantic-rose/30 to-romantic-pink/30" }),
                          vue.createElementVNode("view", { class: "absolute inset-0 center" }, [
                            vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-6xl text-primary" })
                          ])
                        ]),
                        vue.createElementVNode("text", { class: "mb-2 text-xl font-bold text-text" }, "还没有绑定另一半"),
                        vue.createElementVNode("text", { class: "mb-8 text-center text-sm text-text-muted" }, "绑定后可用积分兑换礼物"),
                        vue.createVNode(_component_wd_button, {
                          type: "primary",
                          size: "large",
                          round: "",
                          "custom-class": "!bg-primary !shadow-lg",
                          onClick: goToBind
                        }, {
                          default: vue.withCtx(() => [
                            vue.createTextVNode(" 去绑定 ")
                          ]),
                          _: 1
                          /* STABLE */
                        })
                      ])
                    ],
                    2112
                    /* STABLE_FRAGMENT, DEV_ROOT_FRAGMENT */
                  )) : (vue.openBlock(), vue.createElementBlock("view", { key: 2 }, [
                    vue.createCommentVNode(" 积分余额卡片 "),
                    vue.createElementVNode("view", { class: "mx-4 mt-4 overflow-hidden rounded-2xl gradient-card p-5 soft-shadow" }, [
                      vue.createElementVNode("view", { class: "relative" }, [
                        vue.createElementVNode("view", { class: "absolute -right-6 -top-6 h-20 w-20 rounded-full bg-white/10" }),
                        vue.createElementVNode("view", { class: "absolute -bottom-4 -left-4 h-16 w-16 rounded-full bg-white/10" }),
                        vue.createElementVNode("view", { class: "relative z-10 flex items-center justify-between" }, [
                          vue.createElementVNode("view", null, [
                            vue.createElementVNode("view", { class: "mb-1 flex items-center gap-2" }, [
                              vue.createElementVNode("text", { class: "i-carbon-star-filled text-lg text-white/80" }),
                              vue.createElementVNode("text", { class: "text-sm text-white/80" }, "我的积分")
                            ]),
                            vue.createElementVNode(
                              "text",
                              { class: "text-3xl font-bold text-white" },
                              vue.toDisplayString(vue.unref(pointsStore).balance.balance),
                              1
                              /* TEXT */
                            )
                          ]),
                          vue.createElementVNode("view", {
                            class: "rounded-full bg-white/20 px-4 py-2 backdrop-blur-sm active:bg-white/30 transition-colors cursor-pointer",
                            onClick: goExchanges
                          }, [
                            vue.createElementVNode("text", { class: "text-sm text-white" }, "兑换记录")
                          ])
                        ])
                      ])
                    ]),
                    vue.createCommentVNode(" 待定价商品 "),
                    vue.unref(pendingPriceGifts).length > 0 ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 0,
                      class: "px-4 pt-4"
                    }, [
                      vue.createElementVNode("view", { class: "mb-3 flex items-center gap-2" }, [
                        vue.createElementVNode("text", { class: "i-carbon-edit text-lg text-accent" }),
                        vue.createElementVNode("text", { class: "text-sm font-bold text-text" }, "待定价（TA发布的）")
                      ]),
                      vue.createElementVNode("view", { class: "space-y-3" }, [
                        (vue.openBlock(true), vue.createElementBlock(
                          vue.Fragment,
                          null,
                          vue.renderList(vue.unref(pendingPriceGifts), (gift) => {
                            return vue.openBlock(), vue.createElementBlock("view", {
                              key: gift.id,
                              class: "glass-card flex items-center gap-4 p-4 soft-shadow"
                            }, [
                              vue.createElementVNode("view", { class: "flex h-14 w-14 items-center justify-center rounded-xl bg-romantic-blush" }, [
                                vue.createElementVNode("text", { class: "i-carbon-gift text-2xl text-primary" })
                              ]),
                              vue.createElementVNode("view", { class: "flex-1" }, [
                                vue.createElementVNode(
                                  "text",
                                  { class: "block font-bold text-text" },
                                  vue.toDisplayString(gift.name),
                                  1
                                  /* TEXT */
                                ),
                                gift.description ? (vue.openBlock(), vue.createElementBlock(
                                  "text",
                                  {
                                    key: 0,
                                    class: "mt-1 line-clamp-1 text-xs text-text-muted"
                                  },
                                  vue.toDisplayString(gift.description),
                                  1
                                  /* TEXT */
                                )) : vue.createCommentVNode("v-if", true)
                              ]),
                              vue.createVNode(_component_wd_button, {
                                size: "small",
                                type: "primary",
                                onClick: ($event) => openPriceModal(gift)
                              }, {
                                default: vue.withCtx(() => [
                                  vue.createTextVNode(" 定价 ")
                                ]),
                                _: 2
                                /* DYNAMIC */
                              }, 1032, ["onClick"])
                            ]);
                          }),
                          128
                          /* KEYED_FRAGMENT */
                        ))
                      ])
                    ])) : vue.createCommentVNode("v-if", true),
                    vue.createCommentVNode(" 可兑换商品 "),
                    vue.unref(exchangeableGifts).length > 0 ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 1,
                      class: "px-4 pt-4"
                    }, [
                      vue.createElementVNode("view", { class: "mb-3 flex items-center gap-2" }, [
                        vue.createElementVNode("text", { class: "i-carbon-gift text-lg text-primary" }),
                        vue.createElementVNode("text", { class: "text-sm font-bold text-text" }, "可兑换（TA发布的）")
                      ]),
                      vue.createElementVNode("view", { class: "grid grid-cols-2 gap-3" }, [
                        (vue.openBlock(true), vue.createElementBlock(
                          vue.Fragment,
                          null,
                          vue.renderList(vue.unref(exchangeableGifts), (gift) => {
                            return vue.openBlock(), vue.createElementBlock("view", {
                              key: gift.id,
                              class: "glass-card overflow-hidden soft-shadow"
                            }, [
                              vue.createElementVNode("view", { class: "relative flex h-28 items-center justify-center bg-gradient-to-br from-romantic-peach/50 to-romantic-blush" }, [
                                vue.createElementVNode("text", { class: "i-carbon-gift text-5xl text-primary/60" })
                              ]),
                              vue.createElementVNode("view", { class: "p-3" }, [
                                vue.createElementVNode(
                                  "text",
                                  { class: "mb-1 block truncate text-sm font-bold text-text" },
                                  vue.toDisplayString(gift.name),
                                  1
                                  /* TEXT */
                                ),
                                gift.description ? (vue.openBlock(), vue.createElementBlock(
                                  "text",
                                  {
                                    key: 0,
                                    class: "mb-2 block truncate text-xs text-text-muted"
                                  },
                                  vue.toDisplayString(gift.description),
                                  1
                                  /* TEXT */
                                )) : vue.createCommentVNode("v-if", true),
                                vue.createElementVNode("view", { class: "flex items-center justify-between" }, [
                                  vue.createElementVNode("view", { class: "flex items-center gap-1" }, [
                                    vue.createElementVNode("text", { class: "i-carbon-star-filled text-xs text-accent" }),
                                    vue.createElementVNode(
                                      "text",
                                      { class: "text-sm font-bold text-accent" },
                                      vue.toDisplayString(gift.pointsCost),
                                      1
                                      /* TEXT */
                                    )
                                  ]),
                                  vue.createElementVNode("view", {
                                    class: vue.normalizeClass(["rounded-full px-3 py-1.5 text-xs font-medium transition-all active:scale-95 cursor-pointer", vue.unref(pointsStore).balance.balance >= gift.pointsCost ? "bg-primary text-white shadow-sm" : "bg-gray-100 text-gray-400"]),
                                    onClick: ($event) => handleExchange(gift)
                                  }, " 兑换 ", 10, ["onClick"])
                                ])
                              ])
                            ]);
                          }),
                          128
                          /* KEYED_FRAGMENT */
                        ))
                      ])
                    ])) : vue.createCommentVNode("v-if", true),
                    vue.createCommentVNode(" 我发布的商品 "),
                    vue.unref(myGifts).length > 0 ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 2,
                      class: "px-4 pt-4"
                    }, [
                      vue.createElementVNode("view", { class: "mb-3 flex items-center gap-2" }, [
                        vue.createElementVNode("text", { class: "i-carbon-user text-lg text-text-muted" }),
                        vue.createElementVNode("text", { class: "text-sm font-bold text-text" }, "我发布的")
                      ]),
                      vue.createElementVNode("view", { class: "space-y-3" }, [
                        (vue.openBlock(true), vue.createElementBlock(
                          vue.Fragment,
                          null,
                          vue.renderList(vue.unref(myGifts), (gift) => {
                            return vue.openBlock(), vue.createElementBlock("view", {
                              key: gift.id,
                              class: "glass-card flex items-center gap-4 p-4 soft-shadow"
                            }, [
                              vue.createElementVNode("view", { class: "flex h-14 w-14 items-center justify-center rounded-xl bg-gray-100" }, [
                                vue.createElementVNode("text", { class: "i-carbon-gift text-2xl text-gray-400" })
                              ]),
                              vue.createElementVNode("view", { class: "flex-1" }, [
                                vue.createElementVNode(
                                  "text",
                                  { class: "block font-bold text-text" },
                                  vue.toDisplayString(gift.name),
                                  1
                                  /* TEXT */
                                ),
                                vue.createElementVNode("view", { class: "mt-1 flex items-center gap-2" }, [
                                  gift.pointsCost > 0 ? (vue.openBlock(), vue.createElementBlock(
                                    "text",
                                    {
                                      key: 0,
                                      class: "text-xs text-accent"
                                    },
                                    vue.toDisplayString(gift.pointsCost) + " 积分",
                                    1
                                    /* TEXT */
                                  )) : (vue.openBlock(), vue.createElementBlock("text", {
                                    key: 1,
                                    class: "text-xs text-text-muted"
                                  }, "等待TA定价"))
                                ])
                              ])
                            ]);
                          }),
                          128
                          /* KEYED_FRAGMENT */
                        ))
                      ])
                    ])) : vue.createCommentVNode("v-if", true),
                    vue.createCommentVNode(" 空状态 "),
                    !vue.unref(loading) && vue.unref(giftList).length === 0 ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 3,
                      class: "flex flex-col items-center py-20"
                    }, [
                      vue.createElementVNode("view", { class: "mb-4 h-20 w-20 rounded-full bg-romantic-peach/50 center" }, [
                        vue.createElementVNode("text", { class: "i-carbon-gift text-4xl text-text-muted" })
                      ]),
                      vue.createElementVNode("text", { class: "text-sm text-text-muted" }, "礼物商城空空如也，快去添加吧")
                    ])) : vue.createCommentVNode("v-if", true),
                    vue.createCommentVNode(" 添加按钮 "),
                    vue.createElementVNode("view", {
                      class: "btn-float",
                      onClick: goCreate
                    }, [
                      vue.createElementVNode("text", { class: "i-carbon-add text-2xl text-white" })
                    ])
                  ])),
                  vue.createCommentVNode(" 定价弹窗 "),
                  vue.createVNode(_component_wd_popup, {
                    modelValue: vue.unref(showPriceModal),
                    "onUpdate:modelValue": _cache[1] || (_cache[1] = ($event) => vue.isRef(showPriceModal) ? showPriceModal.value = $event : null),
                    position: "bottom",
                    round: "",
                    "custom-style": "padding: 24px; padding-bottom: calc(24px + env(safe-area-inset-bottom));",
                    "z-index": 2e3
                  }, {
                    default: vue.withCtx(() => {
                      var _a2;
                      return [
                        vue.createElementVNode("view", { class: "flex flex-col items-center" }, [
                          vue.createElementVNode("text", { class: "mb-2 text-lg font-bold text-text" }, "设定积分价格"),
                          vue.createElementVNode(
                            "text",
                            { class: "mb-6 text-sm text-text-muted" },
                            "为「" + vue.toDisplayString((_a2 = vue.unref(pricingGift)) == null ? void 0 : _a2.name) + "」设定兑换所需积分",
                            1
                            /* TEXT */
                          ),
                          vue.createElementVNode("view", { class: "mb-6 w-full" }, [
                            vue.createElementVNode("view", { class: "mb-2 flex items-center justify-between" }, [
                              vue.createElementVNode("text", { class: "text-sm text-text-muted" }, "积分"),
                              vue.createElementVNode(
                                "text",
                                { class: "text-2xl font-bold text-accent" },
                                vue.toDisplayString(vue.unref(priceInput)),
                                1
                                /* TEXT */
                              )
                            ]),
                            vue.createVNode(_component_wd_slider, {
                              modelValue: vue.unref(priceInput),
                              "onUpdate:modelValue": _cache[0] || (_cache[0] = ($event) => vue.isRef(priceInput) ? priceInput.value = $event : null),
                              min: 10,
                              max: 1e3,
                              step: 10
                            }, null, 8, ["modelValue"])
                          ]),
                          vue.createVNode(_component_wd_button, {
                            type: "primary",
                            size: "large",
                            round: "",
                            block: "",
                            loading: vue.unref(priceLoading),
                            "custom-class": "!bg-primary !shadow-lg !shadow-primary/30",
                            onClick: handleSetPrice
                          }, {
                            default: vue.withCtx(() => [
                              vue.createTextVNode(" 确认定价 ")
                            ]),
                            _: 1
                            /* STABLE */
                          }, 8, ["loading"])
                        ])
                      ];
                    }),
                    _: 1
                    /* STABLE */
                  }, 8, ["modelValue"])
                ])
              ]),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  });
  function createTask(data) {
    return http.post("/task", data);
  }
  function getTaskList(query) {
    return http.get("/task", query);
  }
  function getTaskDetail(id) {
    return http.get(`/task/${id}`);
  }
  function getTaskStats() {
    return http.get("/task/stats");
  }
  function acceptTask(id) {
    return http.put(`/task/${id}/accept`);
  }
  function startTask(id) {
    return http.put(`/task/${id}/start`);
  }
  function completeTask(id) {
    return http.put(`/task/${id}/complete`);
  }
  function confirmTask(id) {
    return http.put(`/task/${id}/confirm`);
  }
  function rejectTask(id) {
    return http.put(`/task/${id}/reject`);
  }
  function cancelTask(id) {
    return http.put(`/task/${id}/cancel`);
  }
  const _sfc_main$9 = /* @__PURE__ */ vue.defineComponent({
    __name: "me",
    setup(__props) {
      const tokenStore = useTokenStore();
      const userStore = useUserStore();
      const coupleStore = useCoupleStore();
      const pointsStore = usePointsStore();
      const taskStats = vue.ref(null);
      const recentRecords = vue.ref([]);
      const loginLoading = vue.ref(false);
      const fetchData = () => __async(this, null, function* () {
        if (!tokenStore.hasLogin || !coupleStore.isBound)
          return;
        try {
          const [stats, records] = yield Promise.all([
            getTaskStats(),
            getPointsRecords({ page: 1, pageSize: 5 })
          ]);
          taskStats.value = stats;
          recentRecords.value = records.list;
          yield pointsStore.fetchBalance();
        } catch (e) {
          formatAppLog("error", "at pages/me/me.vue:34", e);
        }
      });
      const handleWxLogin = () => __async(this, null, function* () {
        loginLoading.value = true;
        try {
          const code = yield new Promise((resolve, reject) => {
            uni.login({
              success: (res2) => {
                if (res2.code)
                  resolve(res2.code);
                else
                  reject(new Error("获取登录凭证失败"));
              },
              fail: reject
            });
          });
          const res = yield wxLoginRomantic({ code });
          tokenStore.setTokenInfo({ token: res.token, expiresIn: 7 * 24 * 60 * 60 });
          userStore.setUserInfo({
            userId: res.user.id,
            username: res.user.nickname,
            nickname: res.user.nickname,
            avatar: res.user.avatar
          });
          uni.showToast({ title: "登录成功", icon: "success" });
          fetchData();
        } catch (e) {
          formatAppLog("error", "at pages/me/me.vue:66", "登录失败", e);
          uni.showToast({ title: (e == null ? void 0 : e.message) || "登录失败", icon: "none" });
        } finally {
          loginLoading.value = false;
        }
      });
      const handleLogout = () => {
        uni.showModal({
          title: "提示",
          content: "确定要退出登录吗？",
          success: (res) => __async(this, null, function* () {
            if (res.confirm) {
              yield tokenStore.logout();
              coupleStore.clearCoupleInfo();
              pointsStore.clearPoints();
              uni.switchTab({ url: "/pages/index/index" });
            }
          })
        });
      };
      const handleUnbind = () => {
        uni.showModal({
          title: "解除绑定",
          content: "确定要解除情侣关系吗？解绑后数据将被保留，可以重新绑定。",
          success: (res) => __async(this, null, function* () {
            if (res.confirm) {
              try {
                yield coupleStore.unbind();
                uni.showToast({ title: "已解绑", icon: "success" });
              } catch (e) {
                formatAppLog("error", "at pages/me/me.vue:100", e);
              }
            }
          })
        });
      };
      const sourceLabels = {
        task_reward: "任务奖励",
        gift_exchange: "礼物兑换",
        system_grant: "系统发放",
        manual_adjust: "手动调整"
      };
      const goToExchanges = () => {
        uni.navigateTo({ url: "/pages/gift/exchanges" });
      };
      onShow(() => {
        tokenStore.updateNowTime();
        fetchData();
      });
      return (_ctx, _cache) => {
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => {
                var _a2, _b;
                return [
                  vue.createElementVNode("view", { class: "min-h-screen bg-gradient-to-b from-romantic-blush via-white to-romantic-peach/30 pb-safe" }, [
                    vue.createCommentVNode(" 未登录状态 "),
                    !vue.unref(tokenStore).hasLogin ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 0,
                      class: "flex min-h-[70vh] flex-col items-center justify-center px-8"
                    }, [
                      vue.createElementVNode("view", { class: "relative mb-8 h-32 w-32" }, [
                        vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-gradient-to-br from-romantic-rose/20 to-romantic-pink/20 animate-pulse" }),
                        vue.createElementVNode("view", { class: "absolute inset-2 rounded-full bg-gradient-to-br from-romantic-rose/30 to-romantic-pink/30" }),
                        vue.createElementVNode("view", { class: "absolute inset-0 center" }, [
                          vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-6xl text-primary" })
                        ])
                      ]),
                      vue.createElementVNode("text", { class: "mb-2 text-xl font-bold text-text" }, "请先登录"),
                      vue.createElementVNode("text", { class: "mb-8 text-center text-sm text-text-muted" }, "登录后查看个人信息"),
                      vue.createVNode(_component_wd_button, {
                        type: "primary",
                        size: "large",
                        round: "",
                        "custom-class": "!bg-primary !shadow-lg",
                        onClick: handleWxLogin
                      }, {
                        default: vue.withCtx(() => [
                          vue.createTextVNode(" 微信登录 ")
                        ]),
                        _: 1
                        /* STABLE */
                      })
                    ])) : (vue.openBlock(), vue.createElementBlock(
                      vue.Fragment,
                      { key: 1 },
                      [
                        vue.createCommentVNode(" 已登录状态 "),
                        vue.createElementVNode("view", null, [
                          vue.createCommentVNode(" 用户卡片 - 圆角卡片式 "),
                          vue.createElementVNode("view", { class: "px-4 pt-safe" }, [
                            vue.createElementVNode("view", { class: "mt-3 overflow-hidden rounded-2xl bg-gradient-to-br from-romantic-pink/90 via-primary/80 to-romantic-rose/90" }, [
                              vue.createElementVNode("view", { class: "flex flex-col items-center px-5 py-5" }, [
                                vue.createCommentVNode(" 头像 - 空心圆环框 "),
                                vue.createElementVNode("view", { class: "relative mb-3" }, [
                                  vue.createElementVNode("view", { class: "h-14 w-14 rounded-full border-1.5 border-white/50 center overflow-hidden" }, [
                                    vue.createElementVNode("image", {
                                      src: vue.unref(userStore).userInfo.avatar || "/static/images/default-avatar.png",
                                      class: "h-full w-full",
                                      mode: "aspectFill"
                                    }, null, 8, ["src"])
                                  ]),
                                  vue.createCommentVNode(" 绑定徽章 "),
                                  vue.unref(coupleStore).isBound ? (vue.openBlock(), vue.createElementBlock("view", {
                                    key: 0,
                                    class: "absolute -bottom-0.5 -right-0.5 h-5 w-5 rounded-full bg-white center shadow"
                                  }, [
                                    vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-xs text-primary" })
                                  ])) : vue.createCommentVNode("v-if", true)
                                ]),
                                vue.createCommentVNode(" 用户昵称 "),
                                vue.createElementVNode(
                                  "text",
                                  { class: "mb-2 text-base font-bold text-white" },
                                  vue.toDisplayString(vue.unref(userStore).userInfo.nickname || "微信用户"),
                                  1
                                  /* TEXT */
                                ),
                                vue.createCommentVNode(" 积分显示 "),
                                vue.createElementVNode("view", { class: "flex items-center gap-1" }, [
                                  vue.createElementVNode("view", { class: "h-1.5 w-1.5 rounded-full bg-yellow-400" }),
                                  vue.createElementVNode(
                                    "text",
                                    { class: "text-lg font-bold text-white" },
                                    vue.toDisplayString(vue.unref(pointsStore).balance.balance || 0),
                                    1
                                    /* TEXT */
                                  ),
                                  vue.createElementVNode("text", { class: "text-xs text-white/80" }, "积分")
                                ])
                              ])
                            ])
                          ]),
                          vue.createCommentVNode(" 积分统计卡片 "),
                          vue.unref(coupleStore).isBound ? (vue.openBlock(), vue.createElementBlock("view", {
                            key: 0,
                            class: "mx-4 mt-4"
                          }, [
                            vue.createElementVNode("view", { class: "glass-card overflow-hidden soft-shadow" }, [
                              vue.createElementVNode("view", { class: "grid grid-cols-3" }, [
                                vue.createElementVNode("view", { class: "py-5 text-center" }, [
                                  vue.createElementVNode("view", { class: "mb-1 flex items-center justify-center gap-1" }, [
                                    vue.createElementVNode("text", { class: "i-carbon-star-filled text-base text-accent" }),
                                    vue.createElementVNode(
                                      "text",
                                      { class: "text-2xl font-bold text-accent" },
                                      vue.toDisplayString(vue.unref(pointsStore).balance.balance),
                                      1
                                      /* TEXT */
                                    )
                                  ]),
                                  vue.createElementVNode("text", { class: "text-xs text-text-muted" }, "积分余额")
                                ]),
                                vue.createElementVNode("view", { class: "border-x border-romantic-peach/50 py-5 text-center" }, [
                                  vue.createElementVNode(
                                    "text",
                                    { class: "mb-1 block text-2xl font-bold text-text" },
                                    vue.toDisplayString(((_a2 = vue.unref(taskStats)) == null ? void 0 : _a2.completed) || 0),
                                    1
                                    /* TEXT */
                                  ),
                                  vue.createElementVNode("text", { class: "text-xs text-text-muted" }, "完成任务")
                                ]),
                                vue.createElementVNode("view", { class: "py-5 text-center" }, [
                                  vue.createElementVNode(
                                    "text",
                                    { class: "mb-1 block text-2xl font-bold text-text" },
                                    vue.toDisplayString(((_b = vue.unref(taskStats)) == null ? void 0 : _b.inProgress) || 0),
                                    1
                                    /* TEXT */
                                  ),
                                  vue.createElementVNode("text", { class: "text-xs text-text-muted" }, "进行中")
                                ])
                              ])
                            ])
                          ])) : vue.createCommentVNode("v-if", true),
                          vue.createCommentVNode(" 最近积分记录 "),
                          vue.unref(coupleStore).isBound && vue.unref(recentRecords).length > 0 ? (vue.openBlock(), vue.createElementBlock("view", {
                            key: 1,
                            class: "mx-4 mt-4"
                          }, [
                            vue.createElementVNode("view", { class: "glass-card overflow-hidden soft-shadow" }, [
                              vue.createElementVNode("view", { class: "flex items-center gap-2 border-b border-romantic-peach/30 px-4 py-3" }, [
                                vue.createElementVNode("view", { class: "h-8 w-8 rounded-lg bg-primary/10 center" }, [
                                  vue.createElementVNode("text", { class: "i-carbon-chart-line text-base text-primary" })
                                ]),
                                vue.createElementVNode("text", { class: "text-sm font-bold text-text" }, "最近积分变动")
                              ]),
                              vue.createElementVNode("view", { class: "px-4" }, [
                                (vue.openBlock(true), vue.createElementBlock(
                                  vue.Fragment,
                                  null,
                                  vue.renderList(vue.unref(recentRecords), (record, index) => {
                                    return vue.openBlock(), vue.createElementBlock(
                                      "view",
                                      {
                                        key: record.id,
                                        class: vue.normalizeClass(["flex items-center justify-between py-3", index < vue.unref(recentRecords).length - 1 ? "border-b border-romantic-peach/30" : ""])
                                      },
                                      [
                                        vue.createElementVNode("view", { class: "flex items-center gap-3" }, [
                                          vue.createElementVNode(
                                            "view",
                                            {
                                              class: vue.normalizeClass(["h-9 w-9 rounded-full center", record.type === "earn" ? "bg-success/10" : "bg-danger/10"])
                                            },
                                            [
                                              vue.createElementVNode(
                                                "text",
                                                {
                                                  class: vue.normalizeClass(["text-base", record.type === "earn" ? "i-carbon-arrow-down text-success" : "i-carbon-arrow-up text-danger"])
                                                },
                                                null,
                                                2
                                                /* CLASS */
                                              )
                                            ],
                                            2
                                            /* CLASS */
                                          ),
                                          vue.createElementVNode("view", null, [
                                            vue.createElementVNode(
                                              "text",
                                              { class: "block text-sm font-medium text-text" },
                                              vue.toDisplayString(sourceLabels[record.source] || record.source),
                                              1
                                              /* TEXT */
                                            ),
                                            vue.createElementVNode(
                                              "text",
                                              { class: "text-xs text-text-muted" },
                                              vue.toDisplayString(record.remark),
                                              1
                                              /* TEXT */
                                            )
                                          ])
                                        ]),
                                        vue.createElementVNode(
                                          "text",
                                          {
                                            class: vue.normalizeClass(["text-base font-bold", record.type === "earn" ? "text-success" : "text-danger"])
                                          },
                                          vue.toDisplayString(record.type === "earn" ? "+" : "-") + vue.toDisplayString(record.amount),
                                          3
                                          /* TEXT, CLASS */
                                        )
                                      ],
                                      2
                                      /* CLASS */
                                    );
                                  }),
                                  128
                                  /* KEYED_FRAGMENT */
                                ))
                              ])
                            ])
                          ])) : vue.createCommentVNode("v-if", true),
                          vue.createCommentVNode(" 功能入口 "),
                          vue.createElementVNode("view", { class: "mx-4 mt-4" }, [
                            vue.createElementVNode("view", { class: "glass-card overflow-hidden soft-shadow" }, [
                              vue.unref(coupleStore).isBound ? (vue.openBlock(), vue.createElementBlock("view", {
                                key: 0,
                                class: "flex items-center justify-between px-4 py-4 active:bg-romantic-blush/50 transition-colors cursor-pointer",
                                onClick: goToExchanges
                              }, [
                                vue.createElementVNode("view", { class: "flex items-center gap-3" }, [
                                  vue.createElementVNode("view", { class: "h-9 w-9 rounded-xl bg-accent/10 center" }, [
                                    vue.createElementVNode("text", { class: "i-carbon-receipt text-lg text-accent" })
                                  ]),
                                  vue.createElementVNode("text", { class: "text-sm text-text" }, "我的兑换记录")
                                ]),
                                vue.createElementVNode("text", { class: "i-carbon-chevron-right text-text-muted" })
                              ])) : vue.createCommentVNode("v-if", true),
                              vue.createElementVNode("view", { class: "mx-4 h-px bg-romantic-peach/50" }),
                              vue.unref(coupleStore).isBound ? (vue.openBlock(), vue.createElementBlock("view", {
                                key: 1,
                                class: "flex items-center justify-between px-4 py-4 active:bg-romantic-blush/50 transition-colors cursor-pointer",
                                onClick: handleUnbind
                              }, [
                                vue.createElementVNode("view", { class: "flex items-center gap-3" }, [
                                  vue.createElementVNode("view", { class: "h-9 w-9 rounded-xl bg-danger/10 center" }, [
                                    vue.createElementVNode("text", { class: "i-carbon-unlink text-lg text-danger" })
                                  ]),
                                  vue.createElementVNode("text", { class: "text-sm text-danger" }, "解除绑定")
                                ]),
                                vue.createElementVNode("text", { class: "i-carbon-chevron-right text-text-muted" })
                              ])) : vue.createCommentVNode("v-if", true),
                              vue.unref(coupleStore).isBound ? (vue.openBlock(), vue.createElementBlock("view", {
                                key: 2,
                                class: "mx-4 h-px bg-romantic-peach/50"
                              })) : vue.createCommentVNode("v-if", true),
                              vue.createElementVNode("view", {
                                class: "flex items-center justify-between px-4 py-4 active:bg-romantic-blush/50 transition-colors cursor-pointer",
                                onClick: handleLogout
                              }, [
                                vue.createElementVNode("view", { class: "flex items-center gap-3" }, [
                                  vue.createElementVNode("view", { class: "h-9 w-9 rounded-xl bg-gray-100 center" }, [
                                    vue.createElementVNode("text", { class: "i-carbon-logout text-lg text-text-muted" })
                                  ]),
                                  vue.createElementVNode("text", { class: "text-sm text-text-muted" }, "退出登录")
                                ]),
                                vue.createElementVNode("text", { class: "i-carbon-chevron-right text-text-muted" })
                              ])
                            ])
                          ]),
                          vue.createCommentVNode(" 底部版本信息 "),
                          vue.createElementVNode("view", { class: "mt-8 pb-8 text-center" }, [
                            vue.createElementVNode("text", { class: "text-xs text-text-muted/50" }, "Romantic v1.0.0")
                          ])
                        ])
                      ],
                      2112
                      /* STABLE_FRAGMENT, DEV_ROOT_FRAGMENT */
                    ))
                  ])
                ];
              }),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  });
  const CELL_GROUP_KEY = Symbol("wd-cell-group");
  function useCell() {
    const { parent: cellGroup, index } = useParent(CELL_GROUP_KEY);
    const border = vue.computed(() => {
      return cellGroup && cellGroup.props.border && index.value;
    });
    return { border };
  }
  const FORM_KEY = Symbol("wd-form");
  const zhCN = {
    calendar: {
      placeholder: "请选择",
      title: "选择日期",
      day: "日",
      week: "周",
      month: "月",
      confirm: "确定",
      startTime: "开始时间",
      endTime: "结束时间",
      to: "至",
      timeFormat: "YY年MM月DD日 HH:mm:ss",
      dateFormat: "YYYY年MM月DD日",
      weekFormat: (year, week) => `${year} 第 ${week} 周`,
      startWeek: "开始周",
      endWeek: "结束周",
      startMonth: "开始月",
      endMonth: "结束月",
      monthFormat: "YYYY年MM月"
    },
    calendarView: {
      startTime: "开始",
      endTime: "结束",
      weeks: {
        sun: "日",
        mon: "一",
        tue: "二",
        wed: "三",
        thu: "四",
        fri: "五",
        sat: "六"
      },
      rangePrompt: (maxRange) => `选择天数不能超过${maxRange}天`,
      rangePromptWeek: (maxRange) => `选择周数不能超过${maxRange}周`,
      rangePromptMonth: (maxRange) => `选择月份不能超过${maxRange}个月`,
      monthTitle: "YYYY年M月",
      yearTitle: "YYYY年",
      month: "M月",
      hour: (value) => `${value}时`,
      minute: (value) => `${value}分`,
      second: (value) => `${value}秒`
    },
    collapse: {
      expand: "展开",
      retract: "收起"
    },
    colPicker: {
      title: "请选择",
      placeholder: "请选择",
      select: "请选择"
    },
    datetimePicker: {
      start: "开始时间",
      end: "结束时间",
      to: "至",
      placeholder: "请选择",
      confirm: "完成",
      cancel: "取消"
    },
    loadmore: {
      loading: "正在努力加载中...",
      finished: "已加载完毕",
      error: "加载失败",
      retry: "点击重试"
    },
    messageBox: {
      inputPlaceholder: "请输入",
      confirm: "确定",
      cancel: "取消",
      inputNoValidate: "输入的数据不合法"
    },
    numberKeyboard: {
      confirm: "完成"
    },
    pagination: {
      prev: "上一页",
      next: "下一页",
      page: (value) => `当前页：${value}`,
      total: (total) => `当前数据：${total}条`,
      size: (size) => `分页大小：${size}`
    },
    picker: {
      cancel: "取消",
      done: "完成",
      placeholder: "请选择"
    },
    imgCropper: {
      confirm: "完成",
      cancel: "取消"
    },
    search: {
      search: "搜索",
      cancel: "取消"
    },
    steps: {
      wait: "未开始",
      finished: "已完成",
      process: "进行中",
      failed: "失败"
    },
    tabs: {
      all: "全部"
    },
    upload: {
      error: "上传失败"
    },
    input: {
      placeholder: "请输入..."
    },
    selectPicker: {
      title: "请选择",
      placeholder: "请选择",
      select: "请选择",
      confirm: "确认",
      filterPlaceholder: "搜索"
    },
    tag: {
      placeholder: "请输入",
      add: "新增标签"
    },
    textarea: {
      placeholder: "请输入..."
    },
    tableCol: {
      indexLabel: "序号"
    },
    tour: {
      prev: "上一步",
      next: "下一步",
      finish: "完成",
      skip: "跳过"
    },
    signature: {
      confirmText: "确认",
      clearText: "清空",
      revokeText: "撤销",
      restoreText: "恢复"
    },
    slideVerify: {
      text: "向右滑动验证",
      successText: "验证通过"
    }
  };
  const lang = vue.ref("zh-CN");
  const messages = vue.reactive({
    "zh-CN": zhCN
  });
  const Locale = {
    messages() {
      return messages[lang.value];
    },
    use(newLang, newMessage) {
      lang.value = newLang;
      if (newMessage) {
        this.add({ [newLang]: newMessage });
      }
    },
    add(newMessages = {}) {
      deepAssign(messages, newMessages);
    }
  };
  const useTranslate = (name) => {
    const prefix = name ? camelCase(name) + "." : "";
    const translate = (key, ...args) => {
      const currentMessages = Locale.messages();
      const message = getPropByPath(currentMessages, prefix + key);
      return isFunction(message) ? message(...args) : isDef(message) ? message : `${prefix}${key}`;
    };
    return { translate };
  };
  const inputProps = __spreadProps(__spreadValues({}, baseProps), {
    customInputClass: makeStringProp(""),
    customLabelClass: makeStringProp(""),
    // 原生属性
    /**
     * 占位文本
     */
    placeholder: String,
    /**
     * 原生属性，指定 placeholder 的样式，目前仅支持color,font-size和font-weight
     */
    placeholderStyle: String,
    /**
     * 原生属性，指定 placeholder 的样式类
     */
    placeholderClass: makeStringProp(""),
    /**
     * 原生属性，指定光标与键盘的距离。取 input 距离底部的距离和cursor-spacing指定的距离的最小值作为光标与键盘的距离
     */
    cursorSpacing: makeNumberProp(0),
    /**
     * 原生属性，指定focus时的光标位置
     */
    cursor: makeNumberProp(-1),
    /**
     * 原生属性，光标起始位置，自动聚集时有效，需与selection-end搭配使用
     */
    selectionStart: makeNumberProp(-1),
    /**
     * 原生属性，光标结束位置，自动聚集时有效，需与selection-start搭配使用
     */
    selectionEnd: makeNumberProp(-1),
    /**
     * 原生属性，键盘弹起时，是否自动上推页面
     */
    adjustPosition: makeBooleanProp(true),
    /**
     * focus时，点击页面的时候不收起键盘
     */
    holdKeyboard: makeBooleanProp(false),
    /**
     * 设置键盘右下角按钮的文字，仅在type='text'时生效，可选值：done / go / next / search / send
     */
    confirmType: makeStringProp("done"),
    /**
     * 点击键盘右下角按钮时是否保持键盘不收起
     */
    confirmHold: makeBooleanProp(false),
    /**
     * 原生属性，获取焦点
     */
    focus: makeBooleanProp(false),
    /**
     * 类型，可选值：text / number / digit / idcard / safe-password / nickname / tel
     */
    type: makeStringProp("text"),
    /**
     * 原生属性，最大长度
     */
    maxlength: {
      type: Number,
      default: -1
    },
    /**
     * 原生属性，禁用
     */
    disabled: makeBooleanProp(false),
    /**
     * 微信小程序原生属性，强制 input 处于同层状态，默认 focus 时 input 会切到非同层状态 (仅在 iOS 下生效)
     */
    alwaysEmbed: makeBooleanProp(false),
    // 原生属性结束
    /**
     * 输入框的值靠右展示
     */
    alignRight: makeBooleanProp(false),
    /**
     * 绑定值
     */
    modelValue: makeNumericProp(""),
    /**
     * 显示为密码框
     */
    showPassword: makeBooleanProp(false),
    /**
     * 显示清空按钮
     */
    clearable: makeBooleanProp(false),
    /**
     * 只读
     */
    readonly: makeBooleanProp(false),
    /**
     * 前置图标，icon组件中的图标类名
     */
    prefixIcon: String,
    /**
     * 后置图标，icon组件中的图标类名
     */
    suffixIcon: String,
    /**
     * 显示字数限制，需要同时设置 maxlength
     */
    showWordLimit: makeBooleanProp(false),
    /**
     * 设置左侧标题
     */
    label: String,
    /**
     * 设置左侧标题宽度
     */
    labelWidth: makeStringProp(""),
    /**
     * 设置输入框大小，可选值：large
     */
    size: String,
    /**
     * 设置输入框错误状态，错误状态时为红色
     */
    error: makeBooleanProp(false),
    /**
     * 当有label属性时，设置标题和输入框垂直居中，默认为顶部居中
     */
    center: makeBooleanProp(false),
    /**
     * 非 cell 类型下是否隐藏下划线
     */
    noBorder: makeBooleanProp(false),
    /**
     * 是否必填
     */
    required: makeBooleanProp(false),
    /**
     * 表单域 model 字段名，在使用表单校验功能的情况下，该属性是必填的
     */
    prop: String,
    /**
     * 表单验证规则，结合wd-form组件使用
     */
    rules: makeArrayProp(),
    /**
     * 显示清除图标的时机，always 表示输入框不为空时展示，focus 表示输入框聚焦且不为空时展示
     * 类型: "focus" | "always"
     * 默认值: "always"
     */
    clearTrigger: makeStringProp("always"),
    /**
     * 是否在点击清除按钮时聚焦输入框
     * 类型: boolean
     * 默认值: true
     */
    focusWhenClear: makeBooleanProp(true),
    /**
     * 是否忽略组件内对文本合成系统事件的处理。为 false 时将触发 compositionstart、compositionend、compositionupdate 事件，且在文本合成期间会触发 input 事件
     * 类型: boolean
     * 默认值: true
     */
    ignoreCompositionEvent: makeBooleanProp(true),
    /**
     * 它提供了用户在编辑元素或其内容时可能输入的数据类型的提示。在符合条件的高版本webview里，uni-app的web和app-vue平台中可使用本属性。
     * 类型: InputMode
     * 可选值: "none" | "text" | "tel" | "url" | "email" | "numeric" | "decimal" | "search" | "password"
     * 默认值: "text"
     */
    inputmode: makeStringProp("text"),
    /**
     * 必填标记位置，可选值：before（标签前）、after（标签后）
     */
    markerSide: makeStringProp("before"),
    /**
     * 支付宝小程序，可以在 input / textarea 组件中加上 enableNative="{{false}}"，避免 textarea 弹出键盘后出现内容上移
     * 仅支付宝小程序支持
     * 类型: boolean
     * 默认值: true
     */
    enableNative: makeBooleanProp(true)
  });
  const __default__$1 = {
    name: "wd-input",
    options: {
      virtualHost: true,
      addGlobalClass: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$8 = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__$1), {
    props: inputProps,
    emits: [
      "update:modelValue",
      "clear",
      "blur",
      "focus",
      "input",
      "keyboardheightchange",
      "confirm",
      "clicksuffixicon",
      "clickprefixicon",
      "click"
    ],
    setup(__props, { emit: __emit }) {
      const props = __props;
      const emit = __emit;
      const slots = vue.useSlots();
      const { translate } = useTranslate("input");
      const isPwdVisible = vue.ref(false);
      const clearing = vue.ref(false);
      const focused = vue.ref(false);
      const focusing = vue.ref(false);
      const inputValue = vue.ref(getInitValue());
      const cell = useCell();
      vue.watch(
        () => props.focus,
        (newValue) => {
          focused.value = newValue;
        },
        { immediate: true, deep: true }
      );
      vue.watch(
        () => props.modelValue,
        (newValue) => {
          inputValue.value = isDef(newValue) ? String(newValue) : "";
        }
      );
      const { parent: form } = useParent(FORM_KEY);
      const placeholderValue = vue.computed(() => {
        return isDef(props.placeholder) ? props.placeholder : translate("placeholder");
      });
      const showClear = vue.computed(() => {
        const { disabled, readonly, clearable, clearTrigger } = props;
        if (clearable && !readonly && !disabled && inputValue.value && (clearTrigger === "always" || props.clearTrigger === "focus" && focusing.value)) {
          return true;
        } else {
          return false;
        }
      });
      const showWordCount = vue.computed(() => {
        const { disabled, readonly, maxlength, showWordLimit } = props;
        return Boolean(!disabled && !readonly && isDef(maxlength) && maxlength > -1 && showWordLimit);
      });
      const errorMessage = vue.computed(() => {
        if (form && props.prop && form.errorMessages && form.errorMessages[props.prop]) {
          return form.errorMessages[props.prop];
        } else {
          return "";
        }
      });
      const isRequired = vue.computed(() => {
        let formRequired = false;
        if (form && form.props.rules) {
          const rules = form.props.rules;
          for (const key in rules) {
            if (Object.prototype.hasOwnProperty.call(rules, key) && key === props.prop && Array.isArray(rules[key])) {
              formRequired = rules[key].some((rule) => rule.required);
            }
          }
        }
        return props.required || props.rules.some((rule) => rule.required) || formRequired;
      });
      const rootClass = vue.computed(() => {
        return `wd-input  ${props.label || slots.label ? "is-cell" : ""} ${props.center ? "is-center" : ""} ${cell.border.value ? "is-border" : ""} ${props.size ? "is-" + props.size : ""} ${props.error ? "is-error" : ""} ${props.disabled ? "is-disabled" : ""}  ${inputValue.value && String(inputValue.value).length > 0 ? "is-not-empty" : ""}  ${props.noBorder ? "is-no-border" : ""} ${props.customClass}`;
      });
      const labelClass = vue.computed(() => {
        return `wd-input__label ${props.customLabelClass}`;
      });
      const inputPlaceholderClass = vue.computed(() => {
        return `wd-input__placeholder  ${props.placeholderClass}`;
      });
      const labelStyle = vue.computed(() => {
        return props.labelWidth ? objToStyle({
          "min-width": props.labelWidth,
          "max-width": props.labelWidth
        }) : "";
      });
      function getInitValue() {
        const formatted = formatValue(props.modelValue);
        if (!isValueEqual(formatted, props.modelValue)) {
          emit("update:modelValue", formatted);
        }
        return formatted;
      }
      function formatValue(value) {
        const { maxlength } = props;
        if (isDef(maxlength) && maxlength !== -1 && String(value).length > maxlength) {
          return value.toString().slice(0, maxlength);
        }
        return value;
      }
      function togglePwdVisible() {
        isPwdVisible.value = !isPwdVisible.value;
      }
      function handleClear() {
        return __async(this, null, function* () {
          focusing.value = false;
          inputValue.value = "";
          if (props.focusWhenClear) {
            clearing.value = true;
            focused.value = false;
          }
          yield pause();
          if (props.focusWhenClear) {
            focused.value = true;
            focusing.value = true;
          }
          emit("update:modelValue", inputValue.value);
          emit("clear");
        });
      }
      function handleBlur() {
        return __async(this, null, function* () {
          yield pause(150);
          if (clearing.value) {
            clearing.value = false;
            return;
          }
          focusing.value = false;
          emit("blur", {
            value: inputValue.value
          });
        });
      }
      function handleFocus({ detail }) {
        focusing.value = true;
        emit("focus", detail);
      }
      function handleInput({ detail }) {
        emit("update:modelValue", inputValue.value);
        emit("input", detail);
      }
      function handleKeyboardheightchange({ detail }) {
        emit("keyboardheightchange", detail);
      }
      function handleConfirm({ detail }) {
        emit("confirm", detail);
      }
      function onClickSuffixIcon() {
        emit("clicksuffixicon");
      }
      function onClickPrefixIcon() {
        emit("clickprefixicon");
      }
      function handleClick(event) {
        emit("click", event);
      }
      function isValueEqual(value1, value2) {
        return isEqual(String(value1), String(value2));
      }
      return (_ctx, _cache) => {
        return vue.openBlock(), vue.createElementBlock(
          "view",
          {
            class: vue.normalizeClass(rootClass.value),
            style: vue.normalizeStyle(_ctx.customStyle),
            onClick: handleClick
          },
          [
            _ctx.label || _ctx.$slots.label ? (vue.openBlock(), vue.createElementBlock(
              "view",
              {
                key: 0,
                class: vue.normalizeClass(labelClass.value),
                style: vue.normalizeStyle(labelStyle.value)
              },
              [
                isRequired.value && _ctx.markerSide === "before" ? (vue.openBlock(), vue.createElementBlock("text", {
                  key: 0,
                  class: "wd-input__required wd-input__required--left"
                }, "*")) : vue.createCommentVNode("v-if", true),
                _ctx.prefixIcon || _ctx.$slots.prefix ? (vue.openBlock(), vue.createElementBlock("view", {
                  key: 1,
                  class: "wd-input__prefix"
                }, [
                  _ctx.prefixIcon && !_ctx.$slots.prefix ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 0,
                    "custom-class": "wd-input__icon",
                    name: _ctx.prefixIcon,
                    onClick: onClickPrefixIcon
                  }, null, 8, ["name"])) : vue.renderSlot(_ctx.$slots, "prefix", { key: 1 }, void 0, true)
                ])) : vue.createCommentVNode("v-if", true),
                vue.createElementVNode("view", { class: "wd-input__label-inner" }, [
                  _ctx.label && !_ctx.$slots.label ? (vue.openBlock(), vue.createElementBlock(
                    "text",
                    { key: 0 },
                    vue.toDisplayString(_ctx.label),
                    1
                    /* TEXT */
                  )) : _ctx.$slots.label ? vue.renderSlot(_ctx.$slots, "label", { key: 1 }, void 0, true) : vue.createCommentVNode("v-if", true)
                ]),
                isRequired.value && _ctx.markerSide === "after" ? (vue.openBlock(), vue.createElementBlock("text", {
                  key: 2,
                  class: "wd-input__required"
                }, "*")) : vue.createCommentVNode("v-if", true)
              ],
              6
              /* CLASS, STYLE */
            )) : vue.createCommentVNode("v-if", true),
            vue.createElementVNode("view", { class: "wd-input__body" }, [
              vue.createElementVNode("view", { class: "wd-input__value" }, [
                (_ctx.prefixIcon || _ctx.$slots.prefix) && !_ctx.label ? (vue.openBlock(), vue.createElementBlock("view", {
                  key: 0,
                  class: "wd-input__prefix"
                }, [
                  _ctx.prefixIcon && !_ctx.$slots.prefix ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 0,
                    "custom-class": "wd-input__icon",
                    name: _ctx.prefixIcon,
                    onClick: onClickPrefixIcon
                  }, null, 8, ["name"])) : vue.renderSlot(_ctx.$slots, "prefix", { key: 1 }, void 0, true)
                ])) : vue.createCommentVNode("v-if", true),
                vue.withDirectives(vue.createElementVNode("input", {
                  class: vue.normalizeClass([
                    "wd-input__inner",
                    _ctx.prefixIcon ? "wd-input__inner--prefix" : "",
                    showWordCount.value ? "wd-input__inner--count" : "",
                    _ctx.alignRight ? "is-align-right" : "",
                    _ctx.customInputClass
                  ]),
                  type: _ctx.type,
                  password: _ctx.showPassword && !isPwdVisible.value,
                  "onUpdate:modelValue": _cache[0] || (_cache[0] = ($event) => inputValue.value = $event),
                  placeholder: placeholderValue.value,
                  disabled: _ctx.disabled || _ctx.readonly,
                  maxlength: _ctx.maxlength,
                  focus: focused.value,
                  "confirm-type": _ctx.confirmType,
                  "confirm-hold": _ctx.confirmHold,
                  cursor: _ctx.cursor,
                  "cursor-spacing": _ctx.cursorSpacing,
                  "placeholder-style": _ctx.placeholderStyle,
                  "selection-start": _ctx.selectionStart,
                  "selection-end": _ctx.selectionEnd,
                  "adjust-position": _ctx.adjustPosition,
                  "hold-keyboard": _ctx.holdKeyboard,
                  "always-embed": _ctx.alwaysEmbed,
                  "placeholder-class": inputPlaceholderClass.value,
                  ignoreCompositionEvent: _ctx.ignoreCompositionEvent,
                  inputmode: _ctx.inputmode,
                  "enable-native": _ctx.enableNative,
                  onInput: handleInput,
                  onFocus: handleFocus,
                  onBlur: handleBlur,
                  onConfirm: handleConfirm,
                  onKeyboardheightchange: handleKeyboardheightchange
                }, null, 42, ["type", "password", "placeholder", "disabled", "maxlength", "focus", "confirm-type", "confirm-hold", "cursor", "cursor-spacing", "placeholder-style", "selection-start", "selection-end", "adjust-position", "hold-keyboard", "always-embed", "placeholder-class", "ignoreCompositionEvent", "inputmode", "enable-native"]), [
                  [vue.vModelDynamic, inputValue.value]
                ]),
                props.readonly ? (vue.openBlock(), vue.createElementBlock("view", {
                  key: 1,
                  class: "wd-input__readonly-mask"
                })) : vue.createCommentVNode("v-if", true),
                showClear.value || _ctx.showPassword || _ctx.suffixIcon || showWordCount.value || _ctx.$slots.suffix ? (vue.openBlock(), vue.createElementBlock("view", {
                  key: 2,
                  class: "wd-input__suffix"
                }, [
                  showClear.value ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 0,
                    "custom-class": "wd-input__clear",
                    name: "error-fill",
                    onClick: handleClear
                  })) : vue.createCommentVNode("v-if", true),
                  _ctx.showPassword ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 1,
                    "custom-class": "wd-input__icon",
                    name: isPwdVisible.value ? "view" : "eye-close",
                    onClick: togglePwdVisible
                  }, null, 8, ["name"])) : vue.createCommentVNode("v-if", true),
                  showWordCount.value ? (vue.openBlock(), vue.createElementBlock("view", {
                    key: 2,
                    class: "wd-input__count"
                  }, [
                    vue.createElementVNode(
                      "text",
                      {
                        class: vue.normalizeClass([
                          inputValue.value && String(inputValue.value).length > 0 ? "wd-input__count-current" : "",
                          String(inputValue.value).length > _ctx.maxlength ? "is-error" : ""
                        ])
                      },
                      vue.toDisplayString(String(inputValue.value).length),
                      3
                      /* TEXT, CLASS */
                    ),
                    vue.createTextVNode(
                      " /" + vue.toDisplayString(_ctx.maxlength),
                      1
                      /* TEXT */
                    )
                  ])) : vue.createCommentVNode("v-if", true),
                  _ctx.suffixIcon && !_ctx.$slots.suffix ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 3,
                    "custom-class": "wd-input__icon",
                    name: _ctx.suffixIcon,
                    onClick: onClickSuffixIcon
                  }, null, 8, ["name"])) : vue.renderSlot(_ctx.$slots, "suffix", { key: 4 }, void 0, true)
                ])) : vue.createCommentVNode("v-if", true)
              ]),
              errorMessage.value ? (vue.openBlock(), vue.createElementBlock(
                "view",
                {
                  key: 0,
                  class: "wd-input__error-message"
                },
                vue.toDisplayString(errorMessage.value),
                1
                /* TEXT */
              )) : vue.createCommentVNode("v-if", true)
            ])
          ],
          6
          /* CLASS, STYLE */
        );
      };
    }
  }));
  const __easycom_0 = /* @__PURE__ */ _export_sfc(_sfc_main$8, [["__scopeId", "data-v-7397cfb5"]]);
  const textareaProps = __spreadProps(__spreadValues({}, baseProps), {
    /**
     * * 自定义文本域容器class名称。
     * 类型：string
     */
    customTextareaContainerClass: makeStringProp(""),
    /**
     * * 自定义文本域class名称。
     * 类型：string
     */
    customTextareaClass: makeStringProp(""),
    /**
     * * 自定义标签class名称。
     * 类型：string
     */
    customLabelClass: makeStringProp(""),
    // 原生属性
    /**
     * * 绑定值。
     * 类型：string | number
     */
    modelValue: makeNumericProp(""),
    /**
     * * 占位文本。
     * 类型：string
     * 默认值：'请输入...'
     */
    placeholder: String,
    /**
     * 指定placeholder的样式。
     * 类型：string
     */
    placeholderStyle: String,
    /**
     * * 指定placeholder的样式类。
     * 类型：string
     * 默认值：空字符串
     */
    placeholderClass: makeStringProp(""),
    /**
     * * 禁用输入框。
     * 类型：boolean
     * 默认值：false
     */
    disabled: makeBooleanProp(false),
    /**
     * * 最大输入长度，设置为-1表示不限制最大长度。
     * 类型：number
     * 默认值：-1
     */
    maxlength: makeNumberProp(-1),
    /**
     * * 自动聚焦并拉起键盘。
     * 类型：boolean
     * 默认值：false
     */
    autoFocus: makeBooleanProp(false),
    /**
     * * 获取焦点。
     * 类型：boolean
     * 默认值：false
     */
    focus: makeBooleanProp(false),
    /**
     * * 是否自动增高输入框高度，style.height属性在auto-height生效时不生效。
     * 类型：boolean
     * 默认值：false
     */
    autoHeight: makeBooleanProp(false),
    /**
     * * 如果textarea处于position:fixed区域，需要设置此属性为true。
     * 类型：boolean
     * 默认值：false
     */
    fixed: makeBooleanProp(false),
    /**
     * * 指定光标与键盘的距离，取textarea距离底部的距离和cursor-spacing指定的距离的最小值作为实际距离。
     * 类型：number
     * 默认值：0
     */
    cursorSpacing: makeNumberProp(0),
    /**
     * * 指定focus时的光标位置。
     * 类型：number
     * 默认值：-1
     */
    cursor: makeNumberProp(-1),
    /**
     * * 设置键盘右下角按钮的文字。
     * 类型：string
     * 默认值：'done'
     * 可选值有'done', 'go', 'next', 'search', 'send'
     */
    confirmType: String,
    /**
     * * 点击键盘右下角按钮时是否保持键盘不收起。
     * 类型：boolean
     * 默认值：false
     */
    confirmHold: makeBooleanProp(false),
    /**
     * * 是否显示键盘上方带有“完成”按钮那一栏。
     * 类型：boolean
     * 默认值：true
     */
    showConfirmBar: makeBooleanProp(true),
    /**
     * * 光标起始位置，自动聚集时有效，需与selection-end搭配使用。
     * 类型：number
     * 默认值：-1
     */
    selectionStart: makeNumberProp(-1),
    /**
     * * 光标结束位置，自动聚集时有效，需与selection-start搭配使用。
     * 类型：number
     * 默认值：-1
     */
    selectionEnd: makeNumberProp(-1),
    /**
     * * 键盘弹起时是否自动上推页面。
     * 类型：boolean
     * 默认值：true
     */
    adjustPosition: makeBooleanProp(true),
    /**
     * * 是否去掉iOS下的默认内边距。
     * 类型：boolean
     * 默认值：false
     */
    disableDefaultPadding: makeBooleanProp(false),
    /**
     * * focus状态下点击页面时是否不收起键盘。
     * 类型：boolean
     * 默认值：false
     */
    holdKeyboard: makeBooleanProp(false),
    // 非原生属性
    /**
     * * 显示为密码框。
     * 类型：boolean
     * 默认值：false
     */
    showPassword: makeBooleanProp(false),
    /**
     * * 是否显示清空按钮。
     * 类型：boolean
     * 默认值：false
     */
    clearable: makeBooleanProp(false),
    /**
     * * 输入框只读状态。
     * 类型：boolean
     * 默认值：false
     */
    readonly: makeBooleanProp(false),
    /**
     * * 前置图标，icon组件中的图标类名。
     * 类型：string
     */
    prefixIcon: String,
    /**
     * * 是否显示字数限制，需要同时设置maxlength。
     * 类型：boolean
     * 默认值：false
     */
    showWordLimit: makeBooleanProp(false),
    /**
     * 设置左侧标题。
     * 类型：string
     */
    label: String,
    /**
     * 设置左侧标题宽度。
     * 类型：string
     */
    labelWidth: makeStringProp(""),
    /**
     * * 设置输入框大小。
     * 类型：string
     */
    size: String,
    /**
     * * 设置输入框错误状态（红色）。
     * 类型：boolean
     * 默认值：false
     */
    error: makeBooleanProp(false),
    /**
     * * 当存在label属性时，设置标题和输入框垂直居中，默认为顶部居中。
     * 类型：boolean
     * 默认值：false
     */
    center: makeBooleanProp(false),
    /**
     * * 非cell类型下是否隐藏下划线。
     * 类型：boolean
     * 默认值：false
     */
    noBorder: makeBooleanProp(false),
    /**
     * * cell类型下必填样式。
     * 类型：boolean
     * 默认值：false
     */
    required: makeBooleanProp(false),
    /**
     * * 表单域model字段名，在使用表单校验功能的情况下，该属性是必填的。
     * 类型：string
     */
    prop: makeStringProp(""),
    /**
     * * 表单验证规则。
     * 类型：FormItemRule[]
     * 默认值：[]
     */
    rules: makeArrayProp(),
    /**
     * 显示清除图标的时机，always 表示输入框不为空时展示，focus 表示输入框聚焦且不为空时展示
     * 类型: "focus" | "always"
     * 默认值: "always"
     */
    clearTrigger: makeStringProp("always"),
    /**
     * 是否在点击清除按钮时聚焦输入框
     * 类型: boolean
     * 默认值: true
     */
    focusWhenClear: makeBooleanProp(true),
    /**
     * 是否忽略组件内对文本合成系统事件的处理。为 false 时将触发 compositionstart、compositionend、compositionupdate 事件，且在文本合成期间会触发 input 事件
     * 类型: boolean
     * 默认值: true
     */
    ignoreCompositionEvent: makeBooleanProp(true),
    /**
     * 它提供了用户在编辑元素或其内容时可能输入的数据类型的提示。在符合条件的高版本webview里，uni-app的web和app-vue平台中可使用本属性。
     * 类型: InputMode
     * 可选值: "none" | "text" | "tel" | "url" | "email" | "numeric" | "decimal" | "search" | "password"
     * 默认值: "text"
     */
    inputmode: makeStringProp("text"),
    /**
     * 必填标记位置，可选值：before（标签前）、after（标签后）
     */
    markerSide: makeStringProp("before"),
    /**
     * 支付宝小程序，可以在 input / textarea 组件中加上 enableNative="{{false}}"，避免 textarea 弹出键盘后出现内容上移
     * 仅支付宝小程序支持
     * 类型: boolean
     * 默认值: true
     */
    enableNative: makeBooleanProp(true)
  });
  const __default__ = {
    name: "wd-textarea",
    options: {
      virtualHost: true,
      addGlobalClass: true,
      styleIsolation: "shared"
    }
  };
  const _sfc_main$7 = /* @__PURE__ */ vue.defineComponent(__spreadProps(__spreadValues({}, __default__), {
    props: textareaProps,
    emits: [
      "update:modelValue",
      "clear",
      "blur",
      "focus",
      "input",
      "keyboardheightchange",
      "confirm",
      "linechange",
      "clickprefixicon",
      "click"
    ],
    setup(__props, { emit: __emit }) {
      const { translate } = useTranslate("textarea");
      const props = __props;
      const emit = __emit;
      const slots = vue.useSlots();
      const placeholderValue = vue.computed(() => {
        return isDef(props.placeholder) ? props.placeholder : translate("placeholder");
      });
      const clearing = vue.ref(false);
      const focused = vue.ref(false);
      const focusing = vue.ref(false);
      const inputValue = vue.ref("");
      const cell = useCell();
      vue.watch(
        () => props.focus,
        (newValue) => {
          focused.value = newValue;
        },
        { immediate: true, deep: true }
      );
      vue.watch(
        () => props.modelValue,
        (newValue) => {
          inputValue.value = isDef(newValue) ? String(newValue) : "";
        },
        { immediate: true, deep: true }
      );
      const { parent: form } = useParent(FORM_KEY);
      const showClear = vue.computed(() => {
        const { disabled, readonly, clearable, clearTrigger } = props;
        if (clearable && !readonly && !disabled && inputValue.value && (clearTrigger === "always" || props.clearTrigger === "focus" && focusing.value)) {
          return true;
        } else {
          return false;
        }
      });
      const showWordCount = vue.computed(() => {
        const { disabled, readonly, maxlength, showWordLimit } = props;
        return Boolean(!disabled && !readonly && isDef(maxlength) && maxlength > -1 && showWordLimit);
      });
      const errorMessage = vue.computed(() => {
        if (form && props.prop && form.errorMessages && form.errorMessages[props.prop]) {
          return form.errorMessages[props.prop];
        } else {
          return "";
        }
      });
      const isRequired = vue.computed(() => {
        let formRequired = false;
        if (form && form.props.rules) {
          const rules = form.props.rules;
          for (const key in rules) {
            if (Object.prototype.hasOwnProperty.call(rules, key) && key === props.prop && Array.isArray(rules[key])) {
              formRequired = rules[key].some((rule) => rule.required);
            }
          }
        }
        return props.required || props.rules.some((rule) => rule.required) || formRequired;
      });
      const currentLength = vue.computed(() => {
        return Array.from(String(formatValue(props.modelValue))).length;
      });
      const rootClass = vue.computed(() => {
        return `wd-textarea   ${props.label || slots.label ? "is-cell" : ""} ${props.center ? "is-center" : ""} ${cell.border.value ? "is-border" : ""} ${props.size ? "is-" + props.size : ""} ${props.error ? "is-error" : ""} ${props.disabled ? "is-disabled" : ""} ${props.autoHeight ? "is-auto-height" : ""} ${currentLength.value > 0 ? "is-not-empty" : ""}  ${props.noBorder ? "is-no-border" : ""} ${props.customClass}`;
      });
      vue.computed(() => {
        return `wd-textarea__label ${props.customLabelClass}`;
      });
      const inputPlaceholderClass = vue.computed(() => {
        return `wd-textarea__placeholder  ${props.placeholderClass}`;
      });
      const countClass = vue.computed(() => {
        return `${currentLength.value > 0 ? "wd-textarea__count-current" : ""} ${currentLength.value > props.maxlength ? "is-error" : ""}`;
      });
      const labelStyle = vue.computed(() => {
        return props.labelWidth ? objToStyle({
          "min-width": props.labelWidth,
          "max-width": props.labelWidth
        }) : "";
      });
      vue.onBeforeMount(() => {
        initState();
      });
      function initState() {
        inputValue.value = formatValue(inputValue.value);
        emit("update:modelValue", inputValue.value);
      }
      function formatValue(value) {
        if (value === null || value === void 0)
          return "";
        const { maxlength, showWordLimit } = props;
        if (showWordLimit && maxlength !== -1 && String(value).length > maxlength) {
          return value.toString().substring(0, maxlength);
        }
        return `${value}`;
      }
      function handleClear() {
        return __async(this, null, function* () {
          focusing.value = false;
          inputValue.value = "";
          if (props.focusWhenClear) {
            clearing.value = true;
            focused.value = false;
          }
          yield pause();
          if (props.focusWhenClear) {
            focused.value = true;
            focusing.value = true;
          }
          emit("update:modelValue", inputValue.value);
          emit("clear");
        });
      }
      function handleBlur(_0) {
        return __async(this, arguments, function* ({ detail }) {
          yield pause(150);
          if (clearing.value) {
            clearing.value = false;
            return;
          }
          focusing.value = false;
          emit("blur", {
            value: inputValue.value,
            cursor: detail.cursor ? detail.cursor : null
          });
        });
      }
      function handleFocus({ detail }) {
        focusing.value = true;
        emit("focus", detail);
      }
      function handleInput({ detail }) {
        inputValue.value = formatValue(inputValue.value);
        emit("update:modelValue", inputValue.value);
        emit("input", detail);
      }
      function handleKeyboardheightchange({ detail }) {
        emit("keyboardheightchange", detail);
      }
      function handleConfirm({ detail }) {
        emit("confirm", detail);
      }
      function handleLineChange({ detail }) {
        emit("linechange", detail);
      }
      function onClickPrefixIcon() {
        emit("clickprefixicon");
      }
      return (_ctx, _cache) => {
        return vue.openBlock(), vue.createElementBlock(
          "view",
          {
            class: vue.normalizeClass(rootClass.value),
            style: vue.normalizeStyle(_ctx.customStyle)
          },
          [
            _ctx.label || _ctx.$slots.label ? (vue.openBlock(), vue.createElementBlock(
              "view",
              {
                key: 0,
                class: "wd-textarea__label",
                style: vue.normalizeStyle(labelStyle.value)
              },
              [
                isRequired.value && _ctx.markerSide === "before" ? (vue.openBlock(), vue.createElementBlock("text", {
                  key: 0,
                  class: "wd-textarea__required wd-textarea__required--left"
                }, "*")) : vue.createCommentVNode("v-if", true),
                _ctx.prefixIcon || _ctx.$slots.prefix ? (vue.openBlock(), vue.createElementBlock("view", {
                  key: 1,
                  class: "wd-textarea__prefix"
                }, [
                  _ctx.prefixIcon && !_ctx.$slots.prefix ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 0,
                    "custom-class": "wd-textarea__icon",
                    name: _ctx.prefixIcon,
                    onClick: onClickPrefixIcon
                  }, null, 8, ["name"])) : vue.renderSlot(_ctx.$slots, "prefix", { key: 1 }, void 0, true)
                ])) : vue.createCommentVNode("v-if", true),
                vue.createElementVNode("view", { class: "wd-textarea__label-inner" }, [
                  _ctx.label && !_ctx.$slots.label ? (vue.openBlock(), vue.createElementBlock(
                    "text",
                    { key: 0 },
                    vue.toDisplayString(_ctx.label),
                    1
                    /* TEXT */
                  )) : _ctx.$slots.label ? vue.renderSlot(_ctx.$slots, "label", { key: 1 }, void 0, true) : vue.createCommentVNode("v-if", true)
                ]),
                isRequired.value && _ctx.markerSide === "after" ? (vue.openBlock(), vue.createElementBlock("text", {
                  key: 2,
                  class: "wd-textarea__required"
                }, "*")) : vue.createCommentVNode("v-if", true)
              ],
              4
              /* STYLE */
            )) : vue.createCommentVNode("v-if", true),
            vue.createCommentVNode(" 文本域 "),
            vue.createElementVNode(
              "view",
              {
                class: vue.normalizeClass(`wd-textarea__value ${showClear.value ? "is-suffix" : ""} ${_ctx.customTextareaContainerClass} ${showWordCount.value ? "is-show-limit" : ""}`)
              },
              [
                vue.withDirectives(vue.createElementVNode("textarea", {
                  class: vue.normalizeClass(`wd-textarea__inner ${_ctx.customTextareaClass}`),
                  "onUpdate:modelValue": _cache[0] || (_cache[0] = ($event) => inputValue.value = $event),
                  "show-count": false,
                  placeholder: placeholderValue.value,
                  disabled: _ctx.disabled || _ctx.readonly,
                  "enable-native": _ctx.enableNative,
                  maxlength: _ctx.maxlength,
                  focus: focused.value,
                  "auto-focus": _ctx.autoFocus,
                  "placeholder-style": _ctx.placeholderStyle,
                  "placeholder-class": inputPlaceholderClass.value,
                  "auto-height": _ctx.autoHeight,
                  "cursor-spacing": _ctx.cursorSpacing,
                  fixed: _ctx.fixed,
                  cursor: _ctx.cursor,
                  "show-confirm-bar": _ctx.showConfirmBar,
                  "selection-start": _ctx.selectionStart,
                  "selection-end": _ctx.selectionEnd,
                  "adjust-position": _ctx.adjustPosition,
                  "hold-keyboard": _ctx.holdKeyboard,
                  "confirm-type": _ctx.confirmType,
                  "confirm-hold": _ctx.confirmHold,
                  "disable-default-padding": _ctx.disableDefaultPadding,
                  ignoreCompositionEvent: _ctx.ignoreCompositionEvent,
                  inputmode: _ctx.inputmode,
                  onInput: handleInput,
                  onFocus: handleFocus,
                  onBlur: handleBlur,
                  onConfirm: handleConfirm,
                  onLinechange: handleLineChange,
                  onKeyboardheightchange: handleKeyboardheightchange
                }, null, 42, ["placeholder", "disabled", "enable-native", "maxlength", "focus", "auto-focus", "placeholder-style", "placeholder-class", "auto-height", "cursor-spacing", "fixed", "cursor", "show-confirm-bar", "selection-start", "selection-end", "adjust-position", "hold-keyboard", "confirm-type", "confirm-hold", "disable-default-padding", "ignoreCompositionEvent", "inputmode"]), [
                  [vue.vModelText, inputValue.value]
                ]),
                errorMessage.value ? (vue.openBlock(), vue.createElementBlock(
                  "view",
                  {
                    key: 0,
                    class: "wd-textarea__error-message"
                  },
                  vue.toDisplayString(errorMessage.value),
                  1
                  /* TEXT */
                )) : vue.createCommentVNode("v-if", true),
                props.readonly ? (vue.openBlock(), vue.createElementBlock("view", {
                  key: 1,
                  class: "wd-textarea__readonly-mask"
                })) : vue.createCommentVNode("v-if", true),
                vue.createElementVNode("view", { class: "wd-textarea__suffix" }, [
                  showClear.value ? (vue.openBlock(), vue.createBlock(wdIcon, {
                    key: 0,
                    "custom-class": "wd-textarea__clear",
                    name: "error-fill",
                    onClick: handleClear
                  })) : vue.createCommentVNode("v-if", true),
                  showWordCount.value ? (vue.openBlock(), vue.createElementBlock("view", {
                    key: 1,
                    class: "wd-textarea__count"
                  }, [
                    vue.createElementVNode(
                      "text",
                      {
                        class: vue.normalizeClass(countClass.value)
                      },
                      vue.toDisplayString(currentLength.value),
                      3
                      /* TEXT, CLASS */
                    ),
                    vue.createTextVNode(
                      " /" + vue.toDisplayString(_ctx.maxlength),
                      1
                      /* TEXT */
                    )
                  ])) : vue.createCommentVNode("v-if", true)
                ])
              ],
              2
              /* CLASS */
            )
          ],
          6
          /* CLASS, STYLE */
        );
      };
    }
  }));
  const __easycom_1 = /* @__PURE__ */ _export_sfc(_sfc_main$7, [["__scopeId", "data-v-324b46d3"]]);
  const _sfc_main$6 = /* @__PURE__ */ vue.defineComponent({
    __name: "create",
    setup(__props) {
      const coupleStore = useCoupleStore();
      const form = vue.ref({
        title: "",
        description: "",
        category: "custom",
        points: 10,
        deadline: ""
      });
      const loading = vue.ref(false);
      const categories = [
        { value: "housework", label: "家务" },
        { value: "romance", label: "浪漫" },
        { value: "health", label: "健康" },
        { value: "learning", label: "学习" },
        { value: "custom", label: "自定义" }
      ];
      const handleSubmit = () => __async(this, null, function* () {
        if (!form.value.title.trim()) {
          uni.showToast({ title: "请输入任务标题", icon: "none" });
          return;
        }
        loading.value = true;
        try {
          yield createTask({
            title: form.value.title,
            description: form.value.description || void 0,
            category: form.value.category,
            points: form.value.points,
            assigneeId: coupleStore.partnerId,
            deadline: form.value.deadline || void 0
          });
          uni.showToast({ title: "创建成功", icon: "success" });
          setTimeout(() => {
            uni.navigateBack();
          }, 1500);
        } catch (e) {
          formatAppLog("error", "at pages/task/create.vue:49", e);
        } finally {
          loading.value = false;
        }
      });
      return (_ctx, _cache) => {
        const _component_wd_input = resolveEasycom(vue.resolveDynamicComponent("wd-input"), __easycom_0);
        const _component_wd_textarea = resolveEasycom(vue.resolveDynamicComponent("wd-textarea"), __easycom_1);
        const _component_wd_slider = resolveEasycom(vue.resolveDynamicComponent("wd-slider"), __easycom_2);
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => [
                vue.createElementVNode("view", { class: "min-h-screen bg-gray-50 px-4 py-4" }, [
                  vue.createElementVNode("view", { class: "rounded-2xl bg-white p-5 shadow-sm" }, [
                    vue.createVNode(_component_wd_input, {
                      modelValue: vue.unref(form).title,
                      "onUpdate:modelValue": _cache[0] || (_cache[0] = ($event) => vue.unref(form).title = $event),
                      label: "任务标题",
                      placeholder: "请输入任务标题",
                      maxlength: 100,
                      clearable: ""
                    }, null, 8, ["modelValue"]),
                    vue.createVNode(_component_wd_textarea, {
                      modelValue: vue.unref(form).description,
                      "onUpdate:modelValue": _cache[1] || (_cache[1] = ($event) => vue.unref(form).description = $event),
                      label: "任务描述",
                      placeholder: "请输入任务描述（选填）",
                      maxlength: 500
                    }, null, 8, ["modelValue"]),
                    vue.createElementVNode("view", { class: "mb-4 mt-4" }, [
                      vue.createElementVNode("text", { class: "mb-2 block text-sm text-gray-600" }, "任务分类"),
                      vue.createElementVNode("view", { class: "flex flex-wrap gap-2" }, [
                        (vue.openBlock(), vue.createElementBlock(
                          vue.Fragment,
                          null,
                          vue.renderList(categories, (cat) => {
                            return vue.createElementVNode("view", {
                              key: cat.value,
                              class: vue.normalizeClass(["rounded-full px-4 py-1.5 text-sm", vue.unref(form).category === cat.value ? "bg-pink-500 text-white" : "bg-gray-100 text-gray-600"]),
                              onClick: ($event) => vue.unref(form).category = cat.value
                            }, vue.toDisplayString(cat.label), 11, ["onClick"]);
                          }),
                          64
                          /* STABLE_FRAGMENT */
                        ))
                      ])
                    ]),
                    vue.createElementVNode("view", { class: "mb-4" }, [
                      vue.createElementVNode(
                        "text",
                        { class: "mb-2 block text-sm text-gray-600" },
                        "奖励积分: " + vue.toDisplayString(vue.unref(form).points),
                        1
                        /* TEXT */
                      ),
                      vue.createVNode(_component_wd_slider, {
                        modelValue: vue.unref(form).points,
                        "onUpdate:modelValue": _cache[2] || (_cache[2] = ($event) => vue.unref(form).points = $event),
                        min: 1,
                        max: 100,
                        step: 1
                      }, null, 8, ["modelValue"])
                    ]),
                    vue.createVNode(_component_wd_button, {
                      type: "primary",
                      size: "large",
                      round: "",
                      block: "",
                      loading: vue.unref(loading),
                      class: "mt-4",
                      onClick: handleSubmit
                    }, {
                      default: vue.withCtx(() => [
                        vue.createTextVNode(" 创建任务 ")
                      ]),
                      _: 1
                      /* STABLE */
                    }, 8, ["loading"])
                  ])
                ])
              ]),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  });
  const _sfc_main$5 = /* @__PURE__ */ vue.defineComponent({
    __name: "detail",
    setup(__props) {
      const task = vue.ref(null);
      const loading = vue.ref(false);
      const statusLabels = {
        pending: "待接受",
        accepted: "已接受",
        in_progress: "进行中",
        completed: "待确认",
        confirmed: "已完成",
        rejected: "已拒绝",
        cancelled: "已取消"
      };
      const categoryLabels = {
        housework: "家务",
        romance: "浪漫",
        health: "健康",
        learning: "学习",
        custom: "自定义"
      };
      const fetchDetail = (id) => __async(this, null, function* () {
        loading.value = true;
        try {
          task.value = yield getTaskDetail(id);
        } catch (e) {
          formatAppLog("error", "at pages/task/detail.vue:34", e);
        } finally {
          loading.value = false;
        }
      });
      const handleAction = (action) => __async(this, null, function* () {
        if (!task.value)
          return;
        try {
          const actionMap = {
            accept: acceptTask,
            start: startTask,
            complete: completeTask,
            confirm: confirmTask,
            reject: rejectTask,
            cancel: cancelTask
          };
          const fn = actionMap[action];
          if (fn) {
            yield fn(task.value.id);
            uni.showToast({ title: "操作成功", icon: "success" });
            fetchDetail(task.value.id);
          }
        } catch (e) {
          formatAppLog("error", "at pages/task/detail.vue:60", e);
        }
      });
      onLoad((options) => {
        if (options == null ? void 0 : options.id) {
          fetchDetail(options.id);
        }
      });
      return (_ctx, _cache) => {
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => [
                vue.createElementVNode("view", { class: "min-h-screen bg-gray-50 px-4 py-4" }, [
                  vue.unref(task) ? (vue.openBlock(), vue.createElementBlock("view", {
                    key: 0,
                    class: "rounded-2xl bg-white p-5 shadow-sm"
                  }, [
                    vue.createElementVNode("view", { class: "mb-4 flex items-center justify-between" }, [
                      vue.createElementVNode(
                        "text",
                        { class: "text-xl font-bold text-gray-800" },
                        vue.toDisplayString(vue.unref(task).title),
                        1
                        /* TEXT */
                      ),
                      vue.createElementVNode(
                        "view",
                        { class: "rounded-full bg-pink-100 px-3 py-1 text-xs text-pink-600" },
                        vue.toDisplayString(statusLabels[vue.unref(task).status]),
                        1
                        /* TEXT */
                      )
                    ]),
                    vue.unref(task).description ? (vue.openBlock(), vue.createElementBlock("view", {
                      key: 0,
                      class: "mb-4"
                    }, [
                      vue.createElementVNode(
                        "text",
                        { class: "text-sm text-gray-600" },
                        vue.toDisplayString(vue.unref(task).description),
                        1
                        /* TEXT */
                      )
                    ])) : vue.createCommentVNode("v-if", true),
                    vue.createElementVNode("view", { class: "mb-4 space-y-2 rounded-xl bg-gray-50 p-4" }, [
                      vue.createElementVNode("view", { class: "flex justify-between" }, [
                        vue.createElementVNode("text", { class: "text-sm text-gray-400" }, "分类"),
                        vue.createElementVNode(
                          "text",
                          { class: "text-sm text-gray-700" },
                          vue.toDisplayString(categoryLabels[vue.unref(task).category] || vue.unref(task).category),
                          1
                          /* TEXT */
                        )
                      ]),
                      vue.createElementVNode("view", { class: "flex justify-between" }, [
                        vue.createElementVNode("text", { class: "text-sm text-gray-400" }, "奖励积分"),
                        vue.createElementVNode(
                          "text",
                          { class: "text-sm font-bold text-orange-500" },
                          "+" + vue.toDisplayString(vue.unref(task).points),
                          1
                          /* TEXT */
                        )
                      ]),
                      vue.unref(task).deadline ? (vue.openBlock(), vue.createElementBlock("view", {
                        key: 0,
                        class: "flex justify-between"
                      }, [
                        vue.createElementVNode("text", { class: "text-sm text-gray-400" }, "截止时间"),
                        vue.createElementVNode(
                          "text",
                          { class: "text-sm text-gray-700" },
                          vue.toDisplayString(new Date(vue.unref(task).deadline).toLocaleDateString()),
                          1
                          /* TEXT */
                        )
                      ])) : vue.createCommentVNode("v-if", true),
                      vue.createElementVNode("view", { class: "flex justify-between" }, [
                        vue.createElementVNode("text", { class: "text-sm text-gray-400" }, "创建时间"),
                        vue.createElementVNode(
                          "text",
                          { class: "text-sm text-gray-700" },
                          vue.toDisplayString(new Date(vue.unref(task).createdAt).toLocaleDateString()),
                          1
                          /* TEXT */
                        )
                      ]),
                      vue.unref(task).completedAt ? (vue.openBlock(), vue.createElementBlock("view", {
                        key: 1,
                        class: "flex justify-between"
                      }, [
                        vue.createElementVNode("text", { class: "text-sm text-gray-400" }, "完成时间"),
                        vue.createElementVNode(
                          "text",
                          { class: "text-sm text-gray-700" },
                          vue.toDisplayString(new Date(vue.unref(task).completedAt).toLocaleDateString()),
                          1
                          /* TEXT */
                        )
                      ])) : vue.createCommentVNode("v-if", true)
                    ]),
                    vue.createCommentVNode(" 操作按钮 "),
                    vue.createElementVNode("view", { class: "flex flex-col gap-3" }, [
                      vue.unref(task).status === "pending" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                        key: 0,
                        type: "primary",
                        block: "",
                        round: "",
                        onClick: _cache[0] || (_cache[0] = ($event) => handleAction("accept"))
                      }, {
                        default: vue.withCtx(() => [
                          vue.createTextVNode(" 接受任务 ")
                        ]),
                        _: 1
                        /* STABLE */
                      })) : vue.createCommentVNode("v-if", true),
                      vue.unref(task).status === "accepted" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                        key: 1,
                        type: "primary",
                        block: "",
                        round: "",
                        onClick: _cache[1] || (_cache[1] = ($event) => handleAction("start"))
                      }, {
                        default: vue.withCtx(() => [
                          vue.createTextVNode(" 开始执行 ")
                        ]),
                        _: 1
                        /* STABLE */
                      })) : vue.createCommentVNode("v-if", true),
                      vue.unref(task).status === "in_progress" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                        key: 2,
                        type: "success",
                        block: "",
                        round: "",
                        onClick: _cache[2] || (_cache[2] = ($event) => handleAction("complete"))
                      }, {
                        default: vue.withCtx(() => [
                          vue.createTextVNode(" 标记完成 ")
                        ]),
                        _: 1
                        /* STABLE */
                      })) : vue.createCommentVNode("v-if", true),
                      vue.unref(task).status === "completed" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                        key: 3,
                        type: "primary",
                        block: "",
                        round: "",
                        onClick: _cache[3] || (_cache[3] = ($event) => handleAction("confirm"))
                      }, {
                        default: vue.withCtx(() => [
                          vue.createTextVNode(" 确认完成 ")
                        ]),
                        _: 1
                        /* STABLE */
                      })) : vue.createCommentVNode("v-if", true),
                      vue.unref(task).status === "completed" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                        key: 4,
                        type: "error",
                        block: "",
                        round: "",
                        onClick: _cache[4] || (_cache[4] = ($event) => handleAction("reject"))
                      }, {
                        default: vue.withCtx(() => [
                          vue.createTextVNode(" 拒绝 ")
                        ]),
                        _: 1
                        /* STABLE */
                      })) : vue.createCommentVNode("v-if", true),
                      ["pending", "accepted", "in_progress"].includes(vue.unref(task).status) ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                        key: 5,
                        type: "text",
                        block: "",
                        onClick: _cache[5] || (_cache[5] = ($event) => handleAction("cancel"))
                      }, {
                        default: vue.withCtx(() => [
                          vue.createTextVNode(" 取消任务 ")
                        ]),
                        _: 1
                        /* STABLE */
                      })) : vue.createCommentVNode("v-if", true)
                    ])
                  ])) : vue.createCommentVNode("v-if", true)
                ])
              ]),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  });
  const _sfc_main$4 = /* @__PURE__ */ vue.defineComponent({
    __name: "task",
    setup(__props) {
      const coupleStore = useCoupleStore();
      const tokenStore = useTokenStore();
      const userStore = useUserStore();
      const activeTab = vue.ref("all");
      const taskList = vue.ref([]);
      const loading = vue.ref(false);
      const page = vue.ref(1);
      const finished = vue.ref(false);
      const loginLoading = vue.ref(false);
      const statusLabels = {
        pending: "待接受",
        accepted: "已接受",
        in_progress: "进行中",
        completed: "待确认",
        confirmed: "已完成",
        rejected: "已拒绝",
        cancelled: "已取消"
      };
      const statusColors = {
        pending: "bg-warning/10 text-warning",
        accepted: "bg-blue-500/10 text-blue-500",
        in_progress: "bg-purple-500/10 text-purple-500",
        completed: "bg-accent/10 text-accent",
        confirmed: "bg-success/10 text-success",
        rejected: "bg-danger/10 text-danger",
        cancelled: "bg-gray-200 text-gray-400"
      };
      const fetchTasks = (isRefresh = false) => __async(this, null, function* () {
        if (!coupleStore.isBound)
          return;
        if (isRefresh) {
          page.value = 1;
          finished.value = false;
        }
        loading.value = true;
        try {
          const query = { page: page.value, pageSize: 10 };
          if (activeTab.value === "mine")
            query.role = "assignee";
          else if (activeTab.value === "created")
            query.role = "creator";
          const res = yield getTaskList(query);
          if (isRefresh) {
            taskList.value = res.list;
          } else {
            taskList.value.push(...res.list);
          }
          if (taskList.value.length >= res.total) {
            finished.value = true;
          }
        } catch (e) {
          formatAppLog("error", "at pages/task/task.vue:66", e);
        } finally {
          loading.value = false;
        }
      });
      const handleWxLogin = () => __async(this, null, function* () {
        loginLoading.value = true;
        try {
          const code = yield new Promise((resolve, reject) => {
            uni.login({
              success: (res2) => {
                if (res2.code)
                  resolve(res2.code);
                else
                  reject(new Error("获取登录凭证失败"));
              },
              fail: reject
            });
          });
          const res = yield wxLoginRomantic({ code });
          tokenStore.setTokenInfo({ token: res.token, expiresIn: 7 * 24 * 60 * 60 });
          userStore.setUserInfo({
            userId: res.user.id,
            username: res.user.nickname,
            nickname: res.user.nickname,
            avatar: res.user.avatar
          });
          uni.showToast({ title: "登录成功", icon: "success" });
        } catch (e) {
          formatAppLog("error", "at pages/task/task.vue:100", "登录失败", e);
          uni.showToast({ title: (e == null ? void 0 : e.message) || "登录失败", icon: "none" });
        } finally {
          loginLoading.value = false;
        }
      });
      const switchTab = (tab) => {
        activeTab.value = tab;
        fetchTasks(true);
      };
      const handleAction = (task, action) => __async(this, null, function* () {
        try {
          const actionMap = {
            accept: acceptTask,
            start: startTask,
            complete: completeTask,
            confirm: confirmTask,
            reject: rejectTask,
            cancel: cancelTask
          };
          const fn = actionMap[action];
          if (fn) {
            yield fn(task.id);
            uni.showToast({ title: "操作成功", icon: "success" });
            fetchTasks(true);
          }
        } catch (e) {
          formatAppLog("error", "at pages/task/task.vue:132", e);
        }
      });
      const goCreate = () => {
        uni.navigateTo({ url: "/pages/task/create" });
      };
      const goDetail = (id) => {
        uni.navigateTo({ url: `/pages/task/detail?id=${id}` });
      };
      const goToBind = () => {
        uni.navigateTo({ url: "/pages/couple/bind" });
      };
      onShow(() => {
        tokenStore.updateNowTime();
        fetchTasks(true);
      });
      return (_ctx, _cache) => {
        const _component_wd_button = resolveEasycom(vue.resolveDynamicComponent("wd-button"), __easycom_0$1);
        const _component_layout_default_uni = vue.resolveComponent("layout-default-uni");
        const _component_global_ku_root = vue.resolveComponent("global-ku-root");
        return vue.openBlock(), vue.createBlock(_component_global_ku_root, null, {
          default: vue.withCtx(() => [
            vue.createVNode(_component_layout_default_uni, null, {
              default: vue.withCtx(() => [
                vue.createElementVNode("view", { class: "min-h-screen bg-gradient-to-b from-romantic-blush via-white to-romantic-peach/30 pb-safe" }, [
                  vue.createCommentVNode(" 未登录提示 "),
                  !vue.unref(tokenStore).hasLogin ? (vue.openBlock(), vue.createElementBlock("view", {
                    key: 0,
                    class: "flex min-h-[70vh] flex-col items-center justify-center px-8"
                  }, [
                    vue.createElementVNode("view", { class: "relative mb-8 h-32 w-32" }, [
                      vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-gradient-to-br from-romantic-rose/20 to-romantic-pink/20 animate-pulse" }),
                      vue.createElementVNode("view", { class: "absolute inset-2 rounded-full bg-gradient-to-br from-romantic-rose/30 to-romantic-pink/30" }),
                      vue.createElementVNode("view", { class: "absolute inset-0 center" }, [
                        vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-6xl text-primary" })
                      ])
                    ]),
                    vue.createElementVNode("text", { class: "mb-2 text-xl font-bold text-text" }, "请先登录"),
                    vue.createElementVNode("text", { class: "mb-8 text-center text-sm text-text-muted" }, "登录后可一起完成任务赚积分"),
                    vue.createVNode(_component_wd_button, {
                      type: "primary",
                      size: "large",
                      round: "",
                      "custom-class": "!bg-primary !shadow-lg",
                      onClick: handleWxLogin
                    }, {
                      default: vue.withCtx(() => [
                        vue.createTextVNode(" 微信登录 ")
                      ]),
                      _: 1
                      /* STABLE */
                    })
                  ])) : !vue.unref(coupleStore).isBound ? (vue.openBlock(), vue.createElementBlock(
                    vue.Fragment,
                    { key: 1 },
                    [
                      vue.createCommentVNode(" 未绑定提示 "),
                      vue.createElementVNode("view", { class: "flex min-h-[70vh] flex-col items-center justify-center px-8" }, [
                        vue.createCommentVNode(" 爱心动画容器 "),
                        vue.createElementVNode("view", { class: "relative mb-8 h-32 w-32" }, [
                          vue.createElementVNode("view", { class: "absolute inset-0 rounded-full bg-gradient-to-br from-romantic-rose/20 to-romantic-pink/20 animate-pulse" }),
                          vue.createElementVNode("view", { class: "absolute inset-2 rounded-full bg-gradient-to-br from-romantic-rose/30 to-romantic-pink/30" }),
                          vue.createElementVNode("view", { class: "absolute inset-0 center" }, [
                            vue.createElementVNode("text", { class: "i-carbon-favorite-filled text-6xl text-primary" })
                          ])
                        ]),
                        vue.createElementVNode("text", { class: "mb-2 text-xl font-bold text-text" }, "还没有绑定另一半"),
                        vue.createElementVNode("text", { class: "mb-8 text-center text-sm text-text-muted" }, "绑定后可一起完成任务赚积分"),
                        vue.createVNode(_component_wd_button, {
                          type: "primary",
                          size: "large",
                          round: "",
                          "custom-class": "!bg-primary !shadow-lg",
                          onClick: goToBind
                        }, {
                          default: vue.withCtx(() => [
                            vue.createTextVNode(" 去绑定 ")
                          ]),
                          _: 1
                          /* STABLE */
                        })
                      ])
                    ],
                    2112
                    /* STABLE_FRAGMENT, DEV_ROOT_FRAGMENT */
                  )) : (vue.openBlock(), vue.createElementBlock("view", { key: 2 }, [
                    vue.createCommentVNode(" Tab 切换 "),
                    vue.createElementVNode("view", { class: "sticky top-0 z-10 bg-white/95 backdrop-blur-sm px-4 shadow-sm" }, [
                      vue.createElementVNode("view", { class: "flex" }, [
                        (vue.openBlock(), vue.createElementBlock(
                          vue.Fragment,
                          null,
                          vue.renderList([{ key: "all", label: "全部" }, { key: "mine", label: "我执行的" }, { key: "created", label: "我创建的" }], (tab) => {
                            return vue.createElementVNode("view", {
                              key: tab.key,
                              class: vue.normalizeClass(["flex-1 py-3.5 text-center text-sm transition-colors cursor-pointer", vue.unref(activeTab) === tab.key ? "text-primary font-bold" : "text-text-muted"]),
                              onClick: ($event) => switchTab(tab.key)
                            }, [
                              vue.createElementVNode(
                                "text",
                                null,
                                vue.toDisplayString(tab.label),
                                1
                                /* TEXT */
                              ),
                              vue.unref(activeTab) === tab.key ? (vue.openBlock(), vue.createElementBlock("view", {
                                key: 0,
                                class: "mx-auto mt-1 h-0.5 w-6 rounded-full bg-primary"
                              })) : vue.createCommentVNode("v-if", true)
                            ], 10, ["onClick"]);
                          }),
                          64
                          /* STABLE_FRAGMENT */
                        ))
                      ])
                    ]),
                    vue.createCommentVNode(" 任务列表 "),
                    vue.createElementVNode("view", { class: "px-4 pt-4" }, [
                      (vue.openBlock(true), vue.createElementBlock(
                        vue.Fragment,
                        null,
                        vue.renderList(vue.unref(taskList), (task) => {
                          return vue.openBlock(), vue.createElementBlock("view", {
                            key: task.id,
                            class: "glass-card mb-3 overflow-hidden soft-shadow active:scale-99 transition-transform cursor-pointer",
                            onClick: ($event) => goDetail(task.id)
                          }, [
                            vue.createCommentVNode(" 左侧色条 "),
                            vue.createElementVNode("view", { class: "flex" }, [
                              vue.createElementVNode(
                                "view",
                                {
                                  class: vue.normalizeClass(["w-1 shrink-0", task.status === "confirmed" ? "bg-success" : task.status === "in_progress" ? "bg-purple-500" : "bg-primary"])
                                },
                                null,
                                2
                                /* CLASS */
                              ),
                              vue.createElementVNode("view", { class: "flex-1 p-4" }, [
                                vue.createElementVNode("view", { class: "mb-2 flex items-start justify-between gap-2" }, [
                                  vue.createElementVNode(
                                    "text",
                                    { class: "flex-1 text-base font-bold text-text line-clamp-1" },
                                    vue.toDisplayString(task.title),
                                    1
                                    /* TEXT */
                                  ),
                                  vue.createElementVNode(
                                    "view",
                                    {
                                      class: vue.normalizeClass(["shrink-0 rounded-full px-2.5 py-1 text-xs font-medium", statusColors[task.status]])
                                    },
                                    vue.toDisplayString(statusLabels[task.status]),
                                    3
                                    /* TEXT, CLASS */
                                  )
                                ]),
                                task.description ? (vue.openBlock(), vue.createElementBlock("view", {
                                  key: 0,
                                  class: "mb-3"
                                }, [
                                  vue.createElementVNode(
                                    "text",
                                    { class: "line-clamp-2 text-sm text-text-muted" },
                                    vue.toDisplayString(task.description),
                                    1
                                    /* TEXT */
                                  )
                                ])) : vue.createCommentVNode("v-if", true),
                                vue.createElementVNode("view", { class: "flex items-center justify-between" }, [
                                  vue.createElementVNode("view", { class: "flex items-center gap-3" }, [
                                    vue.createElementVNode("view", { class: "flex items-center gap-1 rounded-full bg-accent/10 px-2 py-0.5" }, [
                                      vue.createElementVNode("text", { class: "i-carbon-star-filled text-xs text-accent" }),
                                      vue.createElementVNode(
                                        "text",
                                        { class: "text-xs font-medium text-accent" },
                                        "+" + vue.toDisplayString(task.points),
                                        1
                                        /* TEXT */
                                      )
                                    ]),
                                    task.deadline ? (vue.openBlock(), vue.createElementBlock("text", {
                                      key: 0,
                                      class: "flex items-center gap-1 text-xs text-text-muted"
                                    }, [
                                      vue.createElementVNode("text", { class: "i-carbon-time" }),
                                      vue.createTextVNode(
                                        " " + vue.toDisplayString(new Date(task.deadline).toLocaleDateString()),
                                        1
                                        /* TEXT */
                                      )
                                    ])) : vue.createCommentVNode("v-if", true)
                                  ]),
                                  vue.createCommentVNode(" 操作按钮 "),
                                  vue.createElementVNode("view", {
                                    class: "flex gap-2",
                                    onClick: _cache[0] || (_cache[0] = vue.withModifiers(() => {
                                    }, ["stop"]))
                                  }, [
                                    task.status === "pending" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                                      key: 0,
                                      size: "small",
                                      "custom-class": "!bg-primary !text-white !rounded-full !px-4",
                                      onClick: ($event) => handleAction(task, "accept")
                                    }, {
                                      default: vue.withCtx(() => [
                                        vue.createTextVNode(" 接受 ")
                                      ]),
                                      _: 2
                                      /* DYNAMIC */
                                    }, 1032, ["onClick"])) : vue.createCommentVNode("v-if", true),
                                    task.status === "accepted" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                                      key: 1,
                                      size: "small",
                                      "custom-class": "!bg-blue-500 !text-white !rounded-full !px-4",
                                      onClick: ($event) => handleAction(task, "start")
                                    }, {
                                      default: vue.withCtx(() => [
                                        vue.createTextVNode(" 开始 ")
                                      ]),
                                      _: 2
                                      /* DYNAMIC */
                                    }, 1032, ["onClick"])) : vue.createCommentVNode("v-if", true),
                                    task.status === "in_progress" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                                      key: 2,
                                      size: "small",
                                      "custom-class": "!bg-success !text-white !rounded-full !px-4",
                                      onClick: ($event) => handleAction(task, "complete")
                                    }, {
                                      default: vue.withCtx(() => [
                                        vue.createTextVNode(" 完成 ")
                                      ]),
                                      _: 2
                                      /* DYNAMIC */
                                    }, 1032, ["onClick"])) : vue.createCommentVNode("v-if", true),
                                    task.status === "completed" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                                      key: 3,
                                      size: "small",
                                      "custom-class": "!bg-primary !text-white !rounded-full !px-3",
                                      onClick: ($event) => handleAction(task, "confirm")
                                    }, {
                                      default: vue.withCtx(() => [
                                        vue.createTextVNode(" 确认 ")
                                      ]),
                                      _: 2
                                      /* DYNAMIC */
                                    }, 1032, ["onClick"])) : vue.createCommentVNode("v-if", true),
                                    task.status === "completed" ? (vue.openBlock(), vue.createBlock(_component_wd_button, {
                                      key: 4,
                                      size: "small",
                                      "custom-class": "!bg-danger !text-white !rounded-full !px-3",
                                      onClick: ($event) => handleAction(task, "reject")
                                    }, {
                                      default: vue.withCtx(() => [
                                        vue.createTextVNode(" 拒绝 ")
                                      ]),
                                      _: 2
                                      /* DYNAMIC */
                                    }, 1032, ["onClick"])) : vue.createCommentVNode("v-if", true)
                                  ])
                                ])
                              ])
                            ])
                          ], 8, ["onClick"]);
                        }),
                        128
                        /* KEYED_FRAGMENT */
                      )),
                      !vue.unref(loading) && vue.unref(taskList).length === 0 ? (vue.openBlock(), vue.createElementBlock("view", {
                        key: 0,
                        class: "flex flex-col items-center py-20"
                      }, [
                        vue.createElementVNode("view", { class: "mb-4 h-20 w-20 rounded-full bg-romantic-peach/50 center" }, [
                          vue.createElementVNode("text", { class: "i-carbon-task text-4xl text-text-muted" })
                        ]),
                        vue.createElementVNode("text", { class: "text-sm text-text-muted" }, "暂无任务，快去创建一个吧")
                      ])) : vue.createCommentVNode("v-if", true)
                    ]),
                    vue.createCommentVNode(" 创建按钮 "),
                    vue.createElementVNode("view", {
                      class: "btn-float",
                      onClick: goCreate
                    }, [
                      vue.createElementVNode("text", { class: "i-carbon-add text-2xl text-white" })
                    ])
                  ]))
                ])
              ]),
              _: 1
              /* STABLE */
            })
          ]),
          _: 1
          /* STABLE */
        });
      };
    }
  });
  __definePage("pages/index/index", PagesIndexIndex);
  __definePage("pages/about/about", PagesAboutAbout);
  __definePage("pages/couple/bind", PagesCoupleBind);
  __definePage("pages/gift/create", _sfc_main$d);
  __definePage("pages/gift/exchanges", _sfc_main$c);
  __definePage("pages/gift/gift", _sfc_main$a);
  __definePage("pages/me/me", _sfc_main$9);
  __definePage("pages/task/create", _sfc_main$6);
  __definePage("pages/task/detail", _sfc_main$5);
  __definePage("pages/task/task", _sfc_main$4);
  const TABBAR_STRATEGY_MAP = {
    NATIVE_TABBAR: 1,
    CUSTOM_TABBAR: 2
  };
  const selectedTabbarStrategy = TABBAR_STRATEGY_MAP.CUSTOM_TABBAR;
  const nativeTabbarList = [
    {
      iconPath: "static/tabbar/home.png",
      selectedIconPath: "static/tabbar/homeHL.png",
      pagePath: "pages/index/index",
      text: "首页"
    },
    {
      iconPath: "static/tabbar/personal.png",
      selectedIconPath: "static/tabbar/personalHL.png",
      pagePath: "pages/me/me",
      text: "个人"
    }
  ];
  const customTabbarList = [
    {
      text: "首页",
      pagePath: "pages/index/index",
      iconType: "unocss",
      icon: "i-carbon-home"
    },
    {
      text: "任务",
      pagePath: "pages/task/task",
      iconType: "unocss",
      icon: "i-carbon-task"
    },
    {
      text: "礼物",
      pagePath: "pages/gift/gift",
      iconType: "unocss",
      icon: "i-carbon-gift"
    },
    {
      text: "我的",
      pagePath: "pages/me/me",
      iconType: "unocss",
      icon: "i-carbon-user"
    }
  ];
  const tabbarCacheEnable = [TABBAR_STRATEGY_MAP.NATIVE_TABBAR, TABBAR_STRATEGY_MAP.CUSTOM_TABBAR].includes(selectedTabbarStrategy);
  const customTabbarEnable = [TABBAR_STRATEGY_MAP.CUSTOM_TABBAR].includes(selectedTabbarStrategy);
  customTabbarEnable ? customTabbarList.map((item) => ({ text: item.text, pagePath: item.pagePath })) : nativeTabbarList;
  const tabbarList$1 = customTabbarEnable ? customTabbarList : nativeTabbarList;
  const baseTabbarList = vue.reactive(tabbarList$1.map((item) => __spreadProps(__spreadValues({}, item), {
    pagePath: item.pagePath.startsWith("/") ? item.pagePath : `/${item.pagePath}`
    // 统一成 '/' 开头的路径
  })));
  const userRoles = vue.computed(() => {
    const userStore = useUserStore();
    const userInfo = userStore.userInfo.value;
    if (Array.isArray(userInfo == null ? void 0 : userInfo.roles) && userInfo.roles.length > 0) {
      return userInfo.roles;
    }
    if (userInfo == null ? void 0 : userInfo.role) {
      return [userInfo.role];
    }
    return [];
  });
  const tabbarList = vue.computed(() => {
    const roles = userRoles.value;
    if (roles.length === 0) {
      return baseTabbarList.filter((item) => !item.roles || item.roles.length === 0);
    }
    return baseTabbarList.filter((item) => !item.roles || item.roles.length === 0 || item.roles.some((role) => roles.includes(role)));
  });
  function isPageTabbar(path) {
    const _path = path.split("?")[0];
    return tabbarList.value.some((item) => item.pagePath === _path);
  }
  const tabbarStore = vue.reactive({
    curIdx: uni.getStorageSync("app-tabbar-index") || 0,
    prevIdx: uni.getStorageSync("app-tabbar-index") || 0,
    setCurIdx(idx) {
      this.curIdx = idx;
      uni.setStorageSync("app-tabbar-index", idx);
    },
    setTabbarItemBadge(idx, badge) {
      const list = tabbarList.value;
      if (list[idx]) {
        list[idx].badge = badge;
      }
    },
    setAutoCurIdx(path) {
      const list = tabbarList.value;
      if (list.length === 0) {
        this.setCurIdx(0);
        return;
      }
      if (path === "/") {
        this.setCurIdx(0);
        return;
      }
      const index = list.findIndex((item) => item.pagePath === path);
      if (index === -1) {
        const pagesPathList = getCurrentPages().map((item) => item.route.startsWith("/") ? item.route : `/${item.route}`);
        const flag = list.some((item) => pagesPathList.includes(item.pagePath));
        if (!flag) {
          this.setCurIdx(0);
          return;
        }
      } else {
        this.setCurIdx(index);
      }
    },
    restorePrevIdx() {
      if (this.prevIdx === this.curIdx)
        return;
      this.setCurIdx(this.prevIdx);
      this.prevIdx = uni.getStorageSync("app-tabbar-index") || 0;
    }
  });
  const _sfc_main$3 = /* @__PURE__ */ vue.defineComponent({
    __name: "index",
    setup(__props) {
      function handleClick(index) {
        if (index === tabbarStore.curIdx)
          return;
        const list = tabbarList.value;
        if (!list[index])
          return;
        const url = list[index].pagePath;
        tabbarStore.setCurIdx(index);
        if (tabbarCacheEnable) {
          uni.switchTab({ url });
        } else {
          uni.navigateTo({ url });
        }
      }
      onLoad(() => {
        uni.hideTabBar({
          fail(err) {
            formatAppLog("log", "at tabbar/index.vue:33", "hideTabBar fail: ", err);
          }
        });
      });
      return (_ctx, _cache) => {
        return vue.unref(customTabbarEnable) ? (vue.openBlock(), vue.createElementBlock("view", {
          key: 0,
          class: "h-80px pb-safe"
        }, [
          vue.createCommentVNode(" 浮动悬浮式 Tabbar "),
          vue.createElementVNode(
            "view",
            {
              class: "floating-tabbar",
              onTouchmove: _cache[0] || (_cache[0] = vue.withModifiers(() => {
              }, ["stop", "prevent"]))
            },
            [
              vue.createElementVNode("view", { class: "tabbar-inner" }, [
                (vue.openBlock(true), vue.createElementBlock(
                  vue.Fragment,
                  null,
                  vue.renderList(vue.unref(tabbarList), (item, index) => {
                    return vue.openBlock(), vue.createElementBlock("view", {
                      key: index,
                      class: vue.normalizeClass(["tab-item", { "tab-active": vue.unref(tabbarStore).curIdx === index }]),
                      onClick: ($event) => handleClick(index)
                    }, [
                      vue.createCommentVNode(" 光晕背景 "),
                      vue.unref(tabbarStore).curIdx === index ? (vue.openBlock(), vue.createElementBlock("view", {
                        key: 0,
                        class: "tab-glow"
                      })) : vue.createCommentVNode("v-if", true),
                      vue.createCommentVNode(" 图标 "),
                      vue.createElementVNode(
                        "view",
                        {
                          class: vue.normalizeClass(["tab-icon", [
                            item.icon,
                            vue.unref(tabbarStore).curIdx === index ? "text-primary" : "text-gray-400"
                          ]])
                        },
                        null,
                        2
                        /* CLASS */
                      ),
                      vue.createCommentVNode(" 文字 "),
                      vue.createElementVNode(
                        "text",
                        {
                          class: vue.normalizeClass(["tab-text", vue.unref(tabbarStore).curIdx === index ? "text-primary font-medium" : "text-gray-400"])
                        },
                        vue.toDisplayString(item.text),
                        3
                        /* TEXT, CLASS */
                      ),
                      vue.createCommentVNode(" 角标 "),
                      item.badge ? (vue.openBlock(), vue.createElementBlock("view", {
                        key: 1,
                        class: "tab-badge"
                      }, [
                        item.badge === "dot" ? (vue.openBlock(), vue.createElementBlock("view", {
                          key: 0,
                          class: "badge-dot"
                        })) : (vue.openBlock(), vue.createElementBlock(
                          "view",
                          {
                            key: 1,
                            class: "badge-num"
                          },
                          vue.toDisplayString(item.badge > 99 ? "99+" : item.badge),
                          1
                          /* TEXT */
                        ))
                      ])) : vue.createCommentVNode("v-if", true)
                    ], 10, ["onClick"]);
                  }),
                  128
                  /* KEYED_FRAGMENT */
                ))
              ])
            ],
            32
            /* NEED_HYDRATION */
          )
        ])) : vue.createCommentVNode("v-if", true);
      };
    }
  });
  const FgTabbar = /* @__PURE__ */ _export_sfc(_sfc_main$3, [["__scopeId", "data-v-f0a0c94b"]]);
  const _sfc_main$2 = /* @__PURE__ */ vue.defineComponent({
    __name: "App.ku",
    setup(__props, { expose: __expose }) {
      const isCurrentPageTabbar = vue.ref(true);
      onShow(() => {
        formatAppLog("log", "at App.ku.vue:9", "App.ku.vue onShow", currRoute());
        const { path } = currRoute();
        if (path === "/") {
          isCurrentPageTabbar.value = true;
        } else {
          isCurrentPageTabbar.value = isPageTabbar(path);
        }
      });
      const helloKuRoot = vue.ref("Hello AppKuVue");
      const exposeRef = vue.ref("this is form app.Ku.vue");
      __expose({
        exposeRef
      });
      return (_ctx, _cache) => {
        return vue.openBlock(), vue.createElementBlock("view", null, [
          vue.createCommentVNode(" 这个先隐藏了，知道这样用就行 "),
          vue.createElementVNode(
            "view",
            { class: "hidden text-center" },
            vue.toDisplayString(helloKuRoot.value) + "，这里可以配置全局的东西 ",
            1
            /* TEXT */
          ),
          vue.renderSlot(_ctx.$slots, "default"),
          isCurrentPageTabbar.value ? (vue.openBlock(), vue.createBlock(FgTabbar, { key: 0 })) : vue.createCommentVNode("v-if", true)
        ]);
      };
    }
  });
  const navigateToInterceptor = {
    // 注意，这里的url是 '/' 开头的，如 '/pages/index/index'，跟 'pages.json' 里面的 path 不同
    // 增加对相对路径的处理，BY 网友 @ideal
    invoke({ url, query }) {
      var _a2;
      if (url === void 0) {
        return;
      }
      let { path, query: _query } = parseUrlToObj(url);
      __spreadValues(__spreadValues({}, _query), query);
      if (!path.startsWith("/")) {
        const currentPath = ((_a2 = getLastPage()) == null ? void 0 : _a2.route) || "";
        const normalizedCurrentPath = currentPath.startsWith("/") ? currentPath : `/${currentPath}`;
        const baseDir = normalizedCurrentPath.substring(0, normalizedCurrentPath.lastIndexOf("/"));
        path = `${baseDir}/${path}`;
      }
      tabbarStore.setAutoCurIdx(path);
    }
  };
  const routeInterceptor = {
    install() {
      uni.addInterceptor("navigateTo", navigateToInterceptor);
      uni.addInterceptor("reLaunch", navigateToInterceptor);
      uni.addInterceptor("redirectTo", navigateToInterceptor);
      uni.addInterceptor("switchTab", navigateToInterceptor);
    }
  };
  const _sfc_main$1 = /* @__PURE__ */ vue.defineComponent({
    __name: "App",
    setup(__props) {
      onLaunch((options) => {
        formatAppLog("log", "at App.vue:6", "App.vue onLaunch", options);
      });
      onShow((options) => {
        formatAppLog("log", "at App.vue:9", "App.vue onShow", options);
        if (options == null ? void 0 : options.path) {
          navigateToInterceptor.invoke({ url: `/${options.path}`, query: options.query });
        } else {
          navigateToInterceptor.invoke({ url: "/" });
        }
      });
      onHide(() => {
        formatAppLog("log", "at App.vue:20", "App Hide");
      });
      return () => {
      };
    }
  });
  function isObject(v) {
    return typeof v === "object" && v !== null;
  }
  function normalizeOptions(options, factoryOptions) {
    options = isObject(options) ? options : /* @__PURE__ */ Object.create(null);
    return new Proxy(options, {
      get(target, key, receiver) {
        if (key === "key")
          return Reflect.get(target, key, receiver);
        return Reflect.get(target, key, receiver) || Reflect.get(factoryOptions, key, receiver);
      }
    });
  }
  function get(state, path) {
    return path.reduce((obj, p) => {
      return obj == null ? void 0 : obj[p];
    }, state);
  }
  function set(state, path, val) {
    return path.slice(0, -1).reduce((obj, p) => {
      if (/^(__proto__)$/.test(p))
        return {};
      else
        return obj[p] = obj[p] || {};
    }, state)[path[path.length - 1]] = val, state;
  }
  function pick(baseState, paths) {
    return paths.reduce((substate, path) => {
      const pathArray = path.split(".");
      return set(substate, pathArray, get(baseState, pathArray));
    }, {});
  }
  function parsePersistence(factoryOptions, store2) {
    return (o) => {
      var _a2;
      try {
        const {
          storage = localStorage,
          beforeRestore = void 0,
          afterRestore = void 0,
          serializer = {
            serialize: JSON.stringify,
            deserialize: JSON.parse
          },
          key = store2.$id,
          paths = null,
          debug = false
        } = o;
        return {
          storage,
          beforeRestore,
          afterRestore,
          serializer,
          key: ((_a2 = factoryOptions.key) != null ? _a2 : (k) => k)(typeof key == "string" ? key : key(store2.$id)),
          paths,
          debug
        };
      } catch (e) {
        if (o.debug)
          console.error("[pinia-plugin-persistedstate]", e);
        return null;
      }
    };
  }
  function hydrateStore(store2, { storage, serializer, key, debug }) {
    try {
      const fromStorage = storage == null ? void 0 : storage.getItem(key);
      if (fromStorage)
        store2.$patch(serializer == null ? void 0 : serializer.deserialize(fromStorage));
    } catch (e) {
      if (debug)
        console.error("[pinia-plugin-persistedstate]", e);
    }
  }
  function persistState(state, { storage, serializer, key, paths, debug }) {
    try {
      const toStore = Array.isArray(paths) ? pick(state, paths) : state;
      storage.setItem(key, serializer.serialize(toStore));
    } catch (e) {
      if (debug)
        console.error("[pinia-plugin-persistedstate]", e);
    }
  }
  function createPersistedState(factoryOptions = {}) {
    return (context) => {
      const { auto = false } = factoryOptions;
      const {
        options: { persist = auto },
        store: store2,
        pinia
      } = context;
      if (!persist)
        return;
      if (!(store2.$id in pinia.state.value)) {
        const original_store = pinia._s.get(store2.$id.replace("__hot:", ""));
        if (original_store)
          Promise.resolve().then(() => original_store.$persist());
        return;
      }
      const persistences = (Array.isArray(persist) ? persist.map((p) => normalizeOptions(p, factoryOptions)) : [normalizeOptions(persist, factoryOptions)]).map(parsePersistence(factoryOptions, store2)).filter(Boolean);
      store2.$persist = () => {
        persistences.forEach((persistence) => {
          persistState(store2.$state, persistence);
        });
      };
      store2.$hydrate = ({ runHooks = true } = {}) => {
        persistences.forEach((persistence) => {
          const { beforeRestore, afterRestore } = persistence;
          if (runHooks)
            beforeRestore == null ? void 0 : beforeRestore(context);
          hydrateStore(store2, persistence);
          if (runHooks)
            afterRestore == null ? void 0 : afterRestore(context);
        });
      };
      persistences.forEach((persistence) => {
        const { beforeRestore, afterRestore } = persistence;
        beforeRestore == null ? void 0 : beforeRestore(context);
        hydrateStore(store2, persistence);
        afterRestore == null ? void 0 : afterRestore(context);
        store2.$subscribe(
          (_mutation, state) => {
            persistState(state, persistence);
          },
          {
            detached: true
          }
        );
      });
    };
  }
  const store = createPinia();
  store.use(
    createPersistedState({
      storage: {
        getItem: uni.getStorageSync,
        setItem: uni.setStorageSync
      }
    })
  );
  setActivePinia(store);
  function stringifyQuery(obj) {
    if (!obj || typeof obj !== "object" || Array.isArray(obj))
      return "";
    return Object.entries(obj).filter(([_, value]) => value !== void 0 && value !== null).map(([key, value]) => {
      const encodedKey = encodeURIComponent(key);
      if (Array.isArray(value)) {
        return value.filter((item) => item !== void 0 && item !== null).map((item) => `${encodedKey}=${encodeURIComponent(item)}`).join("&");
      }
      return `${encodedKey}=${encodeURIComponent(value)}`;
    }).join("&");
  }
  const baseUrl = getEnvBaseUrl();
  const httpInterceptor = {
    // 拦截前触发
    invoke(options) {
      if (options.query) {
        const queryStr = stringifyQuery(options.query);
        if (options.url.includes("?")) {
          options.url += `&${queryStr}`;
        } else {
          options.url += `?${queryStr}`;
        }
      }
      if (!options.url.startsWith("http")) {
        options.url = baseUrl + options.url;
      }
      options.timeout = 6e4;
      options.header = __spreadValues({}, options.header);
      const tokenStore = useTokenStore();
      const token = tokenStore.updateNowTime().validToken;
      if (token) {
        options.header.Authorization = `Bearer ${token}`;
      }
      return options;
    }
  };
  const requestInterceptor = {
    install() {
      uni.addInterceptor("request", httpInterceptor);
      uni.addInterceptor("uploadFile", httpInterceptor);
    }
  };
  const _sfc_main = {};
  function _sfc_render(_ctx, _cache) {
    return vue.renderSlot(_ctx.$slots, "default");
  }
  const Layout_Default_Uni = /* @__PURE__ */ _export_sfc(_sfc_main, [["render", _sfc_render]]);
  function createApp() {
    const app = vue.createVueApp(_sfc_main$1);
    app.use(store);
    app.use(routeInterceptor);
    app.use(requestInterceptor);
    app.component("layout-default-uni", Layout_Default_Uni);
    app.component("global-ku-root", _sfc_main$2);
    return {
      app
    };
  }
  const { app: __app__, Vuex: __Vuex__, Pinia: __Pinia__ } = createApp();
  uni.Vuex = __Vuex__;
  uni.Pinia = __Pinia__;
  __app__.provide("__globalStyles", __uniConfig.styles);
  __app__._component.mpType = "app";
  __app__._component.render = () => {
  };
  __app__.mount("#app");
})(Vue);

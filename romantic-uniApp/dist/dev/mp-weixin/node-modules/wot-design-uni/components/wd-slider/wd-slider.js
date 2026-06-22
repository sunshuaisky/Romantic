"use strict";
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
const common_vendor = require("../../../../common/vendor.js");
const __default__ = {
  name: "wd-slider",
  options: {
    addGlobalClass: true,
    virtualHost: true,
    styleIsolation: "shared"
  }
};
const _sfc_main = /* @__PURE__ */ common_vendor.defineComponent(__spreadProps(__spreadValues({}, __default__), {
  props: common_vendor.sliderProps,
  emits: ["dragstart", "dragmove", "dragend", "update:modelValue"],
  setup(__props, { expose: __expose, emit: __emit }) {
    const props = __props;
    const emit = __emit;
    const sliderBarWrapperId = common_vendor.ref(`sliderBarWrapperId${common_vendor.uuid()}`);
    const touch = common_vendor.useTouch();
    const touchIndex = common_vendor.ref(0);
    const { proxy } = common_vendor.getCurrentInstance();
    const trackWidth = common_vendor.ref(0);
    const trackLeft = common_vendor.ref(0);
    const minProp = common_vendor.computed(() => props.min);
    const maxProp = common_vendor.computed(() => props.max);
    const stepProp = common_vendor.computed(() => {
      if (props.step <= 0) {
        console.warn("[wot ui] warning(wd-slider): step must be greater than 0");
        return 1;
      }
      return props.step;
    });
    const startValue = common_vendor.ref(0);
    const modelValue = common_vendor.ref(getInitValue());
    const isRange = common_vendor.computed(() => common_vendor.isArray(modelValue.value));
    const scope = common_vendor.computed(() => maxProp.value - minProp.value);
    const firstValue = common_vendor.computed(() => isRange.value ? modelValue.value[0] : modelValue.value);
    const secondValue = common_vendor.computed(() => isRange.value ? modelValue.value[1] : 0);
    const rootClass = common_vendor.computed(() => {
      return `wd-slider ${!props.hideLabel ? "wd-slider__has-label" : ""} ${props.disabled ? "wd-slider--disabled" : ""} ${props.customClass}`;
    });
    const sliderButtonStyle = common_vendor.computed(() => {
      return common_vendor.objToStyle({
        visibility: !props.disabled ? "visible" : "hidden"
      });
    });
    const wrapperStyle = common_vendor.computed(() => {
      const style = {};
      if (props.inactiveColor) {
        style.background = props.inactiveColor;
      }
      return common_vendor.objToStyle(style);
    });
    const barStyle = common_vendor.computed(() => {
      const style = {};
      if (scope.value === 0)
        return common_vendor.objToStyle(style);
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
      return common_vendor.objToStyle(style);
    });
    common_vendor.watch(
      () => props.modelValue,
      (newValue) => {
        if (!common_vendor.isEqual(newValue, modelValue.value)) {
          modelValue.value = getInitValue();
        }
      },
      { deep: true }
    );
    common_vendor.watch(modelValue, (newVal) => {
      emit("update:modelValue", newVal);
    });
    common_vendor.onMounted(() => {
      initSlider();
    });
    function isDisabled() {
      return props.disabled;
    }
    function clamp(value, min, max) {
      return Math.min(Math.max(value, min), max);
    }
    function initSlider() {
      common_vendor.getRect(`#${sliderBarWrapperId.value}`, false, proxy).then((data) => {
        trackWidth.value = Number(data.width);
        trackLeft.value = Number(data.left);
      });
    }
    function getInitValue() {
      if (common_vendor.isArray(props.modelValue)) {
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
      let newValue = common_vendor.deepClone(value);
      if (common_vendor.isArray(value)) {
        newValue = normalizeRangeValues(value).map((v) => snapValueToStep(v));
      } else {
        newValue = snapValueToStep(value);
      }
      if (!common_vendor.isEqual(newValue, modelValue.value)) {
        modelValue.value = newValue;
      }
    }
    function onSliderTouchStart(event, index) {
      if (isDisabled())
        return;
      touchIndex.value = index;
      touch.touchStart(event);
      startValue.value = common_vendor.deepClone(modelValue.value);
      emit("dragstart", { value: modelValue.value });
    }
    function onSliderTouchMove(event) {
      if (isDisabled())
        return;
      touch.touchMove(event);
      const diff = touch.deltaX.value / trackWidth.value * scope.value;
      let newValue = common_vendor.deepClone(startValue.value);
      if (common_vendor.isArray(newValue)) {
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
      return common_vendor.e({
        a: !_ctx.hideMinMax
      }, !_ctx.hideMinMax ? {
        b: common_vendor.t(minProp.value),
        c: common_vendor.n(`wd-slider__label-min ${_ctx.customMinClass}`)
      } : {}, {
        d: isRange.value
      }, isRange.value ? common_vendor.e({
        e: !_ctx.hideLabel
      }, !_ctx.hideLabel ? {
        f: common_vendor.t(firstValue.value)
      } : {}, {
        g: common_vendor.s(sliderButtonStyle.value),
        h: common_vendor.o((event) => onSliderTouchStart(event, 0)),
        i: common_vendor.o(onSliderTouchMove),
        j: common_vendor.o(onSliderTouchEnd),
        k: common_vendor.o(onSliderTouchEnd),
        l: !_ctx.hideLabel
      }, !_ctx.hideLabel ? {
        m: common_vendor.t(secondValue.value)
      } : {}, {
        n: common_vendor.s(sliderButtonStyle.value),
        o: common_vendor.o((event) => onSliderTouchStart(event, 1)),
        p: common_vendor.o(onSliderTouchMove),
        q: common_vendor.o(onSliderTouchEnd),
        r: common_vendor.o(onSliderTouchEnd)
      }) : common_vendor.e({
        s: !_ctx.hideLabel
      }, !_ctx.hideLabel ? {
        t: common_vendor.t(firstValue.value)
      } : {}, {
        v: common_vendor.s(sliderButtonStyle.value),
        w: common_vendor.o((event) => onSliderTouchStart(event, 0)),
        x: common_vendor.o(onSliderTouchMove),
        y: common_vendor.o(onSliderTouchEnd),
        z: common_vendor.o(onSliderTouchEnd)
      }), {
        A: common_vendor.s(barStyle.value),
        B: common_vendor.s(wrapperStyle.value),
        C: sliderBarWrapperId.value,
        D: !_ctx.hideMinMax
      }, !_ctx.hideMinMax ? {
        E: common_vendor.t(maxProp.value),
        F: common_vendor.n(`wd-slider__label-max ${_ctx.customMaxClass}`)
      } : {}, {
        G: common_vendor.n(rootClass.value),
        H: common_vendor.s(_ctx.customStyle),
        I: common_vendor.gei(_ctx, "")
      });
    };
  }
}));
const Component = /* @__PURE__ */ common_vendor._export_sfc(_sfc_main, [["__scopeId", "data-v-cbd7be3a"]]);
wx.createComponent(Component);

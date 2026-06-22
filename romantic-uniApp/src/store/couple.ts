import type { ICoupleInfo } from '@/api/types/romantic'
import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import {
  bindCouple as _bindCouple,
  generateInvite as _generateInvite,
  getCoupleInfo as _getCoupleInfo,
  unbindCouple as _unbindCouple,
  updateCoupleInfo as _updateCoupleInfo,
} from '@/api/couple'

export const useCoupleStore = defineStore(
  'couple',
  () => {
    const coupleInfo = ref<ICoupleInfo | null>(null)

    const isBound = computed(() => !!coupleInfo.value)

    const partnerId = computed(() => coupleInfo.value?.partnerId || '')

    const coupleId = computed(() => coupleInfo.value?.coupleId || '')

    /** 获取情侣信息 */
    const fetchCoupleInfo = async () => {
      const res = await _getCoupleInfo()
      coupleInfo.value = res
      return res
    }

    /** 生成邀请码 */
    const generateInvite = async () => {
      const res = await _generateInvite()
      return res
    }

    /** 绑定情侣 */
    const bind = async (inviteCode: string) => {
      const res = await _bindCouple(inviteCode)
      coupleInfo.value = res
      return res
    }

    /** 解除绑定 */
    const unbind = async () => {
      await _unbindCouple()
      coupleInfo.value = null
    }

    /** 更新纪念日 */
    const updateAnniversary = async (anniversary: string) => {
      const res = await _updateCoupleInfo({ anniversary })
      if (coupleInfo.value) {
        coupleInfo.value.anniversary = res.anniversary
      }
      return res
    }

    /** 清除情侣信息 */
    const clearCoupleInfo = () => {
      coupleInfo.value = null
    }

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
      clearCoupleInfo,
    }
  },
  {
    persist: true,
  },
)

import type { IPointsBalance } from '@/api/types/romantic'
import { defineStore } from 'pinia'
import { ref } from 'vue'
import {
  getPointsBalance as _getPointsBalance,
  getPointsRanking as _getPointsRanking,
} from '@/api/points'

export const usePointsStore = defineStore(
  'points',
  () => {
    const balance = ref<IPointsBalance>({
      balance: 0,
      totalEarned: 0,
      totalSpent: 0,
    })

    /** 获取积分余额 */
    const fetchBalance = async () => {
      const res = await _getPointsBalance()
      balance.value = res
      return res
    }

    /** 获取情侣积分排行 */
    const fetchRanking = async () => {
      return _getPointsRanking()
    }

    /** 清除积分信息 */
    const clearPoints = () => {
      balance.value = { balance: 0, totalEarned: 0, totalSpent: 0 }
    }

    return {
      balance,
      fetchBalance,
      fetchRanking,
      clearPoints,
    }
  },
  {
    persist: true,
  },
)

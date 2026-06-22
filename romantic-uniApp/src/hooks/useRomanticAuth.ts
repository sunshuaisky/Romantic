import type { IWxLoginResult } from '@/api/types/romantic'
import { ref } from 'vue'
import { wxLoginRomantic } from '@/api/auth'
import { useTokenStore } from '@/store/token'
import { useUserStore } from '@/store/user'

interface WxLoginOptions {
  nickname?: string
  avatar?: string
}

function getWxCode() {
  return new Promise<string>((resolve, reject) => {
    uni.login({
      success: (res) => {
        if (res.code)
          resolve(res.code)
        else reject(new Error('获取登录凭证失败'))
      },
      fail: reject,
    })
  })
}

function persistWxLogin(res: IWxLoginResult) {
  const tokenStore = useTokenStore()
  const userStore = useUserStore()

  tokenStore.setTokenInfo({ token: res.token, expiresIn: 7 * 24 * 60 * 60 })
  userStore.setUserInfo({
    userId: Number(res.user.id),
    username: res.user.nickname,
    nickname: res.user.nickname,
    avatar: res.user.avatar,
  })
}

export function useRomanticAuth() {
  const loginLoading = ref(false)

  const wxLogin = async (options: WxLoginOptions = {}) => {
    if (loginLoading.value)
      return null
    loginLoading.value = true
    try {
      const code = await getWxCode()
      const res = await wxLoginRomantic({ code, ...options })
      persistWxLogin(res)
      uni.showToast({ title: '登录成功', icon: 'success' })
      return res
    }
    catch (e: any) {
      console.error('登录失败', e)
      uni.showToast({ title: e?.message || '登录失败', icon: 'none' })
      return null
    }
    finally {
      loginLoading.value = false
    }
  }

  return {
    loginLoading,
    wxLogin,
  }
}

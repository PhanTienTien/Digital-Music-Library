import { createContext, useContext, useEffect, useState, type ReactNode } from 'react'
import { authApi } from '@/api/auth'
import type { AuthUser, LoginRequest, SignupRequest } from '@/types/auth'

interface AuthContextValue {
  user: AuthUser | null
  isLoading: boolean
  login: (data: LoginRequest) => Promise<void>
  signup: (data: SignupRequest) => Promise<void>
  logout: () => void
}

const AuthContext = createContext<AuthContextValue | null>(null)

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null)
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
    // Handle OAuth2 callback — token arrives as URL query param
    const params = new URLSearchParams(window.location.search)
    const oauthToken = params.get('token')
    const oauthUserId = params.get('userId')
    const oauthEmail = params.get('email')
    const oauthRole = params.get('role')

    if (oauthToken && oauthUserId && oauthEmail) {
      const authUser: AuthUser = {
        userId: Number(oauthUserId),
        email: oauthEmail,
        username: null,
        role: oauthRole as 'ADMIN' | 'MEMBER',
      }
      localStorage.setItem('ml_token', oauthToken)
      localStorage.setItem('ml_user', JSON.stringify(authUser))
      setUser(authUser)
      // Clean the token from URL
      window.history.replaceState({}, '', window.location.pathname)
      setIsLoading(false)
      return
    }

    const stored = localStorage.getItem('ml_user')
    if (stored) {
      try {
        setUser(JSON.parse(stored))
      } catch {
        localStorage.removeItem('ml_user')
        localStorage.removeItem('ml_token')
      }
    }
    setIsLoading(false)
  }, [])

  const login = async (data: LoginRequest) => {
    const res = await authApi.login(data)
    const authUser: AuthUser = {
      userId: res.userId,
      email: res.email,
      username: res.username,
      role: res.role as 'ADMIN' | 'MEMBER',
    }
    localStorage.setItem('ml_token', res.token)
    localStorage.setItem('ml_user', JSON.stringify(authUser))
    setUser(authUser)
  }

  const signup = async (data: SignupRequest) => {
    await authApi.signup(data)
    // Registration succeeds — user must login separately
  }

  const logout = () => {
    localStorage.removeItem('ml_token')
    localStorage.removeItem('ml_user')
    setUser(null)
  }

  return (
    <AuthContext.Provider value={{ user, isLoading, login, signup, logout }}>
      {children}
    </AuthContext.Provider>
  )
}

export function useAuthContext() {
  const ctx = useContext(AuthContext)
  if (!ctx) throw new Error('useAuthContext must be used inside AuthProvider')
  return ctx
}

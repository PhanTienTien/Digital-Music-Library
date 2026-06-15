import { createContext, useContext, useEffect, useState, type ReactNode } from 'react'
import { authApi } from '@/api/auth'
import type { AuthUser, LoginRequest } from '@/types/auth'

interface AuthContextValue {
  user: AuthUser | null
  isLoading: boolean
  login: (data: LoginRequest) => Promise<void>
  logout: () => void
}

const AuthContext = createContext<AuthContextValue | null>(null)

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(null)
  const [isLoading, setIsLoading] = useState(true)

  useEffect(() => {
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
    const authUser: AuthUser = { userId: res.userId, username: res.username, role: res.role as 'ADMIN' | 'MEMBER' }
    localStorage.setItem('ml_token', res.token)
    localStorage.setItem('ml_user', JSON.stringify(authUser))
    setUser(authUser)
  }

  const logout = () => {
    localStorage.removeItem('ml_token')
    localStorage.removeItem('ml_user')
    setUser(null)
  }

  return <AuthContext.Provider value={{ user, isLoading, login, logout }}>{children}</AuthContext.Provider>
}

export function useAuthContext() {
  const ctx = useContext(AuthContext)
  if (!ctx) throw new Error('useAuthContext must be used inside AuthProvider')
  return ctx
}

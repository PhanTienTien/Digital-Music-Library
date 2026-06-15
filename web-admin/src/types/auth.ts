export interface AuthUser {
  userId: number
  email: string | null      // web admin / Google users
  username: string | null   // mobile members
  role: 'ADMIN' | 'MEMBER'
}

export interface AuthResponse {
  token: string
  userId: number
  email: string | null
  username: string | null
  role: string
}

export interface LoginRequest {
  username: string  // holds email OR username value — backend accepts both
  password: string
}

export interface SignupRequest {
  email: string
  password: string
  fullName?: string
}

export interface AuthUser {
  userId: number
  email: string
  role: 'ADMIN' | 'MEMBER'
}

export interface AuthResponse {
  token: string
  userId: number
  email: string
  role: string
}

export interface LoginRequest {
  email: string
  password: string
}

export interface RegisterRequest {
  email: string
  password: string
  fullName?: string
}

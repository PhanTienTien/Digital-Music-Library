export interface AuthUser {
  userId: number
  username: string
  role: 'ADMIN' | 'MEMBER'
}

export interface AuthResponse {
  token: string
  userId: number
  username: string
  role: string
}

export interface LoginRequest {
  username: string
  password: string
}

export interface RegisterRequest {
  username: string
  password: string
  fullName?: string
}

import client from './client'
import type { AuthResponse, LoginRequest, SignupRequest } from '@/types/auth'
import type { UserItem } from '@/types/user'

export const authApi = {
  login: (data: LoginRequest) =>
    client.post<AuthResponse>('/auth/login', data).then((r) => r.data),

  // Public self-registration for web admin (email-based, creates ADMIN role)
  signup: (data: SignupRequest) =>
    client.post<UserItem>('/auth/signup', data).then((r) => r.data),
}

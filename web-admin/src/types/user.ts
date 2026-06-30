export interface UserItem {
  id: number
  email: string
  username: string | null
  fullName: string | null
  role: 'ADMIN' | 'MEMBER'
  createdAt: string
}

export interface CreateUserRequest {
  email: string
  password: string
  role: 'ADMIN' | 'MEMBER'
  username?: string
  fullName?: string
}

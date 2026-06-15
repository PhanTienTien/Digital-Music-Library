export interface UserItem {
  id: number
  email: string
  fullName: string | null
  role: 'ADMIN' | 'MEMBER'
  createdAt: string
}

export interface CreateUserRequest {
  email: string
  password: string
  fullName?: string
  role: 'ADMIN' | 'MEMBER'
}

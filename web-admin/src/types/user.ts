export interface UserItem {
  id: number
  username: string
  fullName: string | null
  role: 'ADMIN' | 'MEMBER'
  createdAt: string
}

export interface CreateUserRequest {
  username: string
  password: string
  fullName?: string
  role: 'ADMIN' | 'MEMBER'
}

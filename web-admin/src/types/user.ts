export interface UserItem {
  id: number
  email: string | null      // web admin users
  username: string | null   // mobile members
  fullName: string | null
  role: 'ADMIN' | 'MEMBER'
  createdAt: string
}

export interface CreateUserRequest {
  username: string  // admin creates mobile member with username
  password: string
  fullName?: string
  role: 'ADMIN' | 'MEMBER'
}

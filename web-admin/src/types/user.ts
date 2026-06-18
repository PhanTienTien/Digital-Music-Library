export interface UserItem {
  id: number
  email: string             // always set — required for all accounts
  username: string | null   // optional login alias
  fullName: string | null
  role: 'ADMIN' | 'MEMBER'
  createdAt: string
}

export interface CreateUserRequest {
  email: string             // required for all accounts
  username?: string         // optional login alias
  password: string
  fullName?: string
  role: 'ADMIN' | 'MEMBER'
}

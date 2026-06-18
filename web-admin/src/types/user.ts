export interface UserItem {
  id: number
  email: string
  username: string | null
  fullName: string | null
  role: 'ADMIN' | 'MEMBER'
  createdAt: string
}

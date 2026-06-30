import client from './client'
import type { UserItem, CreateUserRequest } from '@/types/user'

export const usersApi = {
  list: () =>
    client.get<UserItem[]>('/users').then((r) => r.data),

  // MEMBER → /auth/register  |  ADMIN → /auth/signup
  create: ({ role, ...body }: CreateUserRequest) => {
    const endpoint = role === 'ADMIN' ? '/auth/signup' : '/auth/register'
    return client.post<UserItem>(endpoint, body).then((r) => r.data)
  },

  delete: (id: number) =>
    client.delete(`/users/${id}`),
}

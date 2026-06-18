import client from './client'
import type { UserItem } from '@/types/user'

export const usersApi = {
  list: () =>
    client.get<UserItem[]>('/users').then((r) => r.data),

  delete: (id: number) =>
    client.delete(`/users/${id}`),
}

import client from './client'
import type { Song, SongRequest, SongSearchParams, PageResponse } from '@/types/song'

export const songsApi = {
  search: (params: SongSearchParams) =>
    client.get<PageResponse<Song>>('/songs', { params }).then((r) => r.data),

  getById: (id: number) =>
    client.get<Song>(`/songs/${id}`).then((r) => r.data),

  create: (data: SongRequest) =>
    client.post<Song>('/songs', data).then((r) => r.data),

  update: (id: number, data: SongRequest) =>
    client.put<Song>(`/songs/${id}`, data).then((r) => r.data),

  delete: (id: number) =>
    client.delete(`/songs/${id}`),
}

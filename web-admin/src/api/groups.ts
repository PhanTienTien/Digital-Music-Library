import client from './client'
import type { Group, GroupMember } from '@/types/group'
import type { Song } from '@/types/song'

export const groupsApi = {
  list: () =>
    client.get<Group[]>('/groups').then((r) => r.data),

  get: (id: number) =>
    client.get<Group>(`/groups/${id}`).then((r) => r.data),

  create: (name: string) =>
    client.post<Group>('/groups', { name }).then((r) => r.data),

  update: (id: number, name: string) =>
    client.put<Group>(`/groups/${id}`, { name }).then((r) => r.data),

  delete: (id: number) =>
    client.delete(`/groups/${id}`),

  regenerateCode: (id: number) =>
    client.post<Group>(`/groups/${id}/invite/regenerate`).then((r) => r.data),

  // Members
  listMembers: (groupId: number) =>
    client.get<GroupMember[]>(`/groups/${groupId}/members`).then((r) => r.data),

  removeMember: (groupId: number, userId: number) =>
    client.delete(`/groups/${groupId}/members/${userId}`),

  promoteMember: (groupId: number, userId: number) =>
    client.post(`/groups/${groupId}/members/${userId}/promote`),

  // Group song library
  listSongs: (groupId: number) =>
    client.get<Song[]>(`/groups/${groupId}/songs`).then((r) => r.data),

  addSong: (groupId: number, songId: number) =>
    client.post(`/groups/${groupId}/songs/${songId}`),

  removeSong: (groupId: number, songId: number) =>
    client.delete(`/groups/${groupId}/songs/${songId}`),
}

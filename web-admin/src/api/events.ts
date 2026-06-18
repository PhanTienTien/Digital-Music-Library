import client from './client'
import type { MusicEvent, CreateEventRequest, AddEventSongRequest } from '@/types/event'

export const eventsApi = {
  list: (groupId: number) =>
    client.get<MusicEvent[]>(`/groups/${groupId}/events`).then((r) => r.data),

  get: (groupId: number, eventId: number) =>
    client.get<MusicEvent>(`/groups/${groupId}/events/${eventId}`).then((r) => r.data),

  create: (groupId: number, data: CreateEventRequest) =>
    client.post<MusicEvent>(`/groups/${groupId}/events`, data).then((r) => r.data),

  delete: (groupId: number, eventId: number) =>
    client.delete(`/groups/${groupId}/events/${eventId}`),

  addSong: (groupId: number, eventId: number, data: AddEventSongRequest) =>
    client.post(`/groups/${groupId}/events/${eventId}/songs`, data),

  removeSong: (groupId: number, eventId: number, eventSongId: number) =>
    client.delete(`/groups/${groupId}/events/${eventId}/songs/${eventSongId}`),
}

export interface MusicEvent {
  id: number
  groupId: number
  name: string
  eventDate: string | null
  createdAt: string
  songs: EventSong[]
}

export interface EventSong {
  id: number
  songId: number
  songTitle: string
  songComposer: string | null
  section: string
  position: number
}

export interface CreateEventRequest {
  name: string
  eventDate?: string
}

export interface AddEventSongRequest {
  songId: number
  section: string
}

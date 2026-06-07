export interface Attachment {
  id: number
  type: 'PDF_SCORE' | 'PDF_PART' | 'AUDIO_MP3'
  label: string | null
  url: string
  fileSize: number | null
  createdAt: string
}

export interface Song {
  id: number
  title: string
  composer: string | null
  keySig: string | null
  category: string | null
  notes: string | null
  attachments: Attachment[]
  createdAt: string
  updatedAt: string
}

export interface SongRequest {
  title: string
  composer?: string
  keySig?: string
  category?: string
  notes?: string
}

export interface PageResponse<T> {
  content: T[]
  totalElements: number
  totalPages: number
  number: number
  size: number
}

export interface SongSearchParams {
  q?: string
  key?: string
  category?: string
  page?: number
  size?: number
}

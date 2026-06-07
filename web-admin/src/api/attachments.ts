import client from './client'
import type { Attachment } from '@/types/song'

export const attachmentsApi = {
  upload: (
    songId: number,
    file: File,
    type: string,
    label: string,
    onProgress?: (pct: number) => void
  ) => {
    const form = new FormData()
    form.append('file', file)
    form.append('type', type)
    form.append('label', label)
    return client
      .post<Attachment>(`/songs/${songId}/attachments`, form, {
        headers: { 'Content-Type': 'multipart/form-data' },
        onUploadProgress: (e) => {
          if (onProgress && e.total) onProgress(Math.round((e.loaded * 100) / e.total))
        },
      })
      .then((r) => r.data)
  },

  delete: (id: number) => client.delete(`/attachments/${id}`),
}

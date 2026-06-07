import { useCallback, useEffect, useState } from 'react'
import { songsApi } from '@/api/songs'
import type { Song, PageResponse, SongSearchParams } from '@/types/song'

export function useSongs(params: SongSearchParams) {
  const [data, setData] = useState<PageResponse<Song> | null>(null)
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const fetch = useCallback(async () => {
    setIsLoading(true)
    setError(null)
    try {
      const result = await songsApi.search(params)
      setData(result)
    } catch {
      setError('Không thể tải danh sách bài nhạc')
    } finally {
      setIsLoading(false)
    }
  }, [JSON.stringify(params)])  // eslint-disable-line

  useEffect(() => { fetch() }, [fetch])

  return { data, isLoading, error, refetch: fetch }
}

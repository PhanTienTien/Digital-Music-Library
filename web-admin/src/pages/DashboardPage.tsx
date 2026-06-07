import { useEffect, useState } from 'react'
import { Music, FileText, Music2 } from 'lucide-react'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { songsApi } from '@/api/songs'

export function DashboardPage() {
  const [total, setTotal] = useState<number | null>(null)

  useEffect(() => {
    songsApi.search({ size: 1 }).then((r) => setTotal(r.totalElements)).catch(() => {})
  }, [])

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold">Dashboard</h2>
        <p className="text-muted-foreground">Tổng quan thư viện bản nhạc</p>
      </div>

      <div className="grid gap-4 sm:grid-cols-3">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between pb-2">
            <CardTitle className="text-sm font-medium">Tổng bài nhạc</CardTitle>
            <Music className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <p className="text-3xl font-bold">{total ?? '—'}</p>
            <p className="text-xs text-muted-foreground">bài trong thư viện</p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between pb-2">
            <CardTitle className="text-sm font-medium">File PDF</CardTitle>
            <FileText className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <p className="text-3xl font-bold">—</p>
            <p className="text-xs text-muted-foreground">bản nhạc PDF</p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between pb-2">
            <CardTitle className="text-sm font-medium">File Audio</CardTitle>
            <Music2 className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <p className="text-3xl font-bold">—</p>
            <p className="text-xs text-muted-foreground">bản audio MP3</p>
          </CardContent>
        </Card>
      </div>

      <Card>
        <CardHeader>
          <CardTitle className="text-base">Bắt đầu nhanh</CardTitle>
        </CardHeader>
        <CardContent className="text-sm text-muted-foreground space-y-1">
          <p>1. Vào <strong>Bài nhạc</strong> để thêm bài mới</p>
          <p>2. Upload PDF tổng phổ và PDF theo từng nhạc cụ</p>
          <p>3. Upload audio MP3 mẫu để nhạc công nghe tham khảo</p>
        </CardContent>
      </Card>
    </div>
  )
}

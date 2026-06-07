import { useEffect, useState } from 'react'
import { useParams, useNavigate } from 'react-router-dom'
import { ArrowLeft, Pencil, Trash2 } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Separator } from '@/components/ui/separator'
import { SongForm } from '@/components/songs/SongForm'
import { AttachmentList } from '@/components/songs/AttachmentList'
import { ConfirmDialog } from '@/components/common/ConfirmDialog'
import { songsApi } from '@/api/songs'
import type { Song } from '@/types/song'

export function SongDetailPage() {
  const { id } = useParams<{ id: string }>()
  const navigate = useNavigate()

  const [song, setSong] = useState<Song | null>(null)
  const [isLoading, setIsLoading] = useState(true)
  const [editOpen, setEditOpen] = useState(false)
  const [deleteOpen, setDeleteOpen] = useState(false)
  const [isDeleting, setIsDeleting] = useState(false)

  const load = async () => {
    if (!id) return
    setIsLoading(true)
    try {
      const s = await songsApi.getById(Number(id))
      setSong(s)
    } catch {
      navigate('/songs')
    } finally {
      setIsLoading(false)
    }
  }

  useEffect(() => { load() }, [id])

  const handleDelete = async () => {
    if (!song) return
    setIsDeleting(true)
    try {
      await songsApi.delete(song.id)
      navigate('/songs')
    } finally {
      setIsDeleting(false)
    }
  }

  if (isLoading) return <div className="py-12 text-center text-muted-foreground">Đang tải...</div>
  if (!song) return null

  return (
    <div className="space-y-6 max-w-3xl">
      <div className="flex items-center gap-4">
        <Button variant="ghost" size="icon" onClick={() => navigate('/songs')}>
          <ArrowLeft className="h-4 w-4" />
        </Button>
        <div className="flex-1">
          <h2 className="text-2xl font-bold">{song.title}</h2>
          {song.composer && <p className="text-muted-foreground">{song.composer}</p>}
        </div>
        <Button variant="outline" onClick={() => setEditOpen(true)}>
          <Pencil className="mr-2 h-4 w-4" /> Chỉnh sửa
        </Button>
        <Button variant="destructive" onClick={() => setDeleteOpen(true)}>
          <Trash2 className="mr-2 h-4 w-4" /> Xóa
        </Button>
      </div>

      <Card>
        <CardHeader><CardTitle className="text-base">Thông tin bài nhạc</CardTitle></CardHeader>
        <CardContent className="grid grid-cols-2 gap-4 text-sm">
          <div>
            <p className="text-muted-foreground">Tông nhạc</p>
            <p>{song.keySig ? <Badge variant="outline">{song.keySig}</Badge> : '—'}</p>
          </div>
          <div>
            <p className="text-muted-foreground">Thể loại</p>
            <p>{song.category ?? '—'}</p>
          </div>
          {song.notes && (
            <div className="col-span-2">
              <p className="text-muted-foreground">Ghi chú</p>
              <p className="whitespace-pre-wrap">{song.notes}</p>
            </div>
          )}
        </CardContent>
      </Card>

      <Separator />

      <div>
        <h3 className="mb-4 text-base font-semibold">File đính kèm ({song.attachments.length})</h3>
        <AttachmentList songId={song.id} attachments={song.attachments} onChanged={load} />
      </div>

      <SongForm open={editOpen} song={song} onSuccess={load} onClose={() => setEditOpen(false)} />

      <ConfirmDialog
        open={deleteOpen}
        title="Xóa bài nhạc?"
        description={`Bài "${song.title}" và tất cả ${song.attachments.length} file đính kèm sẽ bị xóa vĩnh viễn.`}
        confirmLabel="Xóa bài nhạc"
        onConfirm={handleDelete}
        onCancel={() => setDeleteOpen(false)}
        isLoading={isDeleting}
      />
    </div>
  )
}

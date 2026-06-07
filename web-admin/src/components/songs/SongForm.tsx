import { useEffect, useState } from 'react'
import { Dialog, DialogContent, DialogHeader, DialogTitle } from '@/components/ui/dialog'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Textarea } from '@/components/ui/textarea'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { songsApi } from '@/api/songs'
import type { Song, SongRequest } from '@/types/song'

const KEY_OPTIONS = ['C', 'D', 'E', 'F', 'G', 'A', 'B', 'Bb', 'Eb', 'Ab', 'Db', 'Gb', 'F#', 'C#']
const CATEGORY_OPTIONS = ['Nhập lễ', 'Đáp ca', 'Dâng lễ', 'Hiệp lễ', 'Kết lễ', 'Thánh ca', 'Khác']

interface SongFormProps {
  open: boolean
  song?: Song | null
  onSuccess: () => void
  onClose: () => void
}

export function SongForm({ open, song, onSuccess, onClose }: SongFormProps) {
  const isEdit = !!song
  const [form, setForm] = useState<SongRequest>({ title: '', composer: '', keySig: '', category: '', notes: '' })
  const [isLoading, setIsLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    if (song) {
      setForm({ title: song.title, composer: song.composer ?? '', keySig: song.keySig ?? '', category: song.category ?? '', notes: song.notes ?? '' })
    } else {
      setForm({ title: '', composer: '', keySig: '', category: '', notes: '' })
    }
    setError(null)
  }, [song, open])

  const set = (field: keyof SongRequest) => (e: React.ChangeEvent<HTMLInputElement | HTMLTextAreaElement>) =>
    setForm((f) => ({ ...f, [field]: e.target.value }))

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!form.title.trim()) { setError('Tên bài nhạc không được để trống'); return }
    setIsLoading(true)
    setError(null)
    try {
      if (isEdit && song) await songsApi.update(song.id, form)
      else await songsApi.create(form)
      onSuccess()
      onClose()
    } catch {
      setError('Có lỗi xảy ra. Vui lòng thử lại.')
    } finally {
      setIsLoading(false)
    }
  }

  return (
    <Dialog open={open} onOpenChange={(v) => !v && onClose()}>
      <DialogContent className="max-w-lg">
        <DialogHeader>
          <DialogTitle>{isEdit ? 'Chỉnh sửa bài nhạc' : 'Thêm bài nhạc'}</DialogTitle>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="space-y-1.5">
            <Label htmlFor="title">Tên bài *</Label>
            <Input id="title" value={form.title} onChange={set('title')} placeholder="VD: Hồng Ân Chúa" />
          </div>

          <div className="space-y-1.5">
            <Label htmlFor="composer">Tác giả</Label>
            <Input id="composer" value={form.composer} onChange={set('composer')} placeholder="VD: Nguyễn Văn A" />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div className="space-y-1.5">
              <Label>Tông nhạc</Label>
              <Select value={form.keySig ?? ''} onValueChange={(v) => setForm((f) => ({ ...f, keySig: v }))}>
                <SelectTrigger><SelectValue placeholder="Chọn tông" /></SelectTrigger>
                <SelectContent>
                  {KEY_OPTIONS.map((k) => <SelectItem key={k} value={k}>{k}</SelectItem>)}
                </SelectContent>
              </Select>
            </div>

            <div className="space-y-1.5">
              <Label>Thể loại</Label>
              <Select value={form.category ?? ''} onValueChange={(v) => setForm((f) => ({ ...f, category: v }))}>
                <SelectTrigger><SelectValue placeholder="Chọn loại" /></SelectTrigger>
                <SelectContent>
                  {CATEGORY_OPTIONS.map((c) => <SelectItem key={c} value={c}>{c}</SelectItem>)}
                </SelectContent>
              </Select>
            </div>
          </div>

          <div className="space-y-1.5">
            <Label htmlFor="notes">Ghi chú</Label>
            <Textarea id="notes" value={form.notes} onChange={set('notes')} rows={3} placeholder="Ghi chú thêm..." />
          </div>

          {error && <p className="text-sm text-destructive">{error}</p>}

          <div className="flex justify-end gap-2 pt-2">
            <Button type="button" variant="outline" onClick={onClose} disabled={isLoading}>Hủy</Button>
            <Button type="submit" disabled={isLoading}>
              {isLoading ? 'Đang lưu...' : isEdit ? 'Cập nhật' : 'Thêm bài'}
            </Button>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  )
}

import { useState } from 'react'
import { Plus, Search, X } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { SongTable } from '@/components/songs/SongTable'
import { SongForm } from '@/components/songs/SongForm'
import { ConfirmDialog } from '@/components/common/ConfirmDialog'
import { useSongs } from '@/hooks/useSongs'
import { useDebounce } from '@/hooks/useDebounce'
import { songsApi } from '@/api/songs'
import type { Song } from '@/types/song'

const CATEGORY_OPTIONS = ['Nhập lễ', 'Đáp ca', 'Dâng lễ', 'Hiệp lễ', 'Kết lễ', 'Thánh ca', 'Khác']
const KEY_OPTIONS = ['C', 'D', 'E', 'F', 'G', 'A', 'B', 'Bb', 'Eb', 'Ab', 'Db', 'Gb']

export function SongsPage() {
  const [q, setQ] = useState('')
  const [keyFilter, setKeyFilter] = useState('')
  const [categoryFilter, setCategoryFilter] = useState('')
  const [page, setPage] = useState(0)

  const [formOpen, setFormOpen] = useState(false)
  const [editSong, setEditSong] = useState<Song | null>(null)
  const [deleteSong, setDeleteSong] = useState<Song | null>(null)
  const [isDeleting, setIsDeleting] = useState(false)

  const debouncedQ = useDebounce(q, 300)

  const { data, isLoading, error, refetch } = useSongs({
    q: debouncedQ || undefined,
    key: keyFilter || undefined,
    category: categoryFilter || undefined,
    page,
    size: 20,
  })

  const handleEdit = (song: Song) => { setEditSong(song); setFormOpen(true) }
  const handleAdd = () => { setEditSong(null); setFormOpen(true) }
  const handleFormClose = () => { setFormOpen(false); setEditSong(null) }

  const handleDelete = async () => {
    if (!deleteSong) return
    setIsDeleting(true)
    try {
      await songsApi.delete(deleteSong.id)
      refetch()
      setDeleteSong(null)
    } finally {
      setIsDeleting(false)
    }
  }

  const clearFilters = () => { setQ(''); setKeyFilter(''); setCategoryFilter(''); setPage(0) }
  const hasFilters = q || keyFilter || categoryFilter

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between">
        <div>
          <h2 className="text-2xl font-bold">Bài nhạc</h2>
          {data && <p className="text-sm text-muted-foreground">{data.totalElements} bài</p>}
        </div>
        <Button onClick={handleAdd}>
          <Plus className="mr-2 h-4 w-4" /> Thêm bài
        </Button>
      </div>

      {/* Search & filter bar */}
      <div className="flex flex-wrap gap-2">
        <div className="relative flex-1 min-w-48">
          <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
          <Input
            className="pl-9"
            placeholder="Tìm tên bài, tác giả..."
            value={q}
            onChange={(e) => { setQ(e.target.value); setPage(0) }}
          />
        </div>

        <Select value={keyFilter || '__all__'} onValueChange={(v) => { setKeyFilter(v === '__all__' ? '' : v); setPage(0) }}>
          <SelectTrigger className="w-32"><SelectValue placeholder="Tông" /></SelectTrigger>
          <SelectContent>
            <SelectItem value="__all__">Tất cả tông</SelectItem>
            {KEY_OPTIONS.map((k) => <SelectItem key={k} value={k}>{k}</SelectItem>)}
          </SelectContent>
        </Select>

        <Select value={categoryFilter || '__all__'} onValueChange={(v) => { setCategoryFilter(v === '__all__' ? '' : v); setPage(0) }}>
          <SelectTrigger className="w-36"><SelectValue placeholder="Thể loại" /></SelectTrigger>
          <SelectContent>
            <SelectItem value="__all__">Tất cả loại</SelectItem>
            {CATEGORY_OPTIONS.map((c) => <SelectItem key={c} value={c}>{c}</SelectItem>)}
          </SelectContent>
        </Select>

        {hasFilters && (
          <Button variant="ghost" size="icon" onClick={clearFilters} title="Xóa filter">
            <X className="h-4 w-4" />
          </Button>
        )}
      </div>

      {/* Table */}
      {isLoading && <p className="py-8 text-center text-muted-foreground">Đang tải...</p>}
      {error && <p className="py-8 text-center text-destructive">{error}</p>}
      {data && !isLoading && (
        <>
          <SongTable songs={data.content} onEdit={handleEdit} onDelete={setDeleteSong} />

          {data.totalPages > 1 && (
            <div className="flex items-center justify-center gap-2 pt-2">
              <Button variant="outline" size="sm" disabled={page === 0} onClick={() => setPage((p) => p - 1)}>
                Trước
              </Button>
              <span className="text-sm text-muted-foreground">
                Trang {page + 1} / {data.totalPages}
              </span>
              <Button variant="outline" size="sm" disabled={page >= data.totalPages - 1} onClick={() => setPage((p) => p + 1)}>
                Sau
              </Button>
            </div>
          )}
        </>
      )}

      <SongForm open={formOpen} song={editSong} onSuccess={refetch} onClose={handleFormClose} />

      <ConfirmDialog
        open={!!deleteSong}
        title="Xóa bài nhạc?"
        description={`Bài "${deleteSong?.title}" và tất cả file đính kèm sẽ bị xóa vĩnh viễn.`}
        confirmLabel="Xóa bài nhạc"
        onConfirm={handleDelete}
        onCancel={() => setDeleteSong(null)}
        isLoading={isDeleting}
      />
    </div>
  )
}

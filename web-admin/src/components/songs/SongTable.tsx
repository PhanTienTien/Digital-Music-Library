import { useNavigate } from 'react-router-dom'
import { Pencil, Trash2, FileText, Music } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import type { Song } from '@/types/song'

interface SongTableProps {
  songs: Song[]
  onEdit: (song: Song) => void
  onDelete: (song: Song) => void
}

export function SongTable({ songs, onEdit, onDelete }: SongTableProps) {
  const navigate = useNavigate()

  if (songs.length === 0) {
    return (
      <div className="py-12 text-center text-muted-foreground">
        <p>Không tìm thấy bài nhạc nào.</p>
      </div>
    )
  }

  return (
    <div className="rounded-lg border">
      <table className="w-full text-sm">
        <thead>
          <tr className="border-b bg-muted/50">
            <th className="px-4 py-3 text-left font-medium">Tên bài</th>
            <th className="px-4 py-3 text-left font-medium">Tác giả</th>
            <th className="px-4 py-3 text-left font-medium">Tông</th>
            <th className="px-4 py-3 text-left font-medium">Thể loại</th>
            <th className="px-4 py-3 text-left font-medium">Files</th>
            <th className="px-4 py-3 text-right font-medium">Thao tác</th>
          </tr>
        </thead>
        <tbody className="divide-y">
          {songs.map((song) => {
            const pdfs = song.attachments.filter((a) => a.type !== 'AUDIO_MP3').length
            const audios = song.attachments.filter((a) => a.type === 'AUDIO_MP3').length

            return (
              <tr key={song.id} className="hover:bg-muted/30 cursor-pointer" onClick={() => navigate(`/songs/${song.id}`)}>
                <td className="px-4 py-3 font-medium">{song.title}</td>
                <td className="px-4 py-3 text-muted-foreground">{song.composer ?? '—'}</td>
                <td className="px-4 py-3">
                  {song.keySig ? <Badge variant="outline">{song.keySig}</Badge> : <span className="text-muted-foreground">—</span>}
                </td>
                <td className="px-4 py-3 text-muted-foreground">{song.category ?? '—'}</td>
                <td className="px-4 py-3">
                  <div className="flex items-center gap-2 text-xs text-muted-foreground">
                    {pdfs > 0 && <span className="flex items-center gap-1"><FileText className="h-3 w-3" />{pdfs}</span>}
                    {audios > 0 && <span className="flex items-center gap-1"><Music className="h-3 w-3" />{audios}</span>}
                    {pdfs === 0 && audios === 0 && '—'}
                  </div>
                </td>
                <td className="px-4 py-3 text-right">
                  <div className="flex justify-end gap-1" onClick={(e) => e.stopPropagation()}>
                    <Button variant="ghost" size="icon" onClick={() => onEdit(song)}>
                      <Pencil className="h-4 w-4" />
                    </Button>
                    <Button variant="ghost" size="icon" className="text-destructive hover:text-destructive" onClick={() => onDelete(song)}>
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                </td>
              </tr>
            )
          })}
        </tbody>
      </table>
    </div>
  )
}

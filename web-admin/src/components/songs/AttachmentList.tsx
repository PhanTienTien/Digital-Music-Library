import { useState, useEffect, useRef } from 'react'
import { FileText, Music, Trash2, ExternalLink, Scissors, Play, Square, Loader2, X } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { FileUpload } from '@/components/common/FileUpload'
import { ConfirmDialog } from '@/components/common/ConfirmDialog'
import { SplitPdfModal } from '@/components/songs/SplitPdfModal'
import { attachmentsApi } from '@/api/attachments'
import client from '@/api/client'
import type { Attachment } from '@/types/song'

const TYPE_OPTIONS = [
  { value: 'PDF_SCORE', label: 'PDF Tổng phổ' },
  { value: 'PDF_PART', label: 'PDF Nhạc cụ' },
  { value: 'AUDIO_MP3', label: 'Audio MP3' },
]

function fmt(bytes: number | null) {
  if (!bytes) return ''
  return bytes > 1024 * 1024 ? `${(bytes / 1024 / 1024).toFixed(1)} MB` : `${(bytes / 1024).toFixed(0)} KB`
}

interface AttachmentListProps {
  songId: number
  attachments: Attachment[]
  onChanged: () => void
}

export function AttachmentList({ songId, attachments, onChanged }: AttachmentListProps) {
  const [uploadType, setUploadType] = useState('PDF_SCORE')
  const [uploadLabel, setUploadLabel] = useState('')
  const [progress, setProgress] = useState(0)
  const [isUploading, setIsUploading] = useState(false)
  const [deleteTarget, setDeleteTarget] = useState<Attachment | null>(null)
  const [isDeleting, setIsDeleting] = useState(false)
  const [splitOpen, setSplitOpen] = useState(false)

  const [activeAudio, setActiveAudio] = useState<{ id: number; blobUrl: string; label: string } | null>(null)
  const [loadingAudioId, setLoadingAudioId] = useState<number | null>(null)
  const [loadingPdfId, setLoadingPdfId] = useState<number | null>(null)
  const audioRef = useRef<HTMLAudioElement>(null)

  const handleOpenPdf = async (a: Attachment) => {
    setLoadingPdfId(a.id)
    try {
      const path = a.url.replace(/^\/api/, '')
      const res = await client.get<Blob>(path, { responseType: 'blob' })
      const blobUrl = URL.createObjectURL(res.data)
      const win = window.open(blobUrl, '_blank')
      // Revoke sau 15s — đủ để tab mới load xong PDF
      setTimeout(() => URL.revokeObjectURL(blobUrl), 15000)
      if (!win) alert('Trình duyệt chặn popup. Vui lòng cho phép popup từ trang này.')
    } catch {
      alert('Không thể mở file PDF.')
    } finally {
      setLoadingPdfId(null)
    }
  }

  // Revoke blob URL on change or unmount to prevent memory leaks
  useEffect(() => {
    const prev = activeAudio
    return () => { if (prev) URL.revokeObjectURL(prev.blobUrl) }
  }, [activeAudio])

  const stopAudio = () => setActiveAudio(null)

  const handlePlayToggle = async (a: Attachment) => {
    if (activeAudio?.id === a.id) { stopAudio(); return }
    setActiveAudio(null) // triggers useEffect cleanup on old blobUrl
    setLoadingAudioId(a.id)
    try {
      const path = a.url.replace(/^\/api/, '')
      const res = await client.get<Blob>(path, { responseType: 'blob' })
      const blobUrl = URL.createObjectURL(res.data)
      setActiveAudio({ id: a.id, blobUrl, label: a.label ?? 'Audio' })
    } catch {
      alert('Không thể tải file âm thanh.')
    } finally {
      setLoadingAudioId(null)
    }
  }

  const accept = uploadType === 'AUDIO_MP3' ? ['audio/mpeg', 'audio/mp3'] : ['application/pdf']

  const handleFile = async (file: File) => {
    setIsUploading(true)
    setProgress(0)
    try {
      await attachmentsApi.upload(songId, file, uploadType, uploadLabel || file.name, setProgress)
      onChanged()
      setUploadLabel('')
    } catch {
      alert('Upload thất bại. Vui lòng thử lại.')
    } finally {
      setIsUploading(false)
      setProgress(0)
    }
  }

  const handleDelete = async () => {
    if (!deleteTarget) return
    setIsDeleting(true)
    try {
      await attachmentsApi.delete(deleteTarget.id)
      onChanged()
    } finally {
      setIsDeleting(false)
      setDeleteTarget(null)
    }
  }

  return (
    <div className="space-y-4">
      {/* Attachment list */}
      {attachments.length === 0 ? (
        <p className="py-4 text-center text-sm text-muted-foreground">Chưa có file đính kèm</p>
      ) : (
        <div className="divide-y rounded-lg border">
          {attachments.map((a) => (
            <div key={a.id} className="flex items-center gap-3 px-4 py-3">
              {a.type === 'AUDIO_MP3' ? (
                <Music className={`h-4 w-4 shrink-0 ${activeAudio?.id === a.id ? 'text-green-500' : 'text-primary'}`} />
              ) : (
                <FileText className="h-4 w-4 shrink-0 text-primary" />
              )}
              <div className="min-w-0 flex-1">
                <p className="truncate text-sm font-medium">{a.label ?? a.type}</p>
                <div className="flex items-center gap-2 text-xs text-muted-foreground">
                  <Badge variant="secondary" className="text-xs">{a.type.replace('_', ' ')}</Badge>
                  {fmt(a.fileSize)}
                </div>
              </div>
              <div className="flex items-center gap-1">
                {a.type === 'AUDIO_MP3' ? (
                  <Button
                    variant="ghost" size="icon"
                    disabled={loadingAudioId === a.id}
                    onClick={() => handlePlayToggle(a)}
                    title={activeAudio?.id === a.id ? 'Dừng' : 'Phát'}
                  >
                    {loadingAudioId === a.id
                      ? <Loader2 className="h-4 w-4 animate-spin" />
                      : activeAudio?.id === a.id
                        ? <Square className="h-4 w-4 fill-current" />
                        : <Play className="h-4 w-4 fill-current" />
                    }
                  </Button>
                ) : (
                  <Button
                    variant="ghost" size="icon"
                    disabled={loadingPdfId === a.id}
                    onClick={() => handleOpenPdf(a)}
                    title="Mở PDF"
                  >
                    {loadingPdfId === a.id
                      ? <Loader2 className="h-4 w-4 animate-spin" />
                      : <ExternalLink className="h-4 w-4" />
                    }
                  </Button>
                )}
                <Button variant="ghost" size="icon" onClick={() => setDeleteTarget(a)} className="text-destructive hover:text-destructive">
                  <Trash2 className="h-4 w-4" />
                </Button>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Upload section */}
      <div className="rounded-lg border p-4 space-y-3">
        <div className="flex items-center justify-between">
          <p className="text-sm font-medium">Thêm file mới</p>
          <Button
            variant="outline" size="sm" className="h-7 gap-1.5 text-xs"
            onClick={() => setSplitOpen(true)}
          >
            <Scissors className="h-3.5 w-3.5" /> Tách bè từ PDF
          </Button>
        </div>
        <div className="grid grid-cols-2 gap-3">
          <div className="space-y-1.5">
            <Label className="text-xs">Loại file</Label>
            <Select value={uploadType} onValueChange={setUploadType}>
              <SelectTrigger className="h-8 text-xs"><SelectValue /></SelectTrigger>
              <SelectContent>
                {TYPE_OPTIONS.map((t) => <SelectItem key={t.value} value={t.value}>{t.label}</SelectItem>)}
              </SelectContent>
            </Select>
          </div>
          <div className="space-y-1.5">
            <Label className="text-xs">Nhãn (tuỳ chọn)</Label>
            <Input className="h-8 text-xs" value={uploadLabel} onChange={(e) => setUploadLabel(e.target.value)} placeholder="VD: Trumpet 1" />
          </div>
        </div>
        <FileUpload
          accept={accept}
          label={uploadType === 'AUDIO_MP3' ? 'Chọn file MP3' : 'Chọn file PDF'}
          onFile={handleFile}
          progress={progress}
          isUploading={isUploading}
        />
      </div>

      {/* Sticky audio player */}
      {activeAudio && (
        <div className="sticky bottom-4 rounded-lg border bg-background shadow-md p-3 space-y-2">
          <div className="flex items-center gap-2">
            <Music className="h-4 w-4 text-green-500 shrink-0" />
            <span className="text-sm font-medium flex-1 truncate">{activeAudio.label}</span>
            <Button variant="ghost" size="icon" className="h-7 w-7" onClick={stopAudio} title="Đóng">
              <X className="h-3.5 w-3.5" />
            </Button>
          </div>
          <audio
            ref={audioRef}
            controls
            autoPlay
            src={activeAudio.blobUrl}
            className="w-full h-10"
            onEnded={stopAudio}
          />
        </div>
      )}

      <ConfirmDialog
        open={!!deleteTarget}
        title="Xóa file đính kèm?"
        description={`File "${deleteTarget?.label ?? deleteTarget?.type}" sẽ bị xóa vĩnh viễn.`}
        confirmLabel="Xóa file"
        onConfirm={handleDelete}
        onCancel={() => setDeleteTarget(null)}
        isLoading={isDeleting}
      />

      <SplitPdfModal
        open={splitOpen}
        songId={songId}
        onClose={() => setSplitOpen(false)}
        onDone={onChanged}
      />
    </div>
  )
}

import { useState } from 'react'
import { FileText, Music, Trash2, ExternalLink, Scissors } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { FileUpload } from '@/components/common/FileUpload'
import { ConfirmDialog } from '@/components/common/ConfirmDialog'
import { SplitPdfModal } from '@/components/songs/SplitPdfModal'
import { attachmentsApi } from '@/api/attachments'
import type { Attachment } from '@/types/song'

const TYPE_OPTIONS = [
  { value: 'PDF_SCORE', label: 'PDF Tổng phổ' },
  { value: 'PDF_PART', label: 'PDF Nhạc cụ' },
  { value: 'AUDIO_MP3', label: 'Audio MP3' },
]

const BACKEND_URL = (import.meta.env.VITE_API_URL ?? 'http://localhost:8080/api').replace('/api', '')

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
                <Music className="h-4 w-4 shrink-0 text-primary" />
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
                <Button variant="ghost" size="icon" asChild>
                  <a href={`${BACKEND_URL}${a.url}`} target="_blank" rel="noreferrer">
                    <ExternalLink className="h-4 w-4" />
                  </a>
                </Button>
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

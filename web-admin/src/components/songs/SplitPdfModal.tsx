import { useState, useRef } from 'react'
import { PDFDocument } from 'pdf-lib'
import { Scissors, Plus, X, Upload, Check } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import {
  Dialog, DialogContent, DialogHeader, DialogTitle, DialogFooter,
} from '@/components/ui/dialog'
import { attachmentsApi } from '@/api/attachments'
import { cn } from '@/lib/utils'

interface PartRow {
  id: string
  label: string
  pages: number[] // 1-indexed
}

interface Props {
  open: boolean
  songId: number
  onClose: () => void
  onDone: () => void
}

let _id = 0
const uid = () => String(++_id)

const emptyPart = (): PartRow => ({ id: uid(), label: '', pages: [] })

export function SplitPdfModal({ open, songId, onClose, onDone }: Props) {
  const [pdfBuf, setPdfBuf] = useState<ArrayBuffer | null>(null)
  const [fileName, setFileName] = useState('')
  const [pageCount, setPageCount] = useState(0)
  const [parts, setParts] = useState<PartRow[]>([emptyPart()])
  const [doneCount, setDoneCount] = useState(0)
  const [isRunning, setIsRunning] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const fileRef = useRef<HTMLInputElement>(null)

  const reset = () => {
    setPdfBuf(null)
    setFileName('')
    setPageCount(0)
    setParts([emptyPart()])
    setDoneCount(0)
    setIsRunning(false)
    setError(null)
  }

  const handleClose = () => {
    if (isRunning) return
    reset()
    onClose()
  }

  const handlePdfSelect = async (file: File) => {
    try {
      const buf = await file.arrayBuffer()
      const doc = await PDFDocument.load(buf)
      setPdfBuf(buf)
      setFileName(file.name)
      setPageCount(doc.getPageCount())
      setParts([emptyPart()])
      setError(null)
    } catch {
      setError('Không đọc được file PDF. Vui lòng thử file khác.')
    }
  }

  const togglePage = (partId: string, page: number) => {
    setParts(prev => prev.map(p => {
      if (p.id !== partId) return p
      const pages = p.pages.includes(page)
        ? p.pages.filter(x => x !== page)
        : [...p.pages, page].sort((a, b) => a - b)
      return { ...p, pages }
    }))
  }

  const setLabel = (id: string, label: string) =>
    setParts(prev => prev.map(p => p.id === id ? { ...p, label } : p))

  const addPart = () => setParts(prev => [...prev, emptyPart()])

  const removePart = (id: string) => setParts(prev => prev.filter(p => p.id !== id))

  const canSubmit = !!pdfBuf && parts.length > 0
    && parts.every(p => p.label.trim() !== '' && p.pages.length > 0)

  const handleSubmit = async () => {
    if (!pdfBuf || !canSubmit) return
    setIsRunning(true)
    setDoneCount(0)
    setError(null)
    try {
      const srcDoc = await PDFDocument.load(pdfBuf)
      for (const part of parts) {
        const newDoc = await PDFDocument.create()
        const indices = part.pages.map(p => p - 1) // 0-indexed
        const copied = await newDoc.copyPages(srcDoc, indices)
        copied.forEach(page => newDoc.addPage(page))
        const bytes = await newDoc.save()
        const blob = new Blob([bytes.buffer as ArrayBuffer], { type: 'application/pdf' })
        const file = new File([blob], `${part.label}.pdf`, { type: 'application/pdf' })
        await attachmentsApi.upload(songId, file, 'PDF_PART', part.label)
        setDoneCount(c => c + 1)
      }
      onDone()
      reset()
      onClose()
    } catch {
      setError('Upload thất bại. Vui lòng thử lại.')
      setIsRunning(false)
    }
  }

  return (
    <Dialog open={open} onOpenChange={o => !o && handleClose()}>
      <DialogContent className="max-w-2xl max-h-[90vh] flex flex-col">
        <DialogHeader>
          <DialogTitle className="flex items-center gap-2">
            <Scissors className="h-4 w-4" /> Tách bè từ PDF
          </DialogTitle>
        </DialogHeader>

        <div className="overflow-y-auto flex-1 space-y-4 pr-1">
          {/* Step 1: chọn file */}
          {!pdfBuf ? (
            <div
              className="flex cursor-pointer flex-col items-center justify-center gap-3 rounded-lg border-2 border-dashed p-10 text-muted-foreground hover:bg-muted/40 transition-colors"
              onClick={() => fileRef.current?.click()}
            >
              <Upload className="h-8 w-8" />
              <p className="text-sm">Click để chọn file PDF tổng hợp</p>
              <input
                ref={fileRef}
                type="file"
                accept="application/pdf"
                className="hidden"
                onChange={e => e.target.files?.[0] && handlePdfSelect(e.target.files[0])}
              />
            </div>
          ) : (
            <div className="flex items-center gap-3 rounded-lg bg-muted px-4 py-2.5 text-sm">
              <span className="flex-1 font-medium truncate">{fileName}</span>
              <span className="text-muted-foreground shrink-0">{pageCount} trang</span>
              {!isRunning && (
                <Button
                  variant="ghost" size="sm" className="h-6 px-2 text-xs shrink-0"
                  onClick={() => { setPdfBuf(null); setFileName(''); setPageCount(0) }}
                >
                  Đổi file
                </Button>
              )}
            </div>
          )}

          {/* Step 2: phân trang */}
          {pdfBuf && (
            <div className="space-y-3">
              <p className="text-sm font-medium">Chọn trang cho từng bè</p>

              {parts.map((part, idx) => {
                const isDone = isRunning && idx < doneCount
                const isActive = isRunning && idx === doneCount

                return (
                  <div
                    key={part.id}
                    className={cn(
                      'rounded-lg border p-3 space-y-2 transition-colors',
                      isDone && 'border-green-500/40 bg-green-50/30',
                      isActive && 'border-primary/50 bg-primary/5',
                    )}
                  >
                    <div className="flex items-center gap-2">
                      <Input
                        className="h-8 text-sm"
                        placeholder={`VD: Trumpet ${idx + 1}`}
                        value={part.label}
                        disabled={isRunning}
                        onChange={e => setLabel(part.id, e.target.value)}
                      />
                      {isDone && <Check className="h-4 w-4 text-green-600 shrink-0" />}
                      {isActive && (
                        <span className="text-xs text-muted-foreground shrink-0 animate-pulse">
                          Đang upload...
                        </span>
                      )}
                      {!isRunning && parts.length > 1 && (
                        <Button
                          variant="ghost" size="icon" className="h-8 w-8 shrink-0"
                          onClick={() => removePart(part.id)}
                        >
                          <X className="h-3.5 w-3.5" />
                        </Button>
                      )}
                    </div>

                    {/* Page chips */}
                    <div className="flex flex-wrap gap-1.5">
                      {Array.from({ length: pageCount }, (_, i) => i + 1).map(page => (
                        <button
                          key={page}
                          disabled={isRunning}
                          onClick={() => togglePage(part.id, page)}
                          className={cn(
                            'h-7 w-7 rounded text-xs font-medium border transition-colors',
                            part.pages.includes(page)
                              ? 'bg-primary text-primary-foreground border-primary'
                              : 'bg-background hover:bg-muted border-input',
                            isRunning && 'cursor-not-allowed opacity-60',
                          )}
                        >
                          {page}
                        </button>
                      ))}
                    </div>

                    {part.pages.length > 0 && (
                      <p className="text-xs text-muted-foreground">
                        Trang đã chọn: {part.pages.join(', ')}
                      </p>
                    )}
                  </div>
                )
              })}

              {!isRunning && (
                <Button
                  variant="outline" size="sm" className="w-full gap-1.5"
                  onClick={addPart}
                >
                  <Plus className="h-3.5 w-3.5" /> Thêm bè
                </Button>
              )}
            </div>
          )}

          {isRunning && (
            <p className="text-sm text-center text-muted-foreground">
              Đang xử lý {doneCount}/{parts.length} bè...
            </p>
          )}

          {error && <p className="text-sm text-destructive">{error}</p>}
        </div>

        <DialogFooter className="pt-4 border-t">
          <Button variant="outline" onClick={handleClose} disabled={isRunning}>
            Hủy
          </Button>
          <Button onClick={handleSubmit} disabled={!canSubmit || isRunning}>
            {isRunning
              ? `Đang upload (${doneCount}/${parts.length})...`
              : `Tách & Upload${parts.filter(p => p.pages.length > 0).length > 0 ? ` (${parts.length} bè)` : ''}`
            }
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}

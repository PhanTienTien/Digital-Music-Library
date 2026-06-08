import { useRef, useState } from 'react'
import { Upload, X } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { cn } from '@/lib/utils'

const MAX_SIZE = 50 * 1024 * 1024 // 50 MB

interface FileUploadProps {
  accept: string[]
  label: string
  onFile: (file: File) => void
  progress?: number
  isUploading?: boolean
}

export function FileUpload({ accept, label, onFile, progress, isUploading }: FileUploadProps) {
  const inputRef = useRef<HTMLInputElement>(null)
  const [dragOver, setDragOver] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const validate = (file: File): boolean => {
    const ext = file.name.split('.').pop()?.toLowerCase() ?? ''
    const isAudioAccepted = accept.some(a => a.startsWith('audio/'))
    const isTypeValid = accept.includes(file.type)
      || (isAudioAccepted && (file.type.startsWith('audio/') || ext === 'mp3'))
    if (!isTypeValid) {
      setError(`Loại file không hợp lệ. Cho phép: ${accept.join(', ')}`)
      return false
    }
    if (file.size > MAX_SIZE) {
      setError('File vượt quá 50MB')
      return false
    }
    setError(null)
    return true
  }

  const handleFile = (file: File) => {
    if (validate(file)) onFile(file)
  }

  return (
    <div className="space-y-2">
      <div
        className={cn(
          'relative flex cursor-pointer flex-col items-center justify-center rounded-lg border-2 border-dashed p-6 transition-colors',
          dragOver ? 'border-primary bg-accent' : 'border-muted-foreground/25 hover:border-primary/50'
        )}
        onClick={() => inputRef.current?.click()}
        onDragOver={(e) => { e.preventDefault(); setDragOver(true) }}
        onDragLeave={() => setDragOver(false)}
        onDrop={(e) => {
          e.preventDefault()
          setDragOver(false)
          const file = e.dataTransfer.files[0]
          if (file) handleFile(file)
        }}
      >
        <Upload className="mb-2 h-6 w-6 text-muted-foreground" />
        <p className="text-sm font-medium">{label}</p>
        <p className="text-xs text-muted-foreground">Kéo thả hoặc click để chọn (tối đa 50MB)</p>

        {isUploading && progress !== undefined && (
          <div className="mt-3 w-full">
            <div className="h-2 w-full overflow-hidden rounded-full bg-secondary">
              <div
                className="h-full bg-primary transition-all duration-200"
                style={{ width: `${progress}%` }}
              />
            </div>
            <p className="mt-1 text-center text-xs text-muted-foreground">{progress}%</p>
          </div>
        )}
      </div>

      {error && (
        <div className="flex items-center gap-1 text-xs text-destructive">
          <X className="h-3 w-3" />
          {error}
        </div>
      )}

      <input
        ref={inputRef}
        type="file"
        className="hidden"
        accept={accept.join(',')}
        onChange={(e) => { const f = e.target.files?.[0]; if (f) handleFile(f); e.target.value = '' }}
      />
    </div>
  )
}

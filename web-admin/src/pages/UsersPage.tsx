import { useEffect, useState } from 'react'
import { usersApi } from '@/api/users'
import type { UserItem, CreateUserRequest } from '@/types/user'
import { useAuth } from '@/hooks/useAuth'
import { useToast } from '@/hooks/use-toast'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Badge } from '@/components/ui/badge'
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogFooter } from '@/components/ui/dialog'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { ConfirmDialog } from '@/components/common/ConfirmDialog'
import { UserPlus, Trash2 } from 'lucide-react'

const emptyForm: CreateUserRequest = { email: '', username: '', password: '', fullName: '', role: 'MEMBER' }

export function UsersPage() {
  const { user: currentUser } = useAuth()
  const { toast } = useToast()

  const [users, setUsers] = useState<UserItem[]>([])
  const [isLoading, setIsLoading] = useState(true)

  const [createOpen, setCreateOpen] = useState(false)
  const [form, setForm] = useState<CreateUserRequest>(emptyForm)
  const [formError, setFormError] = useState<string | null>(null)
  const [isSaving, setIsSaving] = useState(false)

  const [deleteTarget, setDeleteTarget] = useState<UserItem | null>(null)
  const [isDeleting, setIsDeleting] = useState(false)

  const load = async () => {
    setIsLoading(true)
    try {
      setUsers(await usersApi.list())
    } catch {
      toast({ title: 'Lỗi', description: 'Không thể tải danh sách thành viên', variant: 'destructive' })
    } finally {
      setIsLoading(false)
    }
  }

  useEffect(() => { load() }, [])

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault()
    setFormError(null)
    setIsSaving(true)
    try {
      const created = await usersApi.create(form)
      setUsers((prev) => [...prev, created])
      setCreateOpen(false)
      setForm(emptyForm)
      toast({ title: 'Đã tạo tài khoản', description: `${created.email} (${created.role})` })
    } catch (err: unknown) {
      const msg = (err as { response?: { data?: { message?: string } } })?.response?.data?.message
      setFormError(msg ?? 'Tạo tài khoản thất bại')
    } finally {
      setIsSaving(false)
    }
  }

  const handleDelete = async () => {
    if (!deleteTarget) return
    setIsDeleting(true)
    try {
      await usersApi.delete(deleteTarget.id)
      setUsers((prev) => prev.filter((u) => u.id !== deleteTarget.id))
      toast({ title: 'Đã xóa tài khoản', description: deleteTarget.email })
      setDeleteTarget(null)
    } catch {
      toast({ title: 'Lỗi', description: 'Không thể xóa tài khoản', variant: 'destructive' })
    } finally {
      setIsDeleting(false)
    }
  }

  const formatDate = (iso: string) =>
    new Date(iso).toLocaleDateString('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' })

  const displayId = (u: UserItem) => u.email

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold">Thành viên</h1>
          <p className="text-sm text-muted-foreground">Quản lý tài khoản trong ban nhạc</p>
        </div>
        <Button onClick={() => { setForm(emptyForm); setFormError(null); setCreateOpen(true) }}>
          <UserPlus className="mr-2 h-4 w-4" />
          Tạo tài khoản thành viên
        </Button>
      </div>

      {isLoading ? (
        <p className="text-sm text-muted-foreground">Đang tải...</p>
      ) : users.length === 0 ? (
        <p className="text-sm text-muted-foreground">Chưa có thành viên nào.</p>
      ) : (
        <div className="rounded-md border">
          <table className="w-full text-sm">
            <thead className="border-b bg-muted/40">
              <tr>
                <th className="px-4 py-3 text-left font-medium">Họ tên</th>
                <th className="px-4 py-3 text-left font-medium">Tài khoản</th>
                <th className="px-4 py-3 text-left font-medium">Vai trò</th>
                <th className="px-4 py-3 text-left font-medium">Ngày tạo</th>
                <th className="px-4 py-3" />
              </tr>
            </thead>
            <tbody>
              {users.map((u) => (
                <tr key={u.id} className="border-b last:border-0 hover:bg-muted/20">
                  <td className="px-4 py-3 font-medium">{u.fullName ?? '—'}</td>
                  <td className="px-4 py-3 text-muted-foreground">
                    <span>{displayId(u)}</span>
                    {u.email && u.username && (
                      <span className="ml-1 text-xs text-muted-foreground/60">({u.username})</span>
                    )}
                  </td>
                  <td className="px-4 py-3">
                    <Badge variant={u.role === 'ADMIN' ? 'default' : 'secondary'}>
                      {u.role === 'ADMIN' ? 'Ca trưởng' : 'Thành viên'}
                    </Badge>
                  </td>
                  <td className="px-4 py-3 text-muted-foreground">{formatDate(u.createdAt)}</td>
                  <td className="px-4 py-3 text-right">
                    {u.id !== currentUser?.userId && (
                      <Button
                        variant="ghost"
                        size="sm"
                        className="text-destructive hover:text-destructive"
                        onClick={() => setDeleteTarget(u)}
                      >
                        <Trash2 className="h-4 w-4" />
                      </Button>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Create mobile member dialog */}
      <Dialog open={createOpen} onOpenChange={(v) => !isSaving && setCreateOpen(v)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Tạo tài khoản thành viên</DialogTitle>
          </DialogHeader>
          <form onSubmit={handleCreate} className="space-y-4 pt-2">
            <div className="space-y-1.5">
              <Label htmlFor="fullName">Họ tên</Label>
              <Input
                id="fullName"
                value={form.fullName ?? ''}
                onChange={(e) => setForm({ ...form, fullName: e.target.value })}
                placeholder="Nguyễn Văn A"
              />
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="email">Email <span className="text-destructive">*</span></Label>
              <Input
                id="email"
                type="email"
                value={form.email}
                onChange={(e) => setForm({ ...form, email: e.target.value })}
                placeholder="member@example.com"
                required
              />
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="username">Tên đăng nhập (tùy chọn)</Label>
              <Input
                id="username"
                type="text"
                value={form.username ?? ''}
                onChange={(e) => setForm({ ...form, username: e.target.value })}
                placeholder="trumpet1"
              />
              <p className="text-xs text-muted-foreground">Alias đăng nhập thay thế email trên app</p>
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="password">Mật khẩu <span className="text-destructive">*</span></Label>
              <Input
                id="password"
                type="password"
                value={form.password}
                onChange={(e) => setForm({ ...form, password: e.target.value })}
                placeholder="Ít nhất 6 ký tự"
                minLength={6}
                required
              />
            </div>
            <div className="space-y-1.5">
              <Label>Vai trò</Label>
              <Select value={form.role} onValueChange={(v) => setForm({ ...form, role: v as 'ADMIN' | 'MEMBER' })}>
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="MEMBER">Thành viên</SelectItem>
                  <SelectItem value="ADMIN">Ca trưởng (Admin)</SelectItem>
                </SelectContent>
              </Select>
            </div>
            {formError && <p className="text-sm text-destructive">{formError}</p>}
            <DialogFooter>
              <Button type="button" variant="outline" onClick={() => setCreateOpen(false)} disabled={isSaving}>
                Hủy
              </Button>
              <Button type="submit" disabled={isSaving}>
                {isSaving ? 'Đang tạo...' : 'Tạo tài khoản'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      {/* Delete confirm */}
      <ConfirmDialog
        open={!!deleteTarget}
        title="Xóa tài khoản"
        description={`Bạn có chắc muốn xóa tài khoản "${deleteTarget ? displayId(deleteTarget) : ''}"? Hành động này không thể hoàn tác.`}
        confirmLabel="Xóa"
        onConfirm={handleDelete}
        onCancel={() => setDeleteTarget(null)}
        isLoading={isDeleting}
      />
    </div>
  )
}

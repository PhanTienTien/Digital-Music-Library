import { useEffect, useState } from 'react'
import { usersApi } from '@/api/users'
import type { UserItem, CreateUserRequest } from '@/types/user'
import { useAuth } from '@/hooks/useAuth'
import { useToast } from '@/hooks/use-toast'
import { Button } from '@/components/ui/button'
import { Badge } from '@/components/ui/badge'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import {
  Select, SelectContent, SelectItem, SelectTrigger, SelectValue,
} from '@/components/ui/select'
import {
  Dialog, DialogContent, DialogDescription, DialogFooter,
  DialogHeader, DialogTitle,
} from '@/components/ui/dialog'
import { ConfirmDialog } from '@/components/common/ConfirmDialog'
import { Trash2, UserPlus } from 'lucide-react'

interface CreateForm {
  email: string
  username: string
  password: string
  fullName: string
  role: 'ADMIN' | 'MEMBER'
}

const EMPTY_FORM: CreateForm = {
  email: '',
  username: '',
  password: '',
  fullName: '',
  role: 'MEMBER',
}

export function UsersPage() {
  const { user: currentUser } = useAuth()
  const { toast } = useToast()

  const [users, setUsers] = useState<UserItem[]>([])
  const [isLoading, setIsLoading] = useState(true)

  const [deleteTarget, setDeleteTarget] = useState<UserItem | null>(null)
  const [isDeleting, setIsDeleting] = useState(false)

  const [createOpen, setCreateOpen] = useState(false)
  const [form, setForm] = useState<CreateForm>(EMPTY_FORM)
  const [formError, setFormError] = useState<string | null>(null)
  const [isCreating, setIsCreating] = useState(false)

  const load = async () => {
    setIsLoading(true)
    try {
      setUsers(await usersApi.list())
    } catch {
      toast({ title: 'Lỗi', description: 'Không thể tải danh sách người dùng', variant: 'destructive' })
    } finally {
      setIsLoading(false)
    }
  }

  useEffect(() => { load() }, []) // eslint-disable-line

  const openCreate = () => {
    setForm(EMPTY_FORM)
    setFormError(null)
    setCreateOpen(true)
  }

  const handleCreate = async () => {
    if (!form.email.trim()) { setFormError('Email là bắt buộc'); return }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email)) { setFormError('Email không hợp lệ'); return }
    if (!form.password) { setFormError('Mật khẩu là bắt buộc'); return }
    if (form.password.length < 6) { setFormError('Mật khẩu tối thiểu 6 ký tự'); return }

    setFormError(null)
    setIsCreating(true)
    try {
      const req: CreateUserRequest = {
        email: form.email.trim(),
        password: form.password,
        role: form.role,
        ...(form.username.trim() && { username: form.username.trim() }),
        ...(form.fullName.trim() && { fullName: form.fullName.trim() }),
      }
      const created = await usersApi.create(req)
      setUsers((prev) => [created, ...prev])
      toast({ title: 'Tạo tài khoản thành công', description: created.email })
      setCreateOpen(false)
    } catch (err: unknown) {
      const msg = (err as { response?: { data?: { message?: string } } })?.response?.data?.message
      setFormError(msg ?? 'Tạo tài khoản thất bại. Email hoặc tên đăng nhập đã tồn tại.')
    } finally {
      setIsCreating(false)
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

  const adminCount = users.filter((u) => u.role === 'ADMIN').length
  const memberCount = users.filter((u) => u.role === 'MEMBER').length

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold">Quản lý người dùng</h1>
          <p className="text-sm text-muted-foreground">Tạo và quản lý tài khoản trong hệ thống</p>
        </div>
        <Button onClick={openCreate}>
          <UserPlus className="mr-2 h-4 w-4" />
          Tạo tài khoản
        </Button>
      </div>

      {/* Stats */}
      {!isLoading && users.length > 0 && (
        <div className="flex gap-2 text-sm text-muted-foreground">
          <span>{users.length} tài khoản</span>
          <span>·</span>
          <span>{adminCount} ca trưởng</span>
          <span>·</span>
          <span>{memberCount} thành viên</span>
        </div>
      )}

      {/* Table */}
      {isLoading ? (
        <p className="text-sm text-muted-foreground">Đang tải...</p>
      ) : users.length === 0 ? (
        <p className="text-sm text-muted-foreground">Chưa có tài khoản nào.</p>
      ) : (
        <div className="rounded-md border">
          <table className="w-full text-sm">
            <thead className="border-b bg-muted/40">
              <tr>
                <th className="px-4 py-3 text-left font-medium">Họ tên</th>
                <th className="px-4 py-3 text-left font-medium">Email</th>
                <th className="px-4 py-3 text-left font-medium">Alias đăng nhập</th>
                <th className="px-4 py-3 text-left font-medium">Vai trò</th>
                <th className="px-4 py-3 text-left font-medium">Ngày tạo</th>
                <th className="px-4 py-3" />
              </tr>
            </thead>
            <tbody>
              {users.map((u) => (
                <tr key={u.id} className="border-b last:border-0 hover:bg-muted/20">
                  <td className="px-4 py-3 font-medium">{u.fullName ?? '—'}</td>
                  <td className="px-4 py-3 text-muted-foreground">{u.email}</td>
                  <td className="px-4 py-3 text-muted-foreground">{u.username ?? '—'}</td>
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

      {/* Create Dialog */}
      <Dialog
        open={createOpen}
        onOpenChange={(open) => { setCreateOpen(open); if (!open) setFormError(null) }}
      >
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>Tạo tài khoản mới</DialogTitle>
            <DialogDescription>
              Tài khoản <strong>Thành viên</strong> dùng để đăng nhập trên app mobile.
              Tài khoản <strong>Ca trưởng</strong> có quyền quản trị trên web.
            </DialogDescription>
          </DialogHeader>

          <div className="space-y-4">
            <div className="space-y-1.5">
              <Label htmlFor="cu-email">
                Email <span className="text-destructive">*</span>
              </Label>
              <Input
                id="cu-email"
                type="email"
                placeholder="member@example.com"
                value={form.email}
                onChange={(e) => setForm((f) => ({ ...f, email: e.target.value }))}
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="cu-fullName">Họ tên đầy đủ</Label>
              <Input
                id="cu-fullName"
                placeholder="Nguyễn Văn A"
                value={form.fullName}
                onChange={(e) => setForm((f) => ({ ...f, fullName: e.target.value }))}
              />
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="cu-username">
                Tên đăng nhập alias{' '}
                <span className="text-muted-foreground font-normal">(tùy chọn)</span>
              </Label>
              <Input
                id="cu-username"
                placeholder="trumpet1"
                value={form.username}
                onChange={(e) => setForm((f) => ({ ...f, username: e.target.value }))}
              />
              <p className="text-xs text-muted-foreground">
                Cho phép đăng nhập bằng alias thay vì email
              </p>
            </div>

            <div className="space-y-1.5">
              <Label htmlFor="cu-password">
                Mật khẩu <span className="text-destructive">*</span>
              </Label>
              <Input
                id="cu-password"
                type="password"
                placeholder="Tối thiểu 6 ký tự"
                value={form.password}
                onChange={(e) => setForm((f) => ({ ...f, password: e.target.value }))}
              />
            </div>

            <div className="space-y-1.5">
              <Label>
                Vai trò <span className="text-destructive">*</span>
              </Label>
              <Select
                value={form.role}
                onValueChange={(v) => setForm((f) => ({ ...f, role: v as 'ADMIN' | 'MEMBER' }))}
              >
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="MEMBER">Thành viên (app mobile)</SelectItem>
                  <SelectItem value="ADMIN">Ca trưởng (admin panel)</SelectItem>
                </SelectContent>
              </Select>
            </div>

            {formError && (
              <p className="text-sm text-destructive">{formError}</p>
            )}
          </div>

          <DialogFooter>
            <Button
              variant="outline"
              onClick={() => setCreateOpen(false)}
              disabled={isCreating}
            >
              Hủy
            </Button>
            <Button onClick={handleCreate} disabled={isCreating}>
              {isCreating ? 'Đang tạo...' : 'Tạo tài khoản'}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Delete Confirm */}
      <ConfirmDialog
        open={!!deleteTarget}
        title="Xóa tài khoản"
        description={`Bạn có chắc muốn xóa tài khoản "${deleteTarget?.email ?? ''}"? Hành động này không thể hoàn tác.`}
        confirmLabel="Xóa"
        onConfirm={handleDelete}
        onCancel={() => setDeleteTarget(null)}
        isLoading={isDeleting}
      />
    </div>
  )
}

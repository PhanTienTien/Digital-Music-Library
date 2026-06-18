import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Plus, Trash2, Users } from 'lucide-react'
import { groupsApi } from '@/api/groups'
import type { Group } from '@/types/group'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Badge } from '@/components/ui/badge'
import { Dialog, DialogContent, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog'
import { ConfirmDialog } from '@/components/common/ConfirmDialog'
import { useToast } from '@/hooks/use-toast'

export function GroupsPage() {
  const navigate = useNavigate()
  const { toast } = useToast()

  const [groups, setGroups] = useState<Group[]>([])
  const [isLoading, setIsLoading] = useState(true)

  const [createOpen, setCreateOpen] = useState(false)
  const [newName, setNewName] = useState('')
  const [isCreating, setIsCreating] = useState(false)

  const [deleteTarget, setDeleteTarget] = useState<Group | null>(null)
  const [isDeleting, setIsDeleting] = useState(false)

  const load = async () => {
    setIsLoading(true)
    try {
      setGroups(await groupsApi.list())
    } catch {
      toast({ title: 'Lỗi', description: 'Không thể tải danh sách nhóm', variant: 'destructive' })
    } finally {
      setIsLoading(false)
    }
  }

  useEffect(() => { load() }, []) // eslint-disable-line

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!newName.trim()) return
    setIsCreating(true)
    try {
      const group = await groupsApi.create(newName.trim())
      setGroups((prev) => [group, ...prev])
      setCreateOpen(false)
      setNewName('')
      toast({ title: 'Đã tạo nhóm', description: group.name })
    } catch {
      toast({ title: 'Lỗi', description: 'Tạo nhóm thất bại', variant: 'destructive' })
    } finally {
      setIsCreating(false)
    }
  }

  const handleDelete = async () => {
    if (!deleteTarget) return
    setIsDeleting(true)
    try {
      await groupsApi.delete(deleteTarget.id)
      setGroups((prev) => prev.filter((g) => g.id !== deleteTarget.id))
      toast({ title: 'Đã xóa nhóm', description: deleteTarget.name })
      setDeleteTarget(null)
    } catch {
      toast({ title: 'Lỗi', description: 'Xóa nhóm thất bại', variant: 'destructive' })
    } finally {
      setIsDeleting(false)
    }
  }

  const fmt = (iso: string) =>
    new Date(iso).toLocaleDateString('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' })

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold">Nhóm</h1>
          <p className="text-sm text-muted-foreground">Quản lý nhóm ban nhạc ({groups.length})</p>
        </div>
        <Button onClick={() => { setNewName(''); setCreateOpen(true) }}>
          <Plus className="mr-2 h-4 w-4" />
          Tạo nhóm
        </Button>
      </div>

      {isLoading ? (
        <p className="text-sm text-muted-foreground">Đang tải...</p>
      ) : groups.length === 0 ? (
        <div className="flex flex-col items-center gap-3 py-16 text-muted-foreground">
          <Users className="h-12 w-12 opacity-30" />
          <p>Chưa có nhóm nào.</p>
        </div>
      ) : (
        <div className="rounded-md border">
          <table className="w-full text-sm">
            <thead className="border-b bg-muted/40">
              <tr>
                <th className="px-4 py-3 text-left font-medium">Tên nhóm</th>
                <th className="px-4 py-3 text-left font-medium">Mã mời</th>
                <th className="px-4 py-3 text-left font-medium">Thành viên</th>
                <th className="px-4 py-3 text-left font-medium">Ngày tạo</th>
                <th className="px-4 py-3" />
              </tr>
            </thead>
            <tbody>
              {groups.map((g) => (
                <tr
                  key={g.id}
                  className="cursor-pointer border-b last:border-0 hover:bg-muted/20"
                  onClick={() => navigate(`/groups/${g.id}`)}
                >
                  <td className="px-4 py-3 font-medium">{g.name}</td>
                  <td className="px-4 py-3">
                    <Badge variant="outline" className="font-mono">{g.inviteCode}</Badge>
                  </td>
                  <td className="px-4 py-3 text-muted-foreground">{g.memberCount} thành viên</td>
                  <td className="px-4 py-3 text-muted-foreground">{fmt(g.createdAt)}</td>
                  <td
                    className="px-4 py-3 text-right"
                    onClick={(e) => e.stopPropagation()}
                  >
                    <Button
                      variant="ghost"
                      size="sm"
                      className="text-destructive hover:text-destructive"
                      onClick={() => setDeleteTarget(g)}
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Create dialog */}
      <Dialog open={createOpen} onOpenChange={(v) => !isCreating && setCreateOpen(v)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Tạo nhóm mới</DialogTitle>
          </DialogHeader>
          <form onSubmit={handleCreate} className="space-y-4 pt-2">
            <div className="space-y-1.5">
              <Label htmlFor="groupName">
                Tên nhóm <span className="text-destructive">*</span>
              </Label>
              <Input
                id="groupName"
                value={newName}
                onChange={(e) => setNewName(e.target.value)}
                placeholder="Ban Kèn TNTT"
                required
                autoFocus
              />
            </div>
            <DialogFooter>
              <Button
                type="button"
                variant="outline"
                onClick={() => setCreateOpen(false)}
                disabled={isCreating}
              >
                Hủy
              </Button>
              <Button type="submit" disabled={isCreating}>
                {isCreating ? 'Đang tạo...' : 'Tạo nhóm'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <ConfirmDialog
        open={!!deleteTarget}
        title="Xóa nhóm"
        description={`Xóa nhóm "${deleteTarget?.name}"? Tất cả sự kiện và thành viên trong nhóm sẽ bị xóa. Không thể hoàn tác.`}
        confirmLabel="Xóa nhóm"
        onConfirm={handleDelete}
        onCancel={() => setDeleteTarget(null)}
        isLoading={isDeleting}
      />
    </div>
  )
}

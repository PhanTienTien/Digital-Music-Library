import { useCallback, useEffect, useRef, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import {
  ArrowLeft, Check, ChevronRight, ClipboardCopy, Pencil, Plus,
  RefreshCw, Search, Trash2, X,
} from 'lucide-react'
import { groupsApi } from '@/api/groups'
import { eventsApi } from '@/api/events'
import { songsApi } from '@/api/songs'
import type { Group, GroupMember } from '@/types/group'
import type { MusicEvent, EventSong } from '@/types/event'
import type { Song } from '@/types/song'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Badge } from '@/components/ui/badge'
import { Dialog, DialogContent, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog'
import { ConfirmDialog } from '@/components/common/ConfirmDialog'
import { useToast } from '@/hooks/use-toast'
import { cn } from '@/lib/utils'

const SECTION_ORDER = ['Ca nhập lễ', 'Đáp ca', 'Dâng lễ', 'Hiệp lễ', 'Kết lễ']

type Tab = 'members' | 'songs' | 'events'

export function GroupDetailPage() {
  const { id } = useParams<{ id: string }>()
  const groupId = Number(id)
  const navigate = useNavigate()
  const { toast } = useToast()

  // ── State ──────────────────────────────────────────────────────────────────
  const [group, setGroup] = useState<Group | null>(null)
  const [members, setMembers] = useState<GroupMember[]>([])
  const [groupSongs, setGroupSongs] = useState<Song[]>([])
  const [events, setEvents] = useState<MusicEvent[]>([])
  const [isLoading, setIsLoading] = useState(true)
  const [activeTab, setActiveTab] = useState<Tab>('members')

  // ── Load data ──────────────────────────────────────────────────────────────
  const load = async () => {
    setIsLoading(true)
    try {
      const [g, mem, songs, evs] = await Promise.all([
        groupsApi.get(groupId),
        groupsApi.listMembers(groupId),
        groupsApi.listSongs(groupId),
        eventsApi.list(groupId),
      ])
      setGroup(g)
      setMembers(mem)
      setGroupSongs(songs)
      setEvents(evs)
    } catch {
      toast({ title: 'Lỗi', description: 'Không thể tải thông tin nhóm', variant: 'destructive' })
    } finally {
      setIsLoading(false)
    }
  }

  useEffect(() => { load() }, [groupId]) // eslint-disable-line

  const fmt = (iso: string) =>
    new Date(iso).toLocaleDateString('vi-VN', { day: '2-digit', month: '2-digit', year: 'numeric' })

  if (isLoading) return <p className="py-8 text-center text-muted-foreground">Đang tải...</p>
  if (!group) return <p className="py-8 text-center text-destructive">Không tìm thấy nhóm.</p>

  return (
    <div className="space-y-6">
      {/* Header */}
      <GroupHeader
        group={group}
        onGroupUpdated={setGroup}
        onGroupDeleted={() => navigate('/groups')}
        groupId={groupId}
        toast={toast}
      />

      {/* Tabs */}
      <div className="border-b">
        <nav className="flex gap-1">
          {([
            { key: 'members', label: `Thành viên (${members.length})` },
            { key: 'songs', label: `Bài nhạc (${groupSongs.length})` },
            { key: 'events', label: `Sự kiện (${events.length})` },
          ] as { key: Tab; label: string }[]).map(({ key, label }) => (
            <button
              key={key}
              onClick={() => setActiveTab(key)}
              className={cn(
                'border-b-2 px-4 py-2 text-sm font-medium transition-colors',
                activeTab === key
                  ? 'border-primary text-primary'
                  : 'border-transparent text-muted-foreground hover:text-foreground',
              )}
            >
              {label}
            </button>
          ))}
        </nav>
      </div>

      {/* Tab content */}
      {activeTab === 'members' && (
        <MembersTab
          members={members}
          groupId={groupId}
          onRefresh={() => groupsApi.listMembers(groupId).then(setMembers)}
          toast={toast}
        />
      )}
      {activeTab === 'songs' && (
        <SongsTab
          groupId={groupId}
          groupSongs={groupSongs}
          setGroupSongs={setGroupSongs}
          toast={toast}
        />
      )}
      {activeTab === 'events' && (
        <EventsTab
          groupId={groupId}
          events={events}
          setEvents={setEvents}
          groupSongs={groupSongs}
          toast={toast}
          fmt={fmt}
        />
      )}
    </div>
  )
}

// ── GroupHeader ────────────────────────────────────────────────────────────────

function GroupHeader({
  group, groupId, onGroupUpdated, onGroupDeleted, toast,
}: {
  group: Group
  groupId: number
  onGroupUpdated: (g: Group) => void
  onGroupDeleted: () => void
  toast: ReturnType<typeof useToast>['toast']
}) {
  const [renaming, setRenaming] = useState(false)
  const [newName, setNewName] = useState(group.name)
  const [isSaving, setIsSaving] = useState(false)
  const [deleteOpen, setDeleteOpen] = useState(false)
  const [isDeleting, setIsDeleting] = useState(false)

  const handleRename = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!newName.trim() || newName.trim() === group.name) { setRenaming(false); return }
    setIsSaving(true)
    try {
      const updated = await groupsApi.update(groupId, newName.trim())
      onGroupUpdated(updated)
      setRenaming(false)
    } catch {
      toast({ title: 'Lỗi', description: 'Đổi tên thất bại', variant: 'destructive' })
    } finally {
      setIsSaving(false)
    }
  }

  const handleRegenCode = async () => {
    try {
      const updated = await groupsApi.regenerateCode(groupId)
      onGroupUpdated(updated)
      toast({ title: 'Mã mời mới đã tạo', description: updated.inviteCode })
    } catch {
      toast({ title: 'Lỗi', description: 'Đặt lại mã thất bại', variant: 'destructive' })
    }
  }

  const handleDelete = async () => {
    setIsDeleting(true)
    try {
      await groupsApi.delete(groupId)
      onGroupDeleted()
    } catch {
      toast({ title: 'Lỗi', description: 'Xóa nhóm thất bại', variant: 'destructive' })
      setIsDeleting(false)
    }
  }

  return (
    <div className="space-y-3">
      <div className="flex items-start justify-between gap-4">
        <div className="flex items-center gap-3">
          <Button variant="ghost" size="icon" onClick={() => window.history.back()}>
            <ArrowLeft className="h-4 w-4" />
          </Button>
          {renaming ? (
            <form onSubmit={handleRename} className="flex items-center gap-2">
              <Input
                value={newName}
                onChange={(e) => setNewName(e.target.value)}
                className="h-9 text-xl font-bold"
                autoFocus
              />
              <Button type="submit" size="icon" variant="ghost" disabled={isSaving}>
                <Check className="h-4 w-4 text-green-600" />
              </Button>
              <Button type="button" size="icon" variant="ghost" onClick={() => setRenaming(false)}>
                <X className="h-4 w-4" />
              </Button>
            </form>
          ) : (
            <div className="flex items-center gap-2">
              <h1 className="text-2xl font-bold">{group.name}</h1>
              <Button
                variant="ghost"
                size="icon"
                className="h-7 w-7"
                onClick={() => { setNewName(group.name); setRenaming(true) }}
              >
                <Pencil className="h-3.5 w-3.5" />
              </Button>
            </div>
          )}
        </div>
        <Button
          variant="ghost"
          size="sm"
          className="text-destructive hover:text-destructive"
          onClick={() => setDeleteOpen(true)}
        >
          <Trash2 className="mr-1.5 h-4 w-4" />
          Xóa nhóm
        </Button>
      </div>

      {/* Invite code */}
      <div className="flex items-center gap-3 rounded-md border bg-muted/30 px-4 py-2.5">
        <span className="text-xs text-muted-foreground">Mã mời:</span>
        <code className="font-mono text-sm font-semibold">{group.inviteCode}</code>
        <Button
          variant="ghost"
          size="icon"
          className="h-6 w-6"
          onClick={() => {
            navigator.clipboard.writeText(group.inviteCode)
            toast({ title: 'Đã sao chép mã mời' })
          }}
        >
          <ClipboardCopy className="h-3.5 w-3.5" />
        </Button>
        <Button
          variant="ghost"
          size="icon"
          className="h-6 w-6"
          title="Đặt lại mã mời"
          onClick={handleRegenCode}
        >
          <RefreshCw className="h-3.5 w-3.5" />
        </Button>
        <span className="ml-auto text-xs text-muted-foreground">
          {group.memberCount} thành viên
        </span>
      </div>

      <ConfirmDialog
        open={deleteOpen}
        title="Xóa nhóm"
        description={`Xóa nhóm "${group.name}"? Tất cả thành viên, bài nhạc và sự kiện trong nhóm sẽ bị xóa vĩnh viễn.`}
        confirmLabel="Xóa nhóm"
        onConfirm={handleDelete}
        onCancel={() => setDeleteOpen(false)}
        isLoading={isDeleting}
      />
    </div>
  )
}

// ── MembersTab ─────────────────────────────────────────────────────────────────

function MembersTab({
  members, groupId, onRefresh, toast,
}: {
  members: GroupMember[]
  groupId: number
  onRefresh: () => Promise<void>
  toast: ReturnType<typeof useToast>['toast']
}) {
  const [removeTarget, setRemoveTarget] = useState<GroupMember | null>(null)
  const [isRemoving, setIsRemoving] = useState(false)
  const [promotingId, setPromotingId] = useState<number | null>(null)

  const displayName = (m: GroupMember) => m.fullName ?? m.username ?? m.email ?? 'Thành viên'

  const handleRemove = async () => {
    if (!removeTarget) return
    setIsRemoving(true)
    try {
      await groupsApi.removeMember(groupId, removeTarget.userId)
      await onRefresh()
      toast({ title: 'Đã xóa thành viên', description: displayName(removeTarget) })
      setRemoveTarget(null)
    } catch (err: unknown) {
      const msg = (err as { response?: { data?: { message?: string } } })?.response?.data?.message
      toast({ title: 'Lỗi', description: msg ?? 'Xóa thành viên thất bại', variant: 'destructive' })
    } finally {
      setIsRemoving(false)
    }
  }

  const handlePromote = async (m: GroupMember) => {
    setPromotingId(m.userId)
    try {
      await groupsApi.promoteMember(groupId, m.userId)
      await onRefresh()
      toast({ title: 'Đã đặt làm Ca trưởng', description: displayName(m) })
    } catch {
      toast({ title: 'Lỗi', description: 'Thao tác thất bại', variant: 'destructive' })
    } finally {
      setPromotingId(null)
    }
  }

  if (members.length === 0) {
    return <p className="py-8 text-center text-muted-foreground">Chưa có thành viên.</p>
  }

  return (
    <>
      <div className="rounded-md border">
        <table className="w-full text-sm">
          <thead className="border-b bg-muted/40">
            <tr>
              <th className="px-4 py-3 text-left font-medium">Thành viên</th>
              <th className="px-4 py-3 text-left font-medium">Email</th>
              <th className="px-4 py-3 text-left font-medium">Vai trò</th>
              <th className="px-4 py-3" />
            </tr>
          </thead>
          <tbody>
            {members.map((m) => (
              <tr key={m.userId} className="border-b last:border-0">
                <td className="px-4 py-3 font-medium">{displayName(m)}</td>
                <td className="px-4 py-3 text-muted-foreground">
                  {m.email ?? '—'}
                  {m.username && (
                    <span className="ml-1 text-xs text-muted-foreground/60">({m.username})</span>
                  )}
                </td>
                <td className="px-4 py-3">
                  <Badge variant={m.groupRole === 'ADMIN' ? 'default' : 'secondary'}>
                    {m.groupRole === 'ADMIN' ? 'Ca trưởng' : 'Thành viên'}
                  </Badge>
                </td>
                <td className="px-4 py-3 text-right">
                  <div className="flex items-center justify-end gap-1">
                    {m.groupRole !== 'ADMIN' && (
                      <Button
                        variant="ghost"
                        size="sm"
                        disabled={promotingId === m.userId}
                        onClick={() => handlePromote(m)}
                        title="Đặt làm Ca trưởng"
                      >
                        {promotingId === m.userId ? '...' : 'Đặt làm Ca trưởng'}
                      </Button>
                    )}
                    <Button
                      variant="ghost"
                      size="icon"
                      className="text-destructive hover:text-destructive"
                      onClick={() => setRemoveTarget(m)}
                    >
                      <Trash2 className="h-4 w-4" />
                    </Button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <ConfirmDialog
        open={!!removeTarget}
        title="Xóa thành viên"
        description={`Xóa ${removeTarget ? displayName(removeTarget) : ''} khỏi nhóm?`}
        confirmLabel="Xóa"
        onConfirm={handleRemove}
        onCancel={() => setRemoveTarget(null)}
        isLoading={isRemoving}
      />
    </>
  )
}

// ── SongsTab ───────────────────────────────────────────────────────────────────

function SongsTab({
  groupId, groupSongs, setGroupSongs, toast,
}: {
  groupId: number
  groupSongs: Song[]
  setGroupSongs: (songs: Song[]) => void
  toast: ReturnType<typeof useToast>['toast']
}) {
  const [addOpen, setAddOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [searchResults, setSearchResults] = useState<Song[]>([])
  const [isSearching, setIsSearching] = useState(false)
  const [removingId, setRemovingId] = useState<number | null>(null)
  const debounceRef = useRef<ReturnType<typeof setTimeout> | null>(null)

  const loadSongs = useCallback(async (q: string) => {
    setIsSearching(true)
    try {
      const page = await songsApi.search({ q: q.trim(), size: 50 })
      setSearchResults(page.content)
    } catch {
      toast({ title: 'Lỗi', description: 'Tải bài nhạc thất bại', variant: 'destructive' })
    } finally {
      setIsSearching(false)
    }
  }, [toast])

  // Load all songs when dialog opens
  useEffect(() => {
    if (addOpen) {
      setQuery('')
      loadSongs('')
    }
  }, [addOpen, loadSongs])

  const handleQueryChange = (val: string) => {
    setQuery(val)
    if (debounceRef.current) clearTimeout(debounceRef.current)
    debounceRef.current = setTimeout(() => loadSongs(val), 300)
  }

  const handleAddSong = async (song: Song) => {
    try {
      await groupsApi.addSong(groupId, song.id)
      setGroupSongs([...groupSongs, song])
      toast({ title: 'Đã thêm bài nhạc', description: song.title })
    } catch (err: unknown) {
      const msg = (err as { response?: { data?: { message?: string } } })?.response?.data?.message
      toast({ title: 'Lỗi', description: msg ?? 'Thêm bài thất bại', variant: 'destructive' })
    }
  }

  const handleRemoveSong = async (song: Song) => {
    setRemovingId(song.id)
    try {
      await groupsApi.removeSong(groupId, song.id)
      setGroupSongs(groupSongs.filter((s) => s.id !== song.id))
      toast({ title: 'Đã xóa bài nhạc', description: song.title })
    } catch {
      toast({ title: 'Lỗi', description: 'Xóa bài thất bại', variant: 'destructive' })
    } finally {
      setRemovingId(null)
    }
  }

  return (
    <>
      <div className="flex items-center justify-between">
        <p className="text-sm text-muted-foreground">
          {groupSongs.length === 0
            ? 'Thư viện nhóm chưa có bài nào.'
            : `${groupSongs.length} bài trong thư viện nhóm`}
        </p>
        <Button size="sm" onClick={() => setAddOpen(true)}>
          <Plus className="mr-1.5 h-4 w-4" />
          Thêm bài
        </Button>
      </div>

      {groupSongs.length > 0 && (
        <div className="rounded-md border">
          <table className="w-full text-sm">
            <thead className="border-b bg-muted/40">
              <tr>
                <th className="px-4 py-3 text-left font-medium">Tên bài</th>
                <th className="px-4 py-3 text-left font-medium">Tác giả</th>
                <th className="px-4 py-3 text-left font-medium">Tông</th>
                <th className="px-4 py-3" />
              </tr>
            </thead>
            <tbody>
              {groupSongs.map((s) => (
                <tr key={s.id} className="border-b last:border-0">
                  <td className="px-4 py-3 font-medium">{s.title}</td>
                  <td className="px-4 py-3 text-muted-foreground">{s.composer ?? '—'}</td>
                  <td className="px-4 py-3 text-muted-foreground">{s.keySig ?? '—'}</td>
                  <td className="px-4 py-3 text-right">
                    <Button
                      variant="ghost"
                      size="icon"
                      className="text-destructive hover:text-destructive"
                      disabled={removingId === s.id}
                      onClick={() => handleRemoveSong(s)}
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

      {/* Add song dialog */}
      <Dialog open={addOpen} onOpenChange={setAddOpen}>
        <DialogContent className="max-w-lg">
          <DialogHeader>
            <DialogTitle>Thêm bài nhạc vào nhóm</DialogTitle>
          </DialogHeader>
          <div className="space-y-3">
            <div className="relative">
              <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
              <Input
                className="pl-9"
                placeholder="Tìm tên bài, tác giả..."
                value={query}
                onChange={(e) => handleQueryChange(e.target.value)}
                autoFocus
              />
            </div>

            {isSearching ? (
              <p className="py-4 text-center text-sm text-muted-foreground">Đang tải...</p>
            ) : searchResults.length > 0 ? (
              <div className="max-h-80 overflow-y-auto rounded-md border">
                {searchResults.map((s) => {
                  const inGroup = groupSongs.some((gs) => gs.id === s.id)
                  return (
                    <div
                      key={s.id}
                      className={cn(
                        'flex items-center justify-between border-b px-3 py-2.5 last:border-0',
                        inGroup
                          ? 'opacity-50 cursor-default'
                          : 'hover:bg-muted/30 cursor-pointer',
                      )}
                      onClick={() => !inGroup && handleAddSong(s)}
                    >
                      <div className="min-w-0">
                        <p className="truncate text-sm font-medium">{s.title}</p>
                        <p className="truncate text-xs text-muted-foreground">
                          {[s.composer, s.keySig, s.category].filter(Boolean).join(' · ')}
                        </p>
                      </div>
                      {inGroup ? (
                        <Check className="ml-3 h-4 w-4 shrink-0 text-green-600" />
                      ) : (
                        <Plus className="ml-3 h-4 w-4 shrink-0 text-muted-foreground" />
                      )}
                    </div>
                  )
                })}
              </div>
            ) : (
              <p className="py-4 text-center text-sm text-muted-foreground">
                {query ? 'Không tìm thấy bài nào.' : 'Thư viện bài nhạc trống.'}
              </p>
            )}
          </div>
          <DialogFooter>
            <Button variant="outline" onClick={() => setAddOpen(false)}>Đóng</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </>
  )
}

// ── EventsTab ──────────────────────────────────────────────────────────────────

function EventsTab({
  groupId, events, setEvents, groupSongs, toast, fmt,
}: {
  groupId: number
  events: MusicEvent[]
  setEvents: (evs: MusicEvent[]) => void
  groupSongs: Song[]
  toast: ReturnType<typeof useToast>['toast']
  fmt: (iso: string) => string
}) {
  const [createOpen, setCreateOpen] = useState(false)
  const [evName, setEvName] = useState('')
  const [evDate, setEvDate] = useState('')
  const [isCreating, setIsCreating] = useState(false)

  const [deleteTarget, setDeleteTarget] = useState<MusicEvent | null>(null)
  const [isDeleting, setIsDeleting] = useState(false)

  const [managingEvent, setManagingEvent] = useState<MusicEvent | null>(null)

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!evName.trim()) return
    setIsCreating(true)
    try {
      const created = await eventsApi.create(groupId, {
        name: evName.trim(),
        eventDate: evDate || undefined,
      })
      setEvents([created, ...events])
      setCreateOpen(false)
      setEvName('')
      setEvDate('')
      toast({ title: 'Đã tạo sự kiện', description: created.name })
    } catch {
      toast({ title: 'Lỗi', description: 'Tạo sự kiện thất bại', variant: 'destructive' })
    } finally {
      setIsCreating(false)
    }
  }

  const handleDelete = async () => {
    if (!deleteTarget) return
    setIsDeleting(true)
    try {
      await eventsApi.delete(groupId, deleteTarget.id)
      setEvents(events.filter((e) => e.id !== deleteTarget.id))
      toast({ title: 'Đã xóa sự kiện', description: deleteTarget.name })
      setDeleteTarget(null)
    } catch {
      toast({ title: 'Lỗi', description: 'Xóa sự kiện thất bại', variant: 'destructive' })
    } finally {
      setIsDeleting(false)
    }
  }

  const refreshEvent = async (eventId: number) => {
    const updated = await eventsApi.get(groupId, eventId)
    setEvents(events.map((e) => (e.id === eventId ? updated : e)))
    if (managingEvent?.id === eventId) setManagingEvent(updated)
  }

  return (
    <>
      <div className="flex items-center justify-between">
        <p className="text-sm text-muted-foreground">
          {events.length === 0 ? 'Chưa có sự kiện nào.' : `${events.length} sự kiện`}
        </p>
        <Button size="sm" onClick={() => { setEvName(''); setEvDate(''); setCreateOpen(true) }}>
          <Plus className="mr-1.5 h-4 w-4" />
          Tạo sự kiện
        </Button>
      </div>

      {events.length > 0 && (
        <div className="space-y-2">
          {events.map((ev) => (
            <div key={ev.id} className="flex items-center justify-between rounded-md border px-4 py-3">
              <div>
                <p className="font-medium">{ev.name}</p>
                <p className="text-xs text-muted-foreground">
                  {ev.eventDate ? fmt(ev.eventDate) : 'Chưa có ngày'} · {ev.songs.length} bài
                </p>
              </div>
              <div className="flex items-center gap-1">
                <Button
                  variant="outline"
                  size="sm"
                  onClick={() => setManagingEvent(ev)}
                >
                  <ChevronRight className="mr-1 h-3.5 w-3.5" />
                  Quản lý bài nhạc
                </Button>
                <Button
                  variant="ghost"
                  size="icon"
                  className="text-destructive hover:text-destructive"
                  onClick={() => setDeleteTarget(ev)}
                >
                  <Trash2 className="h-4 w-4" />
                </Button>
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Create event dialog */}
      <Dialog open={createOpen} onOpenChange={(v) => !isCreating && setCreateOpen(v)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Tạo sự kiện</DialogTitle>
          </DialogHeader>
          <form onSubmit={handleCreate} className="space-y-4 pt-2">
            <div className="space-y-1.5">
              <Label htmlFor="evName">Tên sự kiện <span className="text-destructive">*</span></Label>
              <Input
                id="evName"
                value={evName}
                onChange={(e) => setEvName(e.target.value)}
                placeholder="Lễ Chúa Nhật 12"
                required
                autoFocus
              />
            </div>
            <div className="space-y-1.5">
              <Label htmlFor="evDate">Ngày (tùy chọn)</Label>
              <Input
                id="evDate"
                type="date"
                value={evDate}
                onChange={(e) => setEvDate(e.target.value)}
              />
            </div>
            <DialogFooter>
              <Button type="button" variant="outline" onClick={() => setCreateOpen(false)} disabled={isCreating}>
                Hủy
              </Button>
              <Button type="submit" disabled={isCreating}>
                {isCreating ? 'Đang tạo...' : 'Tạo'}
              </Button>
            </DialogFooter>
          </form>
        </DialogContent>
      </Dialog>

      <ConfirmDialog
        open={!!deleteTarget}
        title="Xóa sự kiện"
        description={`Xóa sự kiện "${deleteTarget?.name}"?`}
        confirmLabel="Xóa"
        onConfirm={handleDelete}
        onCancel={() => setDeleteTarget(null)}
        isLoading={isDeleting}
      />

      {/* Event song management dialog */}
      {managingEvent && (
        <EventManageDialog
          event={managingEvent}
          groupId={groupId}
          groupSongs={groupSongs}
          onClose={() => setManagingEvent(null)}
          onRefresh={() => refreshEvent(managingEvent.id)}
          toast={toast}
        />
      )}
    </>
  )
}

// ── EventManageDialog ──────────────────────────────────────────────────────────

function EventManageDialog({
  event, groupId, groupSongs, onClose, onRefresh, toast,
}: {
  event: MusicEvent
  groupId: number
  groupSongs: Song[]
  onClose: () => void
  onRefresh: () => Promise<void>
  toast: ReturnType<typeof useToast>['toast']
}) {
  const [addingSection, setAddingSection] = useState<string | null>(null)
  const [addingSong, setAddingSong] = useState<Song | null>(null)
  const [songQuery, setSongQuery] = useState('')
  const [showSongList, setShowSongList] = useState(false)
  const [isAdding, setIsAdding] = useState(false)
  const [removingId, setRemovingId] = useState<number | null>(null)
  const songInputRef = useRef<HTMLInputElement>(null)

  // Group songs by section in canonical order
  const bySec: Record<string, EventSong[]> = {}
  for (const s of event.songs) {
    if (!bySec[s.section]) bySec[s.section] = []
    bySec[s.section].push(s)
  }
  for (const list of Object.values(bySec)) {
    list.sort((a, b) => a.position - b.position)
  }
  const sectionKeys = [
    ...SECTION_ORDER.filter((s) => bySec[s]),
    ...Object.keys(bySec).filter((k) => !SECTION_ORDER.includes(k)),
  ]

  const handleAddSong = async () => {
    if (!addingSection || !addingSong) return
    setIsAdding(true)
    try {
      await eventsApi.addSong(groupId, event.id, { songId: addingSong.id, section: addingSection })
      await onRefresh()
      setAddingSection(null)
      setAddingSong(null)
    } catch {
      toast({ title: 'Lỗi', description: 'Thêm bài thất bại', variant: 'destructive' })
    } finally {
      setIsAdding(false)
    }
  }

  const handleRemoveSong = async (es: EventSong) => {
    setRemovingId(es.id)
    try {
      await eventsApi.removeSong(groupId, event.id, es.id)
      await onRefresh()
    } catch {
      toast({ title: 'Lỗi', description: 'Xóa bài thất bại', variant: 'destructive' })
    } finally {
      setRemovingId(null)
    }
  }

  const sectionsToShow = [...new Set([...SECTION_ORDER, ...Object.keys(bySec)])]

  return (
    <Dialog open onOpenChange={(v) => !v && onClose()}>
      <DialogContent className="max-w-2xl">
        <DialogHeader>
          <DialogTitle>{event.name} — Danh sách bài nhạc</DialogTitle>
        </DialogHeader>

        <div className="max-h-[60vh] overflow-y-auto space-y-4 pr-1">
          {event.songs.length === 0 && (
            <p className="py-4 text-center text-sm text-muted-foreground">
              Chưa có bài nhạc. Thêm bài bên dưới.
            </p>
          )}

          {sectionKeys.map((section) => (
            <div key={section}>
              <h3 className="mb-2 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
                {section}
              </h3>
              {(bySec[section] ?? []).map((es, idx) => (
                <div
                  key={es.id}
                  className="mb-1 flex items-center justify-between rounded border px-3 py-2"
                >
                  <div className="flex items-center gap-3">
                    <span className="flex h-5 w-5 items-center justify-center rounded-full bg-primary/10 text-xs font-bold text-primary">
                      {idx + 1}
                    </span>
                    <div>
                      <p className="text-sm font-medium">{es.songTitle}</p>
                      {es.songComposer && (
                        <p className="text-xs text-muted-foreground">{es.songComposer}</p>
                      )}
                    </div>
                  </div>
                  <Button
                    variant="ghost"
                    size="icon"
                    className="text-destructive hover:text-destructive"
                    disabled={removingId === es.id}
                    onClick={() => handleRemoveSong(es)}
                  >
                    <Trash2 className="h-4 w-4" />
                  </Button>
                </div>
              ))}
            </div>
          ))}
        </div>

        {/* Add song form */}
        <div className="border-t pt-4 space-y-3">
          <p className="text-sm font-medium">Thêm bài nhạc</p>
          {groupSongs.length === 0 ? (
            <p className="text-xs text-muted-foreground">
              Thư viện nhóm chưa có bài nào. Hãy thêm bài vào nhóm ở tab Bài nhạc trước.
            </p>
          ) : (
            <div className="space-y-2">
              <div className="flex gap-2">
                <select
                  className="flex h-9 rounded-md border bg-background px-3 py-1 text-sm shadow-sm"
                  value={addingSection ?? ''}
                  onChange={(e) => setAddingSection(e.target.value || null)}
                >
                  <option value="">Chọn phần lễ...</option>
                  {sectionsToShow.map((s) => (
                    <option key={s} value={s}>{s}</option>
                  ))}
                </select>
                <Button
                  onClick={handleAddSong}
                  disabled={!addingSection || !addingSong || isAdding}
                  size="sm"
                >
                  {isAdding ? '...' : 'Thêm'}
                </Button>
              </div>

              {/* Song search combobox */}
              <div className="relative">
                <div className="relative">
                  <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-muted-foreground" />
                  <Input
                    ref={songInputRef}
                    className="pl-9 pr-8"
                    placeholder="Tìm bài hát trong thư viện nhóm..."
                    value={addingSong ? addingSong.title : songQuery}
                    onChange={(e) => {
                      setSongQuery(e.target.value)
                      setAddingSong(null)
                      setShowSongList(true)
                    }}
                    onFocus={() => setShowSongList(true)}
                    onBlur={() => setTimeout(() => setShowSongList(false), 150)}
                  />
                  {(addingSong || songQuery) && (
                    <button
                      className="absolute right-2.5 top-1/2 -translate-y-1/2 text-muted-foreground hover:text-foreground"
                      onMouseDown={(e) => e.preventDefault()}
                      onClick={() => { setAddingSong(null); setSongQuery(''); songInputRef.current?.focus() }}
                    >
                      <X className="h-3.5 w-3.5" />
                    </button>
                  )}
                </div>

                {showSongList && (
                  <div className="absolute z-50 mt-1 max-h-48 w-full overflow-y-auto rounded-md border bg-background shadow-md">
                    {(() => {
                      const q = songQuery.toLowerCase()
                      const filtered = groupSongs.filter((s) =>
                        !q ||
                        s.title.toLowerCase().includes(q) ||
                        (s.composer?.toLowerCase().includes(q) ?? false),
                      )
                      return filtered.length > 0 ? filtered.map((s) => (
                        <div
                          key={s.id}
                          className={cn(
                            'flex cursor-pointer items-center justify-between px-3 py-2 text-sm hover:bg-muted/50',
                            addingSong?.id === s.id && 'bg-muted',
                          )}
                          onMouseDown={(e) => e.preventDefault()}
                          onClick={() => { setAddingSong(s); setSongQuery(''); setShowSongList(false) }}
                        >
                          <div className="min-w-0">
                            <p className="truncate font-medium">{s.title}</p>
                            {(s.composer || s.keySig) && (
                              <p className="truncate text-xs text-muted-foreground">
                                {[s.composer, s.keySig].filter(Boolean).join(' · ')}
                              </p>
                            )}
                          </div>
                          {addingSong?.id === s.id && <Check className="ml-2 h-4 w-4 shrink-0 text-primary" />}
                        </div>
                      )) : (
                        <p className="px-3 py-2 text-sm text-muted-foreground">Không tìm thấy bài nào.</p>
                      )
                    })()}
                  </div>
                )}
              </div>

              {addingSong && (
                <p className="text-xs text-muted-foreground">
                  Đã chọn: <span className="font-medium text-foreground">{addingSong.title}</span>
                </p>
              )}
            </div>
          )}
        </div>

        <DialogFooter>
          <Button variant="outline" onClick={onClose}>Đóng</Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  )
}

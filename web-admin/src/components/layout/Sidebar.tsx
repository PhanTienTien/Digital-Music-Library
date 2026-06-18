import { Link, useLocation } from 'react-router-dom'
import { Music, LayoutDashboard, LogOut, Users, UsersRound } from 'lucide-react'
import { cn } from '@/lib/utils'
import { useAuth } from '@/hooks/useAuth'
import { Button } from '@/components/ui/button'
import { Separator } from '@/components/ui/separator'

const navItems = [
  { to: '/', label: 'Dashboard', icon: LayoutDashboard },
  { to: '/songs', label: 'Bài nhạc', icon: Music },
]

const adminNavItems = [
  { to: '/users', label: 'Thành viên', icon: Users },
  { to: '/groups', label: 'Nhóm', icon: UsersRound },
]

export function Sidebar() {
  const { pathname } = useLocation()
  const { user, logout } = useAuth()

  const allItems = user?.role === 'ADMIN' ? [...navItems, ...adminNavItems] : navItems

  return (
    <aside className="flex h-screen w-60 flex-col border-r bg-card">
      <div className="p-5">
        <h1 className="text-lg font-bold leading-tight">
          🎵 Music Library
          <span className="block text-xs font-normal text-muted-foreground">Admin Panel</span>
        </h1>
      </div>

      <Separator />

      <nav className="flex-1 space-y-1 p-3">
        {allItems.map(({ to, label, icon: Icon }) => (
          <Link
            key={to}
            to={to}
            className={cn(
              'flex items-center gap-3 rounded-md px-3 py-2 text-sm font-medium transition-colors',
              pathname === to || (to !== '/' && pathname.startsWith(to + '/'))
                ? 'bg-primary text-primary-foreground'
                : 'text-muted-foreground hover:bg-accent hover:text-accent-foreground'
            )}
          >
            <Icon className="h-4 w-4" />
            {label}
          </Link>
        ))}
      </nav>

      <Separator />

      <div className="p-3">
        <p className="mb-2 truncate px-3 text-xs text-muted-foreground">{user?.email ?? user?.username}</p>
        <Button variant="ghost" size="sm" className="w-full justify-start gap-3" onClick={logout}>
          <LogOut className="h-4 w-4" />
          Đăng xuất
        </Button>
      </div>
    </aside>
  )
}

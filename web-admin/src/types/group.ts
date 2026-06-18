export type GroupRole = 'ADMIN' | 'MEMBER'

export interface Group {
  id: number
  name: string
  inviteCode: string
  createdById: number | null
  createdByName: string | null
  createdAt: string
  memberCount: number
  myRole: GroupRole | null
}

export interface GroupMember {
  userId: number
  fullName: string | null
  email: string | null
  username: string | null
  groupRole: GroupRole
  joinedAt: string
}

export interface CreateGroupRequest {
  name: string
}

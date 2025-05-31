export type TeamStatus = 'forming' | 'active' | 'paused' | 'dissolved'

export interface Team {
  id: string
  name: string
  mandate?: string
  avatar?: string
  status: TeamStatus
  formed_date: string
  dissolved_date?: string
  created_at?: string
  updated_at?: string
}

export interface TeamMembership {
  id: string
  team_id: string
  craftsperson_id: string
  team_role?: string
  allocation: number
  joined_date: string
  left_date?: string
  created_at?: string
  updated_at?: string
}

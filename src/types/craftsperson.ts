export type CraftspersonStatus = 'available' | 'assigned' | 'open' | 'leave'

export interface Craftsperson {
  id: string
  name: string
  surname: string
  email: string
  title: string
  status: CraftspersonStatus
  skills: string[]
  active: boolean
  current_project_count: number
  total_projects_completed: number
  assigned_until?: string
  created_at?: string
  updated_at?: string
}

export type CraftspersonRole = 'citizen' | 'resident' | 'visitor'

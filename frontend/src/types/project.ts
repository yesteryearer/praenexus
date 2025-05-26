export type ProjectStatus = 'planning' | 'in_progress' | 'completed' | 'on_hold' | 'cancelled'
export type ProjectPriority = 'low' | 'medium' | 'high' | 'critical'

export interface Project {
  id: string
  client_id: string
  team_id?: string
  client: string
  team?: string
  start_date: string
  end_date?: string
  active: boolean
  name: string
  description?: string
  budget?: number
  actual_cost?: number
  progress_percentage: number
  status: ProjectStatus
  priority: ProjectPriority
  created_at?: string
  updated_at?: string
  completed_at?: string
  days_overdue: number
}

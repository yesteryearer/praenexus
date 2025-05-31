export type ProjectStatus = 'primed' | 'active' | 'paused' | 'completed' | 'abandoned'
export type ProjectPriority = 'low' | 'medium' | 'high' | 'critical'
export type ProjectHealth = 'thriving' | 'healthy' | 'struggling'
export type ProjectTemporality = 'finite' | 'perpetual'

export interface Project {
  id: string
  name: string
  description?: string
  client_id: string
  project_temporality: ProjectTemporality
  required_total_allocation: number
  start_date: string
  end_date?: string
  completed_at?: string
  status: ProjectStatus
  priority: ProjectPriority
  health: ProjectHealth
  created_at?: string
  updated_at?: string
  // Display fields (populated from joins)
  client?: string
  team?: string
  current_allocation?: number
  craftspeople_count?: number
}

export interface ProjectAllocation {
  id: string
  project_id: string
  craftsperson_id: string
  allocation: number
  project_role?: string
  start_date: string
  end_date?: string
  created_at?: string
  updated_at?: string
}

export interface ProjectTeam {
  id: string
  project_id: string
  team_id: string
  total_allocation: number
  assigned_date: string
  unassigned_date?: string
  created_at?: string
  updated_at?: string
}
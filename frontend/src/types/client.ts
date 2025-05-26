export interface Client {
  id: string
  name: string
  created_at?: string
  updated_at?: string
  total_projects: number
  active_projects: number
  completed_projects: number
  total_revenue: number
}

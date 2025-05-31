export type CraftspersonStatus = 'available' | 'assigned' | 'onboarding' | 'leave'

export type EmploymentType = 'intern' | 'full_time' | 'part_time' | 'outsourced' | 'resigned'

export interface Craftsperson {
  id: string
  user_id?: string
  email: string
  name: string
  surname: string
  avatar?: string
  title?: string
  employment_type?: EmploymentType
  status: CraftspersonStatus
  hire_date: string
  unavailable_until?: string
  resignation_date?: string
  created_at?: string
  updated_at?: string
}
export type ClientStatus = 'prospect' | 'active' | 'paused' | 'churned'

export interface Client {
  id: string
  name: string
  primary_email?: string
  primary_contact_person?: string
  industry?: string
  status: ClientStatus
  engaged_date?: string
  churned_date?: string
  avatar?: string
  created_at?: string
  updated_at?: string
}
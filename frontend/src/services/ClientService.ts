import type { Client } from '@/types/client'
import { DatabaseApi } from '@/integration/api/DatabaseApi'

export class ClientService {
  constructor(private readonly api: DatabaseApi) {}

  async getAllClients(): Promise<Client[]> {
    const query = `
      SELECT
        c.*,
        COUNT(DISTINCT p.id) as total_projects,
        COUNT(DISTINCT p.id) FILTER (WHERE p.status = 'active') as active_projects,
        COUNT(DISTINCT p.id) FILTER (WHERE p.status = 'completed') as completed_projects
      FROM clients c
      LEFT JOIN projects p ON c.id = p.client_id
      GROUP BY c.id
      ORDER BY c.created_at DESC
    `
    const result = await this.api.query<Client & {
      total_projects: string | number;
      active_projects: string | number;
      completed_projects: string | number;
    }>(query)

    return result.rows.map((row) => ({
      ...row,
      total_projects: Number(row.total_projects),
      active_projects: Number(row.active_projects),
      completed_projects: Number(row.completed_projects),
    }))
  }

  async addClient(
    client: Omit<Client, 'id' | 'created_at' | 'updated_at'>
  ): Promise<Client> {
    const now = new Date().toISOString()
    const query = `
      INSERT INTO clients (
        name,
        primary_email,
        primary_contact_person,
        industry,
        status,
        engaged_date,
        avatar,
        created_at,
        updated_at
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
      RETURNING *
    `
    const values = [
      client.name,
      client.primary_email || null,
      client.primary_contact_person || null,
      client.industry || null,
      client.status,
      client.engaged_date || null,
      client.avatar || null,
      now,
      now
    ]

    const result = await this.api.query<Client>(query, values)
    return result.rows[0]
  }

  async updateClient(id: string, client: Partial<Client>): Promise<Client> {
    const fields = []
    const values = []
    let paramCount = 1

    if (client.name !== undefined) {
      fields.push(`name = $${paramCount++}`)
      values.push(client.name)
    }
    if (client.primary_email !== undefined) {
      fields.push(`primary_email = $${paramCount++}`)
      values.push(client.primary_email)
    }
    if (client.primary_contact_person !== undefined) {
      fields.push(`primary_contact_person = $${paramCount++}`)
      values.push(client.primary_contact_person)
    }
    if (client.industry !== undefined) {
      fields.push(`industry = $${paramCount++}`)
      values.push(client.industry)
    }
    if (client.status !== undefined) {
      fields.push(`status = $${paramCount++}`)
      values.push(client.status)
    }
    if (client.engaged_date !== undefined) {
      fields.push(`engaged_date = $${paramCount++}`)
      values.push(client.engaged_date)
    }
    if (client.churned_date !== undefined) {
      fields.push(`churned_date = $${paramCount++}`)
      values.push(client.churned_date)
    }
    if (client.avatar !== undefined) {
      fields.push(`avatar = $${paramCount++}`)
      values.push(client.avatar)
    }

    fields.push(`updated_at = $${paramCount++}`)
    values.push(new Date().toISOString())

    values.push(id)

    const query = `
      UPDATE clients
      SET ${fields.join(', ')}
      WHERE id = $${paramCount}
      RETURNING *
    `

    const result = await this.api.query<Client>(query, values)
    return result.rows[0]
  }

  async deleteClient(id: string): Promise<void> {
    await this.api.query('DELETE FROM clients WHERE id = $1', [id])
  }

  async getClientProjects(clientId: string): Promise<any[]> {
    const query = `
      SELECT p.*
      FROM projects p
      WHERE p.client_id = $1
      ORDER BY p.created_at DESC
    `
    const result = await this.api.query(query, [clientId])
    return result.rows
  }
}

// Mock test
const mockApi = {
  query: async <T>(query: string, values?: unknown[]): Promise<{ rows: T[] }> => {
    console.log('Mock query:', query, values)
    return { rows: [] as T[] }
  },
}

const service = new ClientService(mockApi as DatabaseApi)
service.getAllClients().then((result) => console.log('Mock test passed:', result))
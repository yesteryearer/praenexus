import type { Craftsperson } from '@/types/craftsperson'
import { DatabaseApi } from '@/integration/api/DatabaseApi'

export class CraftspersonService {
  constructor(private readonly api: DatabaseApi) {}

  async getAllCraftspeople(): Promise<Craftsperson[]> {
    const result = await this.api.query<Craftsperson>(
      'SELECT * FROM employees ORDER BY created_at DESC',
    )
    return result.rows
  }

  async addCraftsperson(
    craftsperson: Omit<Craftsperson, 'id' | 'created_at' | 'updated_at'>,
  ): Promise<Craftsperson> {
    const now = new Date().toISOString()
    const query = `
      INSERT INTO employees (
        name, surname, email, title, status, skills,
        active, current_project_count, total_projects_completed, assigned_until,
        created_at, updated_at
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
      RETURNING *
    `
    const values = [
      craftsperson.name,
      craftsperson.surname,
      craftsperson.email,
      craftsperson.title,
      craftsperson.status,
      craftsperson.skills,
      craftsperson.active,
      craftsperson.current_project_count,
      craftsperson.total_projects_completed,
      craftsperson.assigned_until || null,
      now,
      now,
    ]

    const result = await this.api.query<Craftsperson>(query, values)
    return result.rows[0]
  }

  async updateCraftsperson(id: string, craftsperson: Partial<Craftsperson>): Promise<Craftsperson> {
    const fields = []
    const values = []
    let paramCount = 1

    if (craftsperson.name !== undefined) {
      fields.push(`name = $${paramCount++}`)
      values.push(craftsperson.name)
    }
    if (craftsperson.surname !== undefined) {
      fields.push(`surname = $${paramCount++}`)
      values.push(craftsperson.surname)
    }
    if (craftsperson.email !== undefined) {
      fields.push(`email = $${paramCount++}`)
      values.push(craftsperson.email)
    }
    if (craftsperson.title !== undefined) {
      fields.push(`title = $${paramCount++}`)
      values.push(craftsperson.title)
    }
    if (craftsperson.status !== undefined) {
      fields.push(`status = $${paramCount++}`)
      values.push(craftsperson.status)
    }
    if (craftsperson.skills !== undefined) {
      fields.push(`skills = $${paramCount++}`)
      values.push(craftsperson.skills)
    }
    if (craftsperson.active !== undefined) {
      fields.push(`active = $${paramCount++}`)
      values.push(craftsperson.active)
    }
    if (craftsperson.current_project_count !== undefined) {
      fields.push(`current_project_count = $${paramCount++}`)
      values.push(craftsperson.current_project_count)
    }
    if (craftsperson.total_projects_completed !== undefined) {
      fields.push(`total_projects_completed = $${paramCount++}`)
      values.push(craftsperson.total_projects_completed)
    }
    if (craftsperson.assigned_until !== undefined) {
      fields.push(`assigned_until = $${paramCount++}`)
      values.push(craftsperson.assigned_until || null)
    }

    fields.push(`updated_at = $${paramCount++}`)
    values.push(new Date().toISOString())

    values.push(id)

    const query = `
      UPDATE employees
      SET ${fields.join(', ')}
      WHERE id = $${paramCount}
      RETURNING *
    `

    const result = await this.api.query<Craftsperson>(query, values)
    return result.rows[0]
  }

  async deleteCraftsperson(id: string): Promise<void> {
    await this.api.query('DELETE FROM employees WHERE id = $1', [id])
  }
}

const mockApi = {
  query: async <T>(query: string, values?: unknown[]): Promise<{ rows: T[] }> => {
    console.log('Mock query:', query, values)
    return { rows: [] as T[] }
  },
}

const service = new CraftspersonService(mockApi as DatabaseApi)
service.getAllCraftspeople().then((result) => console.log('Mock test passed:', result))

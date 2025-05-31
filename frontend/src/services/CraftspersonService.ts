import type { Craftsperson } from '@/types/craftsperson'
import { DatabaseApi } from '@/integration/api/DatabaseApi'

export class CraftspersonService {
  constructor(private readonly api: DatabaseApi) {}

  async getAllCraftspeople(): Promise<Craftsperson[]> {
    const result = await this.api.query<Craftsperson>(
      'SELECT * FROM craftspeople ORDER BY created_at DESC',
    )
    return result.rows
  }

  async addCraftsperson(
    craftsperson: Omit<Craftsperson, 'id' | 'created_at' | 'updated_at'>,
  ): Promise<Craftsperson> {
    const now = new Date().toISOString()
    const query = `
      INSERT INTO craftspeople (
        user_id, email, name, surname, avatar, title, employment_type,
        status, hire_date, unavailable_until, resignation_date,
        created_at, updated_at
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13)
      RETURNING *
    `
    const values = [
      craftsperson.user_id || null,
      craftsperson.email,
      craftsperson.name,
      craftsperson.surname,
      craftsperson.avatar || null,
      craftsperson.title || null,
      craftsperson.employment_type || null,
      craftsperson.status,
      craftsperson.hire_date,
      craftsperson.unavailable_until || null,
      craftsperson.resignation_date || null,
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

    if (craftsperson.user_id !== undefined) {
      fields.push(`user_id = $${paramCount++}`)
      values.push(craftsperson.user_id)
    }
    if (craftsperson.email !== undefined) {
      fields.push(`email = $${paramCount++}`)
      values.push(craftsperson.email)
    }
    if (craftsperson.name !== undefined) {
      fields.push(`name = $${paramCount++}`)
      values.push(craftsperson.name)
    }
    if (craftsperson.surname !== undefined) {
      fields.push(`surname = $${paramCount++}`)
      values.push(craftsperson.surname)
    }
    if (craftsperson.avatar !== undefined) {
      fields.push(`avatar = $${paramCount++}`)
      values.push(craftsperson.avatar)
    }
    if (craftsperson.title !== undefined) {
      fields.push(`title = $${paramCount++}`)
      values.push(craftsperson.title)
    }
    if (craftsperson.employment_type !== undefined) {
      fields.push(`employment_type = $${paramCount++}`)
      values.push(craftsperson.employment_type)
    }
    if (craftsperson.status !== undefined) {
      fields.push(`status = $${paramCount++}`)
      values.push(craftsperson.status)
    }
    if (craftsperson.hire_date !== undefined) {
      fields.push(`hire_date = $${paramCount++}`)
      values.push(craftsperson.hire_date)
    }
    if (craftsperson.unavailable_until !== undefined) {
      fields.push(`unavailable_until = $${paramCount++}`)
      values.push(craftsperson.unavailable_until || null)
    }
    if (craftsperson.resignation_date !== undefined) {
      fields.push(`resignation_date = $${paramCount++}`)
      values.push(craftsperson.resignation_date || null)
    }

    fields.push(`updated_at = $${paramCount++}`)
    values.push(new Date().toISOString())

    values.push(id)

    const query = `
      UPDATE craftspeople
      SET ${fields.join(', ')}
      WHERE id = $${paramCount}
      RETURNING *
    `

    const result = await this.api.query<Craftsperson>(query, values)
    return result.rows[0]
  }

  async deleteCraftsperson(id: string): Promise<void> {
    await this.api.query('DELETE FROM craftspeople WHERE id = $1', [id])
  }
}

// Mock test
const mockApi = {
  query: async <T>(query: string, values?: unknown[]): Promise<{ rows: T[] }> => {
    console.log('Mock query:', query, values)
    return { rows: [] as T[] }
  },
}

const service = new CraftspersonService(mockApi as DatabaseApi)
service.getAllCraftspeople().then((result) => console.log('Mock test passed:', result))
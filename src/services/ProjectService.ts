import type { Project } from '@/types/project'
import { DatabaseApi } from '@/integration/api/DatabaseApi'

export class ProjectService {
  constructor(private readonly api: DatabaseApi) {}

  async getAllProjects(): Promise<Project[]> {
    const query = `
      SELECT
        p.*,
        c.name as client_name,
        t.name as team_name
      FROM projects p
      LEFT JOIN clients c ON p.client_id = c.id
      LEFT JOIN teams t ON p.team_id = t.id
      ORDER BY p.created_at DESC
    `
    const result = await this.api.query<Project>(query)
    return result.rows.map((row) => ({
      ...row,
      client: row.client_name,
      team: row.team_name,
    }))
  }

  async addProject(
    project: Omit<
      Project,
      'id' | 'created_at' | 'updated_at' | 'completed_at' | 'days_overdue' | 'progress_percentage'
    >,
  ): Promise<Project> {
    const now = new Date().toISOString()
    const query = `
      WITH client_id AS (
        SELECT id FROM clients WHERE name = $1
      ),
      team_id AS (
        SELECT id FROM teams WHERE name = $2
      )
      INSERT INTO projects (
        client_id,
        team_id,
        start_date,
        end_date,
        active,
        name,
        description,
        budget,
        actual_cost,
        progress_percentage,
        status,
        priority,
        created_at,
        updated_at,
        days_overdue
      )
      SELECT
        (SELECT id FROM client_id),
        (SELECT id FROM team_id),
        $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15
      RETURNING *,
        (SELECT name FROM clients WHERE id = client_id) as client_name,
        (SELECT name FROM teams WHERE id = team_id) as team_name
    `
    const values = [
      project.client,
      project.team,
      project.start_date,
      project.end_date || null,
      project.active,
      project.name,
      project.description || null,
      project.budget || null,
      project.actual_cost || null,
      0,
      project.status,
      project.priority,
      now,
      now,
      0,
    ]

    const result = await this.api.query<Project>(query, values)
    const row = result.rows[0]
    return {
      ...row,
      client: row.client_name,
      team: row.team_name,
    }
  }

  async updateProject(id: string, project: Partial<Project>): Promise<Project> {
    const fields = []
    const values = []
    let paramCount = 1

    if (project.client !== undefined) {
      fields.push(`client_id = (SELECT id FROM clients WHERE name = $${paramCount++})`)
      values.push(project.client)
    }
    if (project.team !== undefined) {
      fields.push(`team_id = (SELECT id FROM teams WHERE name = $${paramCount++})`)
      values.push(project.team)
    }
    if (project.start_date !== undefined) {
      fields.push(`start_date = $${paramCount++}`)
      values.push(project.start_date)
    }
    if (project.end_date !== undefined) {
      fields.push(`end_date = $${paramCount++}`)
      values.push(project.end_date || null)
    }
    if (project.active !== undefined) {
      fields.push(`active = $${paramCount++}`)
      values.push(project.active)
    }
    if (project.name !== undefined) {
      fields.push(`name = $${paramCount++}`)
      values.push(project.name)
    }
    if (project.description !== undefined) {
      fields.push(`description = $${paramCount++}`)
      values.push(project.description || null)
    }
    if (project.budget !== undefined) {
      fields.push(`budget = $${paramCount++}`)
      values.push(project.budget || null)
    }
    if (project.actual_cost !== undefined) {
      fields.push(`actual_cost = $${paramCount++}`)
      values.push(project.actual_cost || null)
    }
    if (project.progress_percentage !== undefined) {
      fields.push(`progress_percentage = $${paramCount++}`)
      values.push(project.progress_percentage)
    }
    if (project.status !== undefined) {
      fields.push(`status = $${paramCount++}`)
      values.push(project.status)
    }
    if (project.priority !== undefined) {
      fields.push(`priority = $${paramCount++}`)
      values.push(project.priority)
    }
    if (project.completed_at !== undefined) {
      fields.push(`completed_at = $${paramCount++}`)
      values.push(project.completed_at || null)
    }
    if (project.days_overdue !== undefined) {
      fields.push(`days_overdue = $${paramCount++}`)
      values.push(project.days_overdue)
    }

    fields.push(`updated_at = $${paramCount++}`)
    values.push(new Date().toISOString())

    values.push(id)

    const query = `
      UPDATE projects
      SET ${fields.join(', ')}
      WHERE id = $${paramCount}
      RETURNING *,
        (SELECT name FROM clients WHERE id = client_id) as client_name,
        (SELECT name FROM teams WHERE id = team_id) as team_name
    `

    const result = await this.api.query<Project>(query, values)
    const row = result.rows[0]
    return {
      ...row,
      client: row.client_name,
      team: row.team_name,
    }
  }

  async deleteProject(id: string): Promise<void> {
    await this.api.query('DELETE FROM projects WHERE id = $1', [id])
  }
}

import type { Project, ProjectAllocation } from '@/types/project'
import { DatabaseApi } from '@/integration/api/DatabaseApi'

export class ProjectService {
  constructor(private readonly api: DatabaseApi) {}

  // NOTE: UI currently displays single active team per project, but schema supports multiple teams via project_teams junction table
  async getAllProjects(): Promise<Project[]> {
    const query = `
      SELECT
        p.*,
        c.name as client_name,
        t.name as team_name,
        COUNT(DISTINCT pa.craftsperson_id) as craftspeople_count,
        COALESCE(SUM(pa.allocation), 0) as current_allocation
      FROM projects p
      LEFT JOIN clients c ON p.client_id = c.id
      LEFT JOIN project_teams pt ON p.id = pt.project_id AND pt.unassigned_date IS NULL
      LEFT JOIN teams t ON pt.team_id = t.id
      LEFT JOIN project_allocations pa ON p.id = pa.project_id AND pa.end_date IS NULL
      GROUP BY p.id, c.name, t.name
      ORDER BY p.created_at DESC
    `
    const result = await this.api.query<
      Project & {
        client_name: string
        team_name?: string
        craftspeople_count: number
        current_allocation: number
      }
    >(query)

    return result.rows.map((row) => ({
      ...row,
      client: row.client_name,
      team: row.team_name,
      current_allocation: Number(row.current_allocation),
      craftspeople_count: Number(row.craftspeople_count),
    }))
  }

  async addProject(
    project: Omit<Project, 'id' | 'created_at' | 'updated_at' | 'health'> & {
      client_id: string
      team_id?: string
    },
  ): Promise<Project> {
    const now = new Date().toISOString()
    const query = `
      INSERT INTO projects (
        name,
        description,
        client_id,
        project_temporality,
        required_total_allocation,
        start_date,
        end_date,
        status,
        priority,
        health,
        created_at,
        updated_at
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12)
      RETURNING *
    `
    const values = [
      project.name,
      project.description || null,
      project.client_id,
      project.project_temporality,
      project.required_total_allocation,
      project.start_date,
      project.end_date || null,
      project.status,
      project.priority,
      'healthy',
      now,
      now,
    ]

    const result = await this.api.query<Project>(query, values)
    const newProject = result.rows[0]

    if (project.team_id) {
      await this.assignTeamToProject(newProject.id, project.team_id)
    }

    return newProject
  }

  async updateProject(id: string, project: Partial<Project>): Promise<Project> {
    const fields = []
    const values = []
    let paramCount = 1

    if (project.name !== undefined) {
      fields.push(`name = $${paramCount++}`)
      values.push(project.name)
    }
    if (project.description !== undefined) {
      fields.push(`description = $${paramCount++}`)
      values.push(project.description)
    }
    if (project.project_temporality !== undefined) {
      fields.push(`project_temporality = $${paramCount++}`)
      values.push(project.project_temporality)
    }
    if (project.required_total_allocation !== undefined) {
      fields.push(`required_total_allocation = $${paramCount++}`)
      values.push(project.required_total_allocation)
    }
    if (project.start_date !== undefined) {
      fields.push(`start_date = $${paramCount++}`)
      values.push(project.start_date)
    }
    if (project.end_date !== undefined) {
      fields.push(`end_date = $${paramCount++}`)
      values.push(project.end_date)
    }
    if (project.status !== undefined) {
      fields.push(`status = $${paramCount++}`)
      values.push(project.status)

      if (project.status === 'completed') {
        fields.push(`completed_at = $${paramCount++}`)
        values.push(new Date().toISOString())
      }
    }
    if (project.priority !== undefined) {
      fields.push(`priority = $${paramCount++}`)
      values.push(project.priority)
    }
    if (project.health !== undefined) {
      fields.push(`health = $${paramCount++}`)
      values.push(project.health)
    }

    if (project.team !== undefined) {
      const currentTeamQuery = `
        SELECT team_id FROM project_teams
        WHERE project_id = $1 AND unassigned_date IS NULL
      `
      const currentTeamResult = await this.api.query<{ team_id: string }>(currentTeamQuery, [id])

      if (currentTeamResult.rows.length > 0) {
        await this.unassignTeamFromProject(id, currentTeamResult.rows[0].team_id)
      }

      if (project.team) {
        const teamQuery = `SELECT id FROM teams WHERE name = $1`
        const teamResult = await this.api.query<{ id: string }>(teamQuery, [project.team])
        if (teamResult.rows.length > 0) {
          await this.assignTeamToProject(id, teamResult.rows[0].id)
        }
      }
    }

    fields.push(`updated_at = $${paramCount++}`)
    values.push(new Date().toISOString())

    values.push(id)

    const query = `
      UPDATE projects
      SET ${fields.join(', ')}
      WHERE id = $${paramCount}
      RETURNING *
    `

    const result = await this.api.query<Project>(query, values)
    return result.rows[0]
  }

  async deleteProject(id: string): Promise<void> {
    await this.api.query('DELETE FROM project_allocations WHERE project_id = $1', [id])
    await this.api.query('DELETE FROM project_teams WHERE project_id = $1', [id])
    await this.api.query('DELETE FROM projects WHERE id = $1', [id])
  }

  async assignTeamToProject(
    projectId: string,
    teamId: string,
    allocation: number = 1.0,
  ): Promise<void> {
    const query = `
      INSERT INTO project_teams (
        project_id,
        team_id,
        total_allocation,
        assigned_date,
        created_at,
        updated_at
      ) VALUES ($1, $2, $3, CURRENT_DATE, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
    `
    await this.api.query(query, [projectId, teamId, allocation])
  }

  async unassignTeamFromProject(projectId: string, teamId: string): Promise<void> {
    const query = `
      UPDATE project_teams
      SET unassigned_date = CURRENT_DATE
      WHERE project_id = $1 AND team_id = $2 AND unassigned_date IS NULL
    `
    await this.api.query(query, [projectId, teamId])
  }

  async getProjectAllocations(projectId: string): Promise<ProjectAllocation[]> {
    const query = `
      SELECT pa.*
      FROM project_allocations pa
      WHERE pa.project_id = $1 AND pa.end_date IS NULL
      ORDER BY pa.start_date DESC
    `
    const result = await this.api.query<ProjectAllocation>(query, [projectId])
    return result.rows
  }

  async addProjectAllocation(
    projectId: string,
    craftspersonId: string,
    allocation: number,
    role?: string,
  ): Promise<void> {
    const query = `
      INSERT INTO project_allocations (
        project_id,
        craftsperson_id,
        allocation,
        project_role,
        start_date,
        created_at,
        updated_at
      ) VALUES ($1, $2, $3, $4, CURRENT_DATE, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
    `
    await this.api.query(query, [projectId, craftspersonId, allocation, role || null])
  }

  async removeProjectAllocation(projectId: string, craftspersonId: string): Promise<void> {
    const query = `
      UPDATE project_allocations
      SET end_date = CURRENT_DATE
      WHERE project_id = $1 AND craftsperson_id = $2 AND end_date IS NULL
    `
    await this.api.query(query, [projectId, craftspersonId])
  }
}

// Mock test
const mockApi = {
  query: async <T>(query: string, values?: unknown[]): Promise<{ rows: T[] }> => {
    console.log('Mock query:', query, values)
    return { rows: [] as T[] }
  },
}

const service = new ProjectService(mockApi as DatabaseApi)
service.getAllProjects().then((result) => console.log('Mock test passed:', result))

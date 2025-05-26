import type { Team } from '@/types/team'
import { DatabaseApi } from '@/integration/api/DatabaseApi'

export class TeamsService {
  constructor(private readonly api: DatabaseApi) {}

  async getAllTeams(): Promise<Team[]> {
    const result = await this.api.query<Team>('SELECT * FROM teams ORDER BY created_at DESC')
    return result.rows
  }

  async addTeam(
    team: Omit<
      Team,
      'id' | 'created_at' | 'updated_at' | 'active_member_count' | 'total_projects_count'
    >,
  ): Promise<Team> {
    const now = new Date().toISOString()
    const query = `
      INSERT INTO teams (
        name,
        created_at,
        updated_at,
        active_member_count,
        total_projects_count
      ) VALUES ($1, $2, $3, $4, $5)
      RETURNING *
    `
    const values = [team.name, now, now, 0, 0]

    const result = await this.api.query<Team>(query, values)
    return result.rows[0]
  }

  async updateTeam(id: string, team: Partial<Team>): Promise<Team> {
    const fields = []
    const values = []
    let paramCount = 1

    if (team.name !== undefined) {
      fields.push(`name = $${paramCount++}`)
      values.push(team.name)
    }
    if (team.active_member_count !== undefined) {
      fields.push(`active_member_count = $${paramCount++}`)
      values.push(team.active_member_count)
    }
    if (team.total_projects_count !== undefined) {
      fields.push(`total_projects_count = $${paramCount++}`)
      values.push(team.total_projects_count)
    }

    fields.push(`updated_at = $${paramCount++}`)
    values.push(new Date().toISOString())

    values.push(id)

    const query = `
      UPDATE teams
      SET ${fields.join(', ')}
      WHERE id = $${paramCount}
      RETURNING *
    `

    const result = await this.api.query<Team>(query, values)
    return result.rows[0]
  }

  async deleteTeam(id: string): Promise<void> {
    await this.api.query('DELETE FROM teams WHERE id = $1', [id])
  }
}

import type { Team } from '@/types/team'
import type { Craftsperson } from '@/types/craftsperson'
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
    const deactivateMembersQuery = `
      UPDATE team_members
      SET is_active = false, left_at = CURRENT_TIMESTAMP
      WHERE team_id = $1 AND is_active = true
    `
    await this.api.query(deactivateMembersQuery, [id])
    await this.api.query('DELETE FROM teams WHERE id = $1', [id])
  }

  async getTeamMembers(teamId: string): Promise<Craftsperson[]> {
    const query = `
      SELECT e.*
      FROM employees e
      JOIN team_members tm ON e.id = tm.employee_id
      WHERE tm.team_id = $1 AND tm.is_active = true
      ORDER BY e.name, e.surname
    `
    const result = await this.api.query<Craftsperson>(query, [teamId])
    return result.rows
  }

  async addTeamMember(teamId: string, employeeId: string): Promise<void> {
    const query = `
      INSERT INTO team_members (
        team_id,
        employee_id,
        joined_at,
        is_active
      ) VALUES ($1, $2, CURRENT_TIMESTAMP, true)
    `
    await this.api.query(query, [teamId, employeeId])

    const updateTeamQuery = `
      UPDATE teams
      SET active_member_count = (
        SELECT COUNT(*)
        FROM team_members
        WHERE team_id = $1 AND is_active = true
      )
      WHERE id = $1
    `
    await this.api.query(updateTeamQuery, [teamId])
  }

  async removeTeamMember(teamId: string, employeeId: string): Promise<void> {
    const query = `
      UPDATE team_members
      SET is_active = false, left_at = CURRENT_TIMESTAMP
      WHERE team_id = $1 AND employee_id = $2 AND is_active = true
    `
    await this.api.query(query, [teamId, employeeId])

    const updateTeamQuery = `
      UPDATE teams
      SET active_member_count = (
        SELECT COUNT(*)
        FROM team_members
        WHERE team_id = $1 AND is_active = true
      )
      WHERE id = $1
    `
    await this.api.query(updateTeamQuery, [teamId])
  }
}

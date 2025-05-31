import type { Team, TeamMembership } from '@/types/team'
import type { Craftsperson } from '@/types/craftsperson'
import { DatabaseApi } from '@/integration/api/DatabaseApi'

export class TeamsService {
  constructor(private readonly api: DatabaseApi) {}

  async getAllTeams(): Promise<Team[]> {
    const query = `
      SELECT t.*,
        COUNT(DISTINCT tm.craftsperson_id) FILTER (WHERE tm.left_date IS NULL) AS active_member_count,
        COUNT(DISTINCT pt.project_id) FILTER (WHERE pt.unassigned_date IS NULL) AS active_project_count
      FROM teams t
      LEFT JOIN team_memberships tm ON t.id = tm.team_id
      LEFT JOIN project_teams pt ON t.id = pt.team_id
      GROUP BY t.id
      ORDER BY t.created_at DESC
    `
    const result = await this.api.query<Team & { active_member_count: number; active_project_count: number }>(query)
    return result.rows
  }

  async addTeam(
    team: Omit<Team, 'id' | 'created_at' | 'updated_at' | 'formed_date' | 'status'>
  ): Promise<Team> {
    const now = new Date().toISOString()
    const today = new Date().toISOString().split('T')[0]
    const query = `
      INSERT INTO teams (
        name,
        mandate,
        avatar,
        status,
        formed_date,
        created_at,
        updated_at
      ) VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING *
    `
    const values = [
      team.name,
      team.mandate || null,
      team.avatar || null,
      'forming',
      today,
      now,
      now
    ]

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
    if (team.mandate !== undefined) {
      fields.push(`mandate = $${paramCount++}`)
      values.push(team.mandate)
    }
    if (team.avatar !== undefined) {
      fields.push(`avatar = $${paramCount++}`)
      values.push(team.avatar)
    }
    if (team.status !== undefined) {
      fields.push(`status = $${paramCount++}`)
      values.push(team.status)
    }
    if (team.dissolved_date !== undefined) {
      fields.push(`dissolved_date = $${paramCount++}`)
      values.push(team.dissolved_date)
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
    // Mark all active memberships as ended
    const endMembershipsQuery = `
      UPDATE team_memberships
      SET left_date = CURRENT_DATE
      WHERE team_id = $1 AND left_date IS NULL
    `
    await this.api.query(endMembershipsQuery, [id])

    // Delete the team
    await this.api.query('DELETE FROM teams WHERE id = $1', [id])
  }

  async getTeamMembers(teamId: string): Promise<Craftsperson[]> {
    const query = `
      SELECT c.*
      FROM craftspeople c
      JOIN team_memberships tm ON c.id = tm.craftsperson_id
      WHERE tm.team_id = $1 AND tm.left_date IS NULL
      ORDER BY c.name, c.surname
    `
    const result = await this.api.query<Craftsperson>(query, [teamId])
    return result.rows
  }

  async getTeamMemberships(teamId: string): Promise<TeamMembership[]> {
    const query = `
      SELECT tm.*
      FROM team_memberships tm
      WHERE tm.team_id = $1 AND tm.left_date IS NULL
      ORDER BY tm.joined_date DESC
    `
    const result = await this.api.query<TeamMembership>(query, [teamId])
    return result.rows
  }

  async addTeamMember(
    teamId: string,
    craftspersonId: string,
    role?: string,
    allocation: number = 1.0
  ): Promise<void> {
    const query = `
      INSERT INTO team_memberships (
        team_id,
        craftsperson_id,
        team_role,
        allocation,
        joined_date,
        created_at,
        updated_at
      ) VALUES ($1, $2, $3, $4, CURRENT_DATE, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
    `
    await this.api.query(query, [teamId, craftspersonId, role || null, allocation])
  }

  async removeTeamMember(teamId: string, craftspersonId: string): Promise<void> {
    const query = `
      UPDATE team_memberships
      SET left_date = CURRENT_DATE
      WHERE team_id = $1 AND craftsperson_id = $2 AND left_date IS NULL
    `
    await this.api.query(query, [teamId, craftspersonId])
  }

  async updateTeamMemberAllocation(
    teamId: string,
    craftspersonId: string,
    allocation: number
  ): Promise<void> {
    const query = `
      UPDATE team_memberships
      SET allocation = $3, updated_at = CURRENT_TIMESTAMP
      WHERE team_id = $1 AND craftsperson_id = $2 AND left_date IS NULL
    `
    await this.api.query(query, [teamId, craftspersonId, allocation])
  }
}

// Mock test
const mockApi = {
  query: async <T>(query: string, values?: unknown[]): Promise<{ rows: T[] }> => {
    console.log('Mock query:', query, values)
    return { rows: [] as T[] }
  },
}

const service = new TeamsService(mockApi as DatabaseApi)
service.getAllTeams().then((result) => console.log('Mock test passed:', result))
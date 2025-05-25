import { Pool } from 'pg'
import type { PoolClient } from 'pg'
import type { PostgresConfig, QueryResult } from './types'

export interface PostgresAdapter {
  connect(): Promise<void>
  disconnect(): Promise<void>
  isConnected(): boolean
  query<T = unknown>(text: string, params?: unknown[]): Promise<QueryResult<T>>
  transaction<T>(callback: (client: PostgresAdapter) => Promise<T>): Promise<T>
}

export class PostgresAdapterImpl implements PostgresAdapter {
  private pool: Pool
  private isConnectedState = false

  constructor(private readonly config: PostgresConfig) {
    this.pool = new Pool({
      host: config.host,
      port: config.port,
      database: config.database,
      user: config.username,
      password: config.password,
      ssl: config.ssl,
      max: config.maxConnections || 20,
    })
  }

  async connect(): Promise<void> {
    try {
      await this.pool.connect()
      this.isConnectedState = true
    } catch (error) {
      console.error('Failed to connect to database:', error)
      throw error
    }
  }

  async disconnect(): Promise<void> {
    try {
      await this.pool.end()
      this.isConnectedState = false
    } catch (error) {
      console.error('Failed to disconnect from database:', error)
      throw error
    }
  }

  isConnected(): boolean {
    return this.isConnectedState
  }

  async query<T = unknown>(text: string, params: unknown[] = []): Promise<QueryResult<T>> {
    try {
      const result = await this.pool.query(text, params)
      return {
        rows: result.rows as T[],
        rowCount: result.rowCount || 0,
      }
    } catch (error) {
      console.error('Database query error:', error)
      throw error
    }
  }

  async transaction<T>(callback: (client: PostgresAdapter) => Promise<T>): Promise<T> {
    const client = await this.pool.connect()
    try {
      await client.query('BEGIN')
      const result = await callback(this)
      await client.query('COMMIT')
      return result
    } catch (error) {
      await client.query('ROLLBACK')
      throw error
    } finally {
      client.release()
    }
  }
}

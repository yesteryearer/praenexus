import { Pool } from 'pg';
import type { PoolClient } from 'pg';
import type { PostgresConfig, PostgresAdapter, QueryResult } from './types';

export class PostgresAdapterImpl implements PostgresAdapter {
  private pool: Pool | null = null;
  private client: PoolClient | null = null;

  constructor(private readonly config: PostgresConfig) {}

  async connect(): Promise<void> {
    if (this.isConnected()) return;

    this.pool = new Pool({
      host: this.config.host,
      port: this.config.port,
      database: this.config.database,
      user: this.config.username,
      password: this.config.password,
      ssl: this.config.ssl,
      max: this.config.maxConnections,
    });

    try {
      this.client = await this.pool.connect();
    } catch (error) {
      throw new Error(`Failed to connect to PostgreSQL: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  async disconnect(): Promise<void> {
    if (this.client) {
      this.client.release();
      this.client = null;
    }
    if (this.pool) {
      await this.pool.end();
      this.pool = null;
    }
  }

  isConnected(): boolean {
    return this.pool !== null && this.client !== null;
  }

  async query<T = unknown>(text: string, params: unknown[] = []): Promise<QueryResult<T>> {
    if (!this.isConnected()) {
      await this.connect();
    }

    try {
      const result = await this.client!.query(text, params);
      return {
        rows: result.rows as T[],
        rowCount: result.rowCount ?? 0,
      };
    } catch (error) {
      throw new Error(`Query execution failed: ${error instanceof Error ? error.message : 'Unknown error'}`);
    }
  }

  async transaction<T>(callback: (client: PostgresAdapter) => Promise<T>): Promise<T> {
    if (!this.isConnected()) {
      await this.connect();
    }

    const client = await this.pool!.connect();
    try {
      await client.query('BEGIN');
      const result = await callback(this);
      await client.query('COMMIT');
      return result;
    } catch (error) {
      await client.query('ROLLBACK');
      throw error;
    } finally {
      client.release();
    }
  }
}
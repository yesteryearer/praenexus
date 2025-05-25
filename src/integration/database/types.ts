export interface PostgresConfig {
  host: string;
  port: number;
  database: string;
  username: string;
  password: string;
  ssl?: boolean;
  maxConnections?: number;
}

export interface QueryResult<T = unknown> {
  rows: T[];
  rowCount: number;
}

export interface PostgresAdapter {
  connect(): Promise<void>;
  disconnect(): Promise<void>;
  isConnected(): boolean;
  query<T = unknown>(text: string, params?: unknown[]): Promise<QueryResult<T>>;
  transaction<T>(callback: (client: PostgresAdapter) => Promise<T>): Promise<T>;
}
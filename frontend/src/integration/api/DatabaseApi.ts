interface QueryResult<T = unknown> {
  rows: T[]
  rowCount: number
  command: string
}

export class DatabaseApi {
  constructor(private readonly baseUrl: string) {}

  async query<T = unknown>(text: string, params: unknown[] = []): Promise<QueryResult<T>> {
    const response = await fetch(`${this.baseUrl}/query`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ text, params }),
    })

    if (!response.ok) {
      throw new Error(`Database query failed: ${response.statusText}`)
    }

    return response.json()
  }

  async checkHealth(): Promise<{ status: string; dbConnected: boolean }> {
    const response = await fetch(`${this.baseUrl}/health`)
    if (!response.ok) {
      throw new Error(`Health check failed: ${response.statusText}`)
    }
    return response.json()
  }
}

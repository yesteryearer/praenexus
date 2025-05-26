import axios from 'axios'

interface QueryResult<T = unknown> {
  rows: T[]
  rowCount: number
  command: string
}

export class DatabaseApi {
  constructor(private readonly baseUrl: string) {
    console.log('[DatabaseApi] Initialized with baseUrl:', baseUrl)
  }

  async query<T = unknown>(text: string, params: unknown[] = []): Promise<QueryResult<T>> {
    console.log('[DatabaseApi] Making query request to:', '/api/query')
    console.log('[DatabaseApi] Query text:', text)
    console.log('[DatabaseApi] Query params:', params)

    try {
      const response = await axios.post('/api/query', { text, params })
      console.log('[DatabaseApi] Query response:', response.status, response.statusText)
      return response.data
    } catch (error) {
      console.error('[DatabaseApi] Query error:', error)
      if (axios.isAxiosError(error)) {
        console.error('[DatabaseApi] Error details:', {
          message: error.message,
          code: error.code,
          config: {
            url: error.config?.url,
            method: error.config?.method,
            baseURL: error.config?.baseURL,
            headers: error.config?.headers,
          },
          response: error.response
            ? {
                status: error.response.status,
                statusText: error.response.statusText,
                data: error.response.data,
              }
            : 'No response',
        })
      }
      throw error
    }
  }

  async checkHealth(): Promise<{ status: string; dbConnected: boolean }> {
    console.log('[DatabaseApi] Checking health at:', '/api/health')
    try {
      const response = await axios.get('/api/health')
      console.log('[DatabaseApi] Health check response:', response.status, response.statusText)
      return response.data
    } catch (error) {
      console.error('[DatabaseApi] Health check error:', error)
      if (axios.isAxiosError(error)) {
        console.error('[DatabaseApi] Health check error details:', {
          message: error.message,
          code: error.code,
          config: {
            url: error.config?.url,
            method: error.config?.method,
            baseURL: error.config?.baseURL,
          },
        })
      }
      throw error
    }
  }
}

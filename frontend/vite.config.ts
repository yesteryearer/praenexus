import { fileURLToPath } from 'node:url'
import path from 'path'

import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const apiUrl = env.VITE_API_URL || 'http://praenexus-backend:3001'

  console.log(`[VITE_CONFIG] Running in mode: ${mode}`)
  console.log(`[VITE_CONFIG] VITE_API_URL from environment: ${env.VITE_API_URL}`)
  console.log(`[VITE_CONFIG] Effective API URL for proxy target: ${apiUrl}`)

  const proxyConfig = {
    '/api': {
      target: apiUrl,
      changeOrigin: true,
      secure: false,
      rewrite: (path: string) => path,
      configure: (proxy: any, _options: any) => {
        proxy.on('error', (err: any, _req: any, _res: any) => {
          console.error('[VITE_PROXY_ERROR] Proxy error:', err)
          console.error('[VITE_PROXY_ERROR] Error details:', {
            code: err.code,
            message: err.message,
            stack: err.stack,
          })
        })
        proxy.on('proxyReq', (proxyReq: any, req: any, _res: any) => {
          console.log(
            `[VITE_PROXY_REQ] Sending request: ${req.method} ${req.url} to -> ${proxyReq.protocol}//${proxyReq.host}${proxyReq.path}`,
          )
          console.log('[VITE_PROXY_REQ] Request headers:', proxyReq.getHeaders())
        })
        proxy.on('proxyRes', (proxyRes: any, req: any, _res: any) => {
          console.log(`[VITE_PROXY_RES] Received response: ${proxyRes.statusCode} for ${req.url}`)
          console.log('[VITE_PROXY_RES] Response headers:', proxyRes.headers)
        })
      },
    },
  }

  console.log('[VITE_CONFIG] Full proxy configuration:', JSON.stringify(proxyConfig, null, 2))

  return {
    plugins: [vue()],
    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src'),
      },
    },
    server: {
      host: '0.0.0.0',
      port: 3000,
      proxy: proxyConfig,
      watch: {
        usePolling: true,
      },
      hmr: {
        clientPort: 3000,
      },
    },
  }
})

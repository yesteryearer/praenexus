const express = require("express");
const cors = require("cors");
import { PostgresAdapterImpl } from "./integration/database/PostgresAdapter";
const dotenv = require("dotenv");
import authRoutes from "./routes/auth";

dotenv.config();

const app = express();
const PORT = process.env.PORT || 3001;

app.use((req: any, res: any, next: any) => {
  console.log(`[BACKEND_REQUEST_LOG] Incoming: ${req.method} ${req.originalUrl} from ${req.ip}`);
  next();
});

app.use(cors());
app.use(express.json());

const db = new PostgresAdapterImpl({
  host: process.env.DB_HOST || "localhost",
  port: parseInt(process.env.DB_PORT || "5432"),
  database: process.env.DB_NAME || "praenexus",
  username: process.env.DB_USER || "postgres",
  password: process.env.DB_PASSWORD || "postgres",
  ssl: process.env.DB_SSL === "true",
});

app.use("/api/auth", authRoutes);

app.get("/health", async (req: any, res: any) => {
  try {
    const tableCheck = await db.query(
      "SELECT EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'employees')"
    );
    res.json({
      status: "ok",
      dbConnected: db.isConnected(),
      tablesExist: (tableCheck.rows[0] as { exists: boolean }).exists,
    });
  } catch (error) {
    const message =
      error instanceof Error ? error.message : "Unknown error occurred";
    console.error("Health check error:", message);
    res.status(500).json({
      status: "error",
      dbConnected: db.isConnected(),
      error: message,
    });
  }
});

app.post("/query", async (req: any, res: any) => {
  try {
    const { text, params } = req.body;
    if (!text) {
      return res.status(400).json({ error: "Query text is required" });
    }
    const result = await db.query(text, params);
    res.json(result);
  } catch (error) {
    const message =
      error instanceof Error ? error.message : "Unknown error occurred";
    console.error("Query error:", message);
    res.status(500).json({ error: message });
  }
});

app.use((err: any, req: any, res: any, _next: any) => {
  console.error('[BACKEND_ERROR_HANDLER] Unhandled error:', err.stack || err);
  res.status(err.status || 500).json({
    message: err.message || 'Internal Server Error',
    error: process.env.NODE_ENV === 'development' ? err : {}
  });
});

async function startServer() {
  try {
    await db.connect();
    const server = app.listen(PORT, () => {
      console.log(`[BACKEND_START] Server truly running and listening on port ${PORT}`);
      console.log(`[BACKEND_START] Node version: ${process.version}`);
      console.log(`[BACKEND_START] Platform: ${process.platform}`);
      console.log(`[BACKEND_START] Architecture: ${process.arch}`);
      try {
        const bcrypt = require('bcrypt');
        bcrypt.genSaltSync(1);
        console.log('[BACKEND_START] bcrypt tested successfully after listen.');
      } catch (e: any) {
        console.error('[BACKEND_START] bcrypt test FAILED after listen:', e.message, e.stack);
      }
    });

    server.on('error', (error: NodeJS.ErrnoException) => {
      console.error(`[BACKEND_SERVER_ERROR] Failed to start server: ${error.message}`);
      if (error.syscall !== 'listen') {
        throw error;
      }
      switch (error.code) {
        case 'EACCES':
          console.error(`[BACKEND_SERVER_ERROR] Port ${PORT} requires elevated privileges`);
          process.exit(1);
          break;
        case 'EADDRINUSE':
          console.error(`[BACKEND_SERVER_ERROR] Port ${PORT} is already in use`);
          process.exit(1);
          break;
        default:
          throw error;
      }
    });
  } catch (error) {
    console.error("Failed to start server:", error);
    process.exit(1);
  }
}

startServer();

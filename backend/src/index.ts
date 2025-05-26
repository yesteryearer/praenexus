const express = require("express");
const cors = require("cors");
import { PostgresAdapterImpl } from "./integration/database/PostgresAdapter";
const dotenv = require("dotenv");
import authRoutes from "./routes/auth";

dotenv.config();

const app = express();
const port = process.env.PORT || 3001;

console.log("[BACKEND] Starting server with configuration:", {
  port,
  frontendUrl: process.env.FRONTEND_URL || "http://localhost:3000",
  dbHost: process.env.DB_HOST || "localhost",
  dbPort: process.env.DB_PORT || "5432",
  dbName: process.env.DB_NAME || "praenexus",
});

app.use(
  cors({
    origin: process.env.FRONTEND_URL || "http://localhost:3000",
    credentials: true,
  })
);

app.use(express.json());

app.use((req, res, next) => {
  console.log(`[BACKEND] ${req.method} ${req.url} from ${req.ip}`);
  next();
});

const db = new PostgresAdapterImpl({
  host: process.env.DB_HOST || "localhost",
  port: parseInt(process.env.DB_PORT || "5432"),
  database: process.env.DB_NAME || "praenexus",
  username: process.env.DB_USER || "postgres",
  password: process.env.DB_PASSWORD || "postgres",
  ssl: process.env.DB_SSL === "true",
});

db.connect().catch((error) => {
  console.error("[BACKEND] Failed to connect to database:", error);
  process.exit(1);
});

app.use("/api/auth", authRoutes);

app.get("/api/health", async (req: any, res: any) => {
  console.log("[BACKEND] Health check requested");
  try {
    const tableCheck = await db.query(
      "SELECT EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'employees')"
    );
    console.log("[BACKEND] Health check successful:", {
      dbConnected: db.isConnected(),
      tablesExist: (tableCheck.rows[0] as { exists: boolean }).exists,
    });
    res.json({
      status: "ok",
      dbConnected: db.isConnected(),
      tablesExist: (tableCheck.rows[0] as { exists: boolean }).exists,
    });
  } catch (error) {
    const message =
      error instanceof Error ? error.message : "Unknown error occurred";
    console.error("[BACKEND] Health check error:", message);
    res.status(500).json({
      status: "error",
      dbConnected: db.isConnected(),
      error: message,
    });
  }
});

app.post("/api/query", async (req: any, res: any) => {
  console.log("[BACKEND] Query request received:", {
    text: req.body.text,
    params: req.body.params,
  });

  try {
    const { text, params } = req.body;
    if (!text) {
      console.error("[BACKEND] Query error: No query text provided");
      return res.status(400).json({ error: "Query text is required" });
    }
    const result = await db.query(text, params);
    console.log("[BACKEND] Query executed successfully:", {
      rowCount: result.rowCount,
      command: result.command,
    });
    res.json(result);
  } catch (error) {
    const message =
      error instanceof Error ? error.message : "Unknown error occurred";
    console.error("[BACKEND] Query error:", message);
    res.status(500).json({ error: message });
  }
});

app.listen(port, () => {
  console.log(`[BACKEND] Server is running on port ${port}`);
});

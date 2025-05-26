import express from "express";
import cors from "cors";
import { PostgresAdapterImpl } from "./integration/database/PostgresAdapter";
import dotenv from "dotenv";

dotenv.config();

const app = express();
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

app.get("/health", async (req, res) => {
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

app.post("/query", async (req, res) => {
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

const PORT = process.env.PORT || 3001;

async function startServer() {
  try {
    await db.connect();
    app.listen(PORT, () => {
      console.log(`Server running on port ${PORT}`);
    });
  } catch (error) {
    console.error("Failed to start server:", error);
    process.exit(1);
  }
}

startServer();

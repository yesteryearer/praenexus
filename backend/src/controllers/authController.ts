const bcrypt = require("bcrypt");
const jwt = require("jsonwebtoken");
import { PostgresAdapterImpl } from "../integration/database/PostgresAdapter";

console.log("Loading bcrypt module...");
console.log("bcrypt version:", require("bcrypt/package.json").version);
console.log("Node version:", process.version);
console.log("Platform:", process.platform);
console.log("Architecture:", process.arch);

const db = new PostgresAdapterImpl({
  host: process.env.DB_HOST || "localhost",
  port: parseInt(process.env.DB_PORT || "5432"),
  database: process.env.DB_NAME || "praenexus",
  username: process.env.DB_USER || "postgres",
  password: process.env.DB_PASSWORD || "postgres",
  ssl: process.env.DB_SSL === "true",
});

db.connect().catch((error) => {
  console.error("Failed to connect to database in auth controller:", error);
  process.exit(1);
});

interface User {
  id: string;
  email: string;
  name: string;
  password: string;
  role: string;
  status: string;
}

export const loginUser = async (req: any, res: any) => {
  console.log(`[AUTH_CONTROLLER] ==> Attempting login for /api/auth/login`);
  console.log(`[AUTH_CONTROLLER] Request body:`, req.body);
  
  try {
    const { email, password } = req.body;
    
    if (!email || !password) {
      console.error('[AUTH_CONTROLLER] Login failed: Email or password missing.');
      return res.status(400).json({ message: 'Email and password are required.' });
    }

    console.log(`[AUTH_CONTROLLER] Processing login for email: ${email}`);
    
    const result = await db.query(
      "SELECT * FROM users WHERE email = $1 AND deleted_at IS NULL",
      [email]
    );

    if (result.rows.length === 0) {
      console.log("User not found:", email);
      return res.status(401).json({ error: "Invalid email or password" });
    }

    const user = result.rows[0] as User;
    console.log("User found, attempting password comparison");

    try {
      const passwordMatch = await bcrypt.compare(password, user.password);
      console.log("Password comparison result:", passwordMatch);

      if (!passwordMatch) {
        return res.status(401).json({ error: "Invalid email or password" });
      }
    } catch (bcryptError) {
      console.error("Bcrypt comparison error:", bcryptError);
      throw bcryptError;
    }

    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      process.env.JWT_SECRET || "your-secret-key",
      { expiresIn: "24h" }
    );

    await db.query(
      "UPDATE users SET last_login_at = CURRENT_TIMESTAMP, login_count = login_count + 1 WHERE id = $1",
      [user.id]
    );

    res.json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
        status: user.status,
      },
      token,
    });
  } catch (error: any) {
    console.error('[AUTH_CONTROLLER] Error during login:', error.message, error.stack);
    res.status(500).json({ message: 'Server error during login.' });
  }
};

export const register = async (req: any, res: any) => {
  try {
    const { email, password, name } = req.body;

    if (!email || !password || !name) {
      return res
        .status(400)
        .json({ error: "Email, password, and name are required" });
    }

    const existingUser = await db.query(
      "SELECT id FROM users WHERE email = $1",
      [email]
    );
    if (existingUser.rows.length > 0) {
      return res.status(409).json({ error: "Email already registered" });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const result = await db.query(
      "INSERT INTO users (email, name, password, role) VALUES ($1, $2, $3, $4) RETURNING id, email, name, role, status",
      [email, name, hashedPassword, "admin"]
    );

    const user = result.rows[0] as User;
    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      process.env.JWT_SECRET || "your-secret-key",
      { expiresIn: "24h" }
    );

    res.status(201).json({
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        role: user.role,
        status: user.status,
      },
      token,
    });
  } catch (error) {
    console.error("Registration error:", error);
    res.status(500).json({ error: "Internal server error" });
  }
};

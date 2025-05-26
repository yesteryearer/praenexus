const bcrypt = require("bcrypt");
const { Pool } = require("pg");

async function updatePassword() {
  const password = "egg";
  const hashedPassword = await bcrypt.hash(password, 10);

  const pool = new Pool({
    host: process.env.DB_HOST || "localhost",
    port: parseInt(process.env.DB_PORT || "5432"),
    database: process.env.DB_NAME || "praenexus",
    user: process.env.DB_USER || "postgres",
    password: process.env.DB_PASSWORD || "postgres",
    ssl: process.env.DB_SSL === "true",
  });

  try {
    const result = await pool.query(
      "UPDATE users SET password = $1 WHERE email = $2 RETURNING id",
      [hashedPassword, "rocco@praelexis.com"]
    );
    console.log("Update result:", result.rows);
  } catch (error) {
    console.error("Error updating password:", error);
  } finally {
    await pool.end();
  }
}

updatePassword().catch(console.error);

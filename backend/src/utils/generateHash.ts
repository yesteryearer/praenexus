const bcrypt = require("bcrypt");

async function generateHash(password: string) {
  const hash = await bcrypt.hash(password, 10);
  console.log("Generated hash:", hash);
  return hash;
}

generateHash("egg").catch(console.error);

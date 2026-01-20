const bcrypt = require("bcryptjs");

async function generateHash() {
  try {
    const password = "password123";
    const rounds = 12; // Number of salt rounds

    console.log("Generating hash for password:", password);
    console.log("Using bcrypt rounds:", rounds);

    const hash = await bcrypt.hash(password, rounds);

    console.log("\n✅ Generated Hash:");
    console.log(hash);

    console.log("\n📋 SQL to update user:");
    console.log(
      `UPDATE users SET password_hash = '${hash}' WHERE email = 'admin@hospital.com';`,
    );

    // Test the hash
    const isValid = await bcrypt.compare(password, hash);
    console.log("\n🧪 Hash validation test:", isValid ? "✅ PASS" : "❌ FAIL");
  } catch (error) {
    console.error("❌ Error:", error.message);
  }
}

generateHash();

const express = require("express");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const { getConnection } = require("../config/database");
const { validate } = require("../middleware/validation");
const logger = require("../utils/logger");

const router = express.Router();

// Login
router.post("/login", validate("login"), async (req, res) => {
  try {
    const { email, password } = req.body;

    const connection = getConnection();
    const [users] = await connection.execute(
      "SELECT u.*, ur.name as role_name FROM users u JOIN user_roles ur ON u.role_id = ur.id WHERE u.email = ? AND u.is_active = true",
      [email],
    );

    if (users.length === 0) {
      return res.status(401).json({ error: "Invalid credentials" });
    }

    const user = users[0];
    const isPasswordValid = await bcrypt.compare(password, user.password_hash);

    if (!isPasswordValid) {
      return res.status(401).json({ error: "Invalid credentials" });
    }

    const token = jwt.sign(
      {
        id: user.id,
        email: user.email,
        role: user.role_name,
      },
      process.env.JWT_SECRET || "your_jwt_secret",
      { expiresIn: process.env.JWT_EXPIRE || "24h" },
    );

    logger.info(`User logged in: ${user.email}`);

    res.json({
      token,
      user: {
        id: user.id,
        email: user.email,
        first_name: user.first_name,
        last_name: user.last_name,
        role: user.role_name,
      },
    });
  } catch (error) {
    logger.error("Login error:", error);
    res.status(500).json({ error: "Login failed" });
  }
});

module.exports = router;

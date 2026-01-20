const jwt = require("jsonwebtoken");
const { getConnection } = require("../config/database");
const logger = require("../utils/logger");

const authenticate = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return res.status(401).json({ error: "No token provided" });
    }

    const token = authHeader.substring(7);
    const decoded = jwt.verify(
      token,
      process.env.JWT_SECRET || "your_jwt_secret",
    );

    // Get user details from database
    const connection = getConnection();
    const [users] = await connection.execute(
      "SELECT u.*, ur.name as role_name FROM users u JOIN user_roles ur ON u.role_id = ur.id WHERE u.id = ? AND u.is_active = true",
      [decoded.id],
    );

    if (users.length === 0) {
      return res.status(401).json({ error: "User not found or inactive" });
    }

    req.user = users[0];
    next();
  } catch (error) {
    logger.error("Authentication error:", error);
    return res.status(401).json({ error: "Invalid token" });
  }
};

const authorize = (...roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: "Not authenticated" });
    }

    if (!roles.includes(req.user.role_name)) {
      return res.status(403).json({ error: "Insufficient permissions" });
    }

    next();
  };
};

module.exports = { authenticate, authorize };

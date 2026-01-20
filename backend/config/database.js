const mysql = require("mysql2/promise");
const logger = require("../utils/logger");

let connection = null;

const connectDB = async () => {
  try {
    connection = await mysql.createConnection({
      host: process.env.DB_HOST || "localhost",
      port: process.env.DB_PORT || 3306,
      user: process.env.DB_USER || "root",
      password: process.env.DB_PASSWORD || "",
      database: process.env.DB_NAME || "hospital_lab_management",
      charset: "utf8mb4",
      timezone: "+00:00",
      multipleStatements: true,
    });

    // Test the connection
    await connection.execute("SELECT 1");

    logger.info("MySQL connected successfully");
    return connection;
  } catch (error) {
    logger.error("MySQL connection failed:", error);
    throw error;
  }
};

const getConnection = () => {
  if (!connection) {
    throw new Error("Database not connected. Call connectDB() first.");
  }
  return connection;
};

const closeConnection = async () => {
  if (connection) {
    await connection.end();
    logger.info("MySQL connection closed");
  }
};

// Test database connection
const testConnection = async () => {
  try {
    if (!connection) {
      await connectDB();
    }
    await connection.execute("SELECT 1");
    logger.info("Database connection test successful");
    return true;
  } catch (error) {
    logger.error("Database connection test failed:", error);
    return false;
  }
};

module.exports = {
  connectDB,
  getConnection,
  closeConnection,
  testConnection,
};

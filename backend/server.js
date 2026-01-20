const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const rateLimit = require("express-rate-limit");
const { createServer } = require("http");
const { Server } = require("socket.io");
const path = require("path");
const fs = require("fs");
require("dotenv").config();

const logger = require("./utils/logger");
const { connectDB, testConnection } = require("./config/database"); // Fix imports

// Create necessary directories
if (!fs.existsSync("./uploads")) {
  fs.mkdirSync("./uploads");
}

if (!fs.existsSync("./logs")) {
  fs.mkdirSync("./logs");
}

const app = express();
const server = createServer(app);
const io = new Server(server, {
  cors: {
    origin: process.env.CORS_ORIGIN || "http://localhost:3000",
    methods: ["GET", "POST"],
  },
});

// Middleware
app.use(helmet());
app.use(
  cors({
    origin: process.env.CORS_ORIGIN || "http://localhost:3000",
    credentials: true,
  }),
);

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
  message: "Too many requests from this IP",
});
app.use("/api/", limiter);

app.use(express.json({ limit: "10mb" }));
app.use(express.urlencoded({ extended: true, limit: "10mb" }));

// Logging middleware
app.use((req, res, next) => {
  logger.info(`${req.method} ${req.path}`, { ip: req.ip });
  next();
});

// Serve uploaded files
app.use("/uploads", express.static(path.join(__dirname, "uploads")));

// Import routes
try {
  const authRoutes = require("./routes/auth");
  const userRoutes = require("./routes/users");
  const patientRoutes = require("./routes/patients");
  const testRoutes = require("./routes/tests");
  const orderRoutes = require("./routes/orders");
  const sampleRoutes = require("./routes/samples");
  const resultRoutes = require("./routes/results");
  const inventoryRoutes = require("./routes/inventory");
  const reportRoutes = require("./routes/reports");

  // Routes
  app.use("/api/auth", authRoutes);
  app.use("/api/users", userRoutes);
  app.use("/api/patients", patientRoutes);
  app.use("/api/tests", testRoutes);
  app.use("/api/orders", orderRoutes);
  app.use("/api/samples", sampleRoutes);
  app.use("/api/results", resultRoutes);
  app.use("/api/inventory", inventoryRoutes);
  app.use("/api/reports", reportRoutes);
} catch (error) {
  logger.error("Failed to import routes:", error);
}

// Health check
app.get("/api/health", async (req, res) => {
  try {
    const dbStatus = await testConnection();
    res.json({
      status: "OK",
      timestamp: new Date().toISOString(),
      environment: process.env.NODE_ENV,
      database: dbStatus ? "Connected" : "Disconnected",
    });
  } catch (error) {
    res.status(500).json({
      status: "ERROR",
      timestamp: new Date().toISOString(),
      environment: process.env.NODE_ENV,
      database: "Error",
    });
  }
});

// Error handling middleware
app.use((err, req, res, next) => {
  logger.error(err.stack);
  res.status(500).json({
    error: "Something went wrong!",
    message: process.env.NODE_ENV === "development" ? err.message : undefined,
  });
});

// 404 handler
app.use("*", (req, res) => {
  res.status(404).json({ error: "Route not found" });
});

// Socket.IO for real-time updates
io.on("connection", (socket) => {
  logger.info("Client connected:", socket.id);

  socket.on("join_room", (room) => {
    socket.join(room);
    logger.info(`Socket ${socket.id} joined room: ${room}`);
  });

  socket.on("disconnect", () => {
    logger.info("Client disconnected:", socket.id);
  });
});

// Make io available to routes
app.set("io", io);

const PORT = process.env.PORT || 5000;

// Initialize database and start server
const startServer = async () => {
  try {
    // Connect to database first
    await connectDB();
    logger.info("Database connected successfully");

    // Test database connection
    const isConnected = await testConnection();
    if (!isConnected) {
      throw new Error("Database connection test failed");
    }

    // Start server
    server.listen(PORT, () => {
      logger.info(`Server running on port ${PORT}`);
      logger.info(`Environment: ${process.env.NODE_ENV}`);
      logger.info(`Health check: http://localhost:${PORT}/api/health`);
    });
  } catch (error) {
    logger.error("Failed to start server:", error);
    console.error("Server startup failed. Check logs for details.");
    process.exit(1);
  }
};

// Handle graceful shutdown
process.on("SIGTERM", async () => {
  logger.info("SIGTERM received, shutting down gracefully");
  server.close(() => {
    process.exit(0);
  });
});

process.on("SIGINT", async () => {
  logger.info("SIGINT received, shutting down gracefully");
  server.close(() => {
    process.exit(0);
  });
});

startServer();

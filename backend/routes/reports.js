const express = require("express");
const router = express.Router();
const { authenticate } = require("../middleware/auth");

router.get("/dashboard", authenticate, (req, res) => {
  res.json({
    stats: {
      totalOrders: 0,
      pendingOrders: 0,
      completedToday: 0,
      lowStockItems: 0,
    },
    message: "Reports endpoint - implement as needed",
  });
});

module.exports = router;

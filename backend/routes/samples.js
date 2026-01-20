const express = require("express");
const router = express.Router();
const { authenticate } = require("../middleware/auth");

router.get("/", authenticate, (req, res) => {
  res.json({ samples: [], message: "Samples endpoint - implement as needed" });
});

module.exports = router;
